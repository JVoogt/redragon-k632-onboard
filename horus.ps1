<#
  Stores zone colours, a Caps Lock arrow layer and macros inside a wired Redragon K632 Horus Mini.
  Writes six data pages only. Never touches firmware.

    .\horus.ps1 -Check      read the keyboard and show what would change (no writes)
    .\horus.ps1 -Install    back up, write the config to the keyboard (config.local.json if present, else config.json), read back and verify
    .\horus.ps1 -Restore    put back the backup made by the first install
#>
[CmdletBinding(DefaultParameterSetName='Check')]
param([Parameter(ParameterSetName='Check')][switch]$Check,
      [Parameter(ParameterSetName='Install',Mandatory)][switch]$Install,
      [Parameter(ParameterSetName='Restore',Mandatory)][switch]$Restore)
$ErrorActionPreference='Stop'
$bak=Join-Path $PSScriptRoot 'backup'
# SHA-256 of the factory key table on a wired K632 (USB revision 1.04). Any other keyboard is refused.
$FactoryKeys='6A37922DDF894804890C841054B4766D0D65F75FABAF68FC0544D8CD89389360'
Add-Type @'
using System;using System.Runtime.InteropServices;using Microsoft.Win32.SafeHandles;
public class HK{
[DllImport("kernel32.dll",CharSet=CharSet.Unicode,SetLastError=true)]public static extern SafeFileHandle CreateFile(string n,uint a,uint s,IntPtr p,uint d,uint f,IntPtr t);
[DllImport("hid.dll",SetLastError=true)]public static extern bool HidD_SetFeature(SafeFileHandle h,byte[] b,int l);
[DllImport("hid.dll",SetLastError=true)]public static extern bool HidD_GetFeature(SafeFileHandle h,byte[] b,int l);
}
'@
function Open($col){ $d=@(Get-PnpDevice -PresentOnly|?{$_.InstanceId -match "^HID\\VID_258A&PID_0049&MI_01&COL$col"})
 if($d.Count -ne 1){throw "Expected one keyboard with USB ID 258A:0049, found $($d.Count)."}
 $h=[HK]::CreateFile('\\?\'+($d[0].InstanceId -replace '\\','#')+'#{4d1e55b2-f16f-11cf-88cb-001111000030}',3221225472,3,[IntPtr]::Zero,3,0,[IntPtr]::Zero); if($h.IsInvalid){throw 'Could not open the keyboard. Close any Redragon software.'}; $h}
function ReadPage([byte]$op,[byte]$hi){ foreach($t in 1..5){ [void][HK]::HidD_SetFeature($c5,[byte[]](5,$op,$hi,0,0,0),6);Start-Sleep -m 120
  $r=New-Object byte[] 1032;$r[0]=6;if([HK]::HidD_GetFeature($c6,$r,1032) -and $r[1] -eq $op -and $r[2] -eq $hi){return ,([byte[]]$r[8..1031])}};throw ("read {0:X2}" -f $hi)}
function Same($a,$b){[Convert]::ToBase64String($a) -eq [Convert]::ToBase64String($b)}
function WritePage($op,$hi,$len,$d){ if($d.Length -ne 1024){throw 'size'}; $b=New-Object byte[] 1032;$b[0]=6;$b[1]=$op;$b[2]=$hi;$b[4]=$len;[Array]::Copy($d,0,$b,8,1024)
  if(-not [HK]::HidD_SetFeature($c6,$b,1032)){throw ("write {0:X2} refused, error {1}" -f $hi,[Runtime.InteropServices.Marshal]::GetLastWin32Error())};Start-Sleep -m 400}
function Sha($d){ $s=[Security.Cryptography.SHA256]::Create(); ([BitConverter]::ToString($s.ComputeHash([byte[]]$d))) -replace '-','' }

function BuildColours($page,$keys,$cfg){ $d=[byte[]]$page.Clone(); [Array]::Clear($d,0,0x17A)
  foreach($k in $keys){ $c=$cfg.colours.($k.zone); if($c -notmatch '^#[0-9A-Fa-f]{6}$'){throw "Colour for $($k.zone) must look like #0060FF"}
    foreach($i in 0..2){ $d[$i*0x7E+$k.colour]=[Convert]::ToByte($c.Substring(1+2*$i,2),16) } }
  ,$d }
function BuildSettings($page,$cur){ $d=[byte[]]$page.Clone(); $d[0x19]=$cur[0x19]   # 0x19 = selected macro profile, keep it
  if($d[0] -ne 0 -or $d[6] -ne 0x5A -or $d[7] -ne 0xA5 -or $d[0x81] -ne 0x5A -or $d[0x82] -ne 0xA5){throw 'Unexpected settings page, stopping.'}
  $d[0x0C]=1;$d[0x0D]=21;$d[0x0E]=0x20; ,$d }
# Returns the three macro pages as one block. Slot = (M - 1) * 5 + (G - 1); the fifth slot of each profile has no key.
function BuildMacros($pages,$cfg){ $d=[byte[]]$pages.Clone(); $seen=@{}
  $plain=" -=[]\;'``,./"; $pc=0x2C,0x2D,0x2E,0x2F,0x30,0x31,0x33,0x34,0x35,0x36,0x37,0x38
  $shift='!@#$%^&*()_+{}|:"~<>?'; $sc=0x1E,0x1F,0x20,0x21,0x22,0x23,0x24,0x25,0x26,0x27,0x2D,0x2E,0x2F,0x30,0x31,0x33,0x34,0x35,0x36,0x37,0x38
  $mods=@{Ctrl=0xE0;Shift=0xE1;Alt=0xE2;Win=0xE3}
  foreach($m in $cfg.macros){ if($m.slot -notmatch '^M([1-4]) G([1-4])$'){throw "Slot '$($m.slot)' must look like M1 G1 (M1 to M4, G1 to G4)."}
    $n=([int]$Matches[1]-1)*5+[int]$Matches[2]-1; if($seen[$n]){throw "Slot $($m.slot) is listed twice."}; $seen[$n]=$true
    if([bool]$m.text -eq [bool]$m.keys){throw "Slot $($m.slot) needs either text or keys."}
    $e=[Collections.Generic.List[byte]]::new(); $e.AddRange([byte[]](0,1))
    foreach($ch in ([string]$m.text).ToCharArray()){ $up=$false; $o=[int]$ch
      if($ch -cmatch '[a-z]'){$c=$o-97+4} elseif($ch -cmatch '[A-Z]'){$c=$o-65+4;$up=$true}
      elseif($ch -eq '0'){$c=0x27} elseif($ch -match '[1-9]'){$c=$o-49+0x1E}
      elseif($plain.IndexOf($ch) -ge 0){$c=$pc[$plain.IndexOf($ch)]} elseif($shift.IndexOf($ch) -ge 0){$c=$sc[$shift.IndexOf($ch)];$up=$true}
      else{throw "Macro '$($m.text)' has a character the keyboard cannot type: $ch"}
      if($up){$e.AddRange([byte[]](1,0xE1))}; $e.AddRange([byte[]](1,$c,0x80,$c)); if($up){$e.AddRange([byte[]](0x80,0xE1))} }
    if($m.keys){ $parts=@($m.keys -split '\+'); $k=$parts[-1]; $held=@($parts|select -SkipLast 1)
      foreach($x in $held){ if(-not $mods.ContainsKey($x)){throw "Slot $($m.slot): unknown modifier '$x'. Use Ctrl, Shift, Alt or Win."}; $e.AddRange([byte[]](1,$mods[$x])) }
      if($k -match '^[A-Za-z]$'){$c=[int][char]$k.ToUpper()-65+4}else{throw "Slot $($m.slot): the shortcut must end in a letter."}
      $e.AddRange([byte[]](1,$c,0x80,$c)); [array]::Reverse($held); foreach($x in $held){$e.AddRange([byte[]](0x80,$mods[$x]))} }
    if($m.enter){$e.AddRange([byte[]](1,0x28,0x80,0x28))}
    if($e.Count -gt 126){throw "Macro '$($m.text)' is too long (about 31 key presses, fewer with capitals)."}
    [Array]::Clear($d,$n*128,128); $e.ToArray().CopyTo($d,$n*128) }
  ,$d }
function BuildKeys($page){ $d=[byte[]]$page.Clone()
  function Put($i,$v){ $b=[BitConverter]::GetBytes([uint32]$v);[Array]::Reverse($b);$b.CopyTo($d,$i*4) }
  Put 3 0x20000000                                   # Caps Lock becomes Fn1
  # matrix position, free slot, normal code, Fn code
  foreach($r in (50,0x16,0x0C,0x52),(51,0x17,0x0E,0x51),(45,0x18,0x0D,0x50),(57,0x19,0x0F,0x4F),(44,0x0D,0x18,0x4A),(56,0x0E,0x12,0x4D)){
    Put (132+$r[1]) $r[2]; Put (180+$r[1]) $r[3]; Put $r[0] (0x02000000+$r[1]) }
  Put (180+0x04) 0x39                                # Fn1+Enter = Caps Lock
  Put (180+0x1A) 0x4C                                # Fn1+Backspace = Delete
  ,$d }

$c5=Open '05';$c6=Open '06'
try{
  if((Sha (ReadPage 0x84 0xD4)) -ne $FactoryKeys){throw 'This keyboard does not have the K632 factory key table. Nothing was written.'}
  # name, page, write op, length byte, read op: the only pages this script may write
  $pages=@(@('colours',0xCC,9,0x40,0x84),@('settings',0xC6,3,0,0x83),@('macros',0xDC,4,0x40,0x84),@('macros2',0xE0,4,0x40,0x84),@('macros3',0xE4,4,0x40,0x84),@('keys',0xD8,4,0x40,0x84))
  $now=@{};foreach($p in $pages){$now[$p[0]]=ReadPage $p[4] $p[1]}
  $haveBak=Test-Path (Join-Path $bak 'keys.bin'); $base=@{}
  if($haveBak){foreach($p in $pages){ $f=Join-Path $bak ($p[0]+'.bin'); if(-not (Test-Path $f)){throw "Backup file $f is missing. Nothing was written."}; $base[$p[0]]=[IO.File]::ReadAllBytes($f)}}
  elseif($Restore){throw 'No backup folder found.'}
  else{ $base=$now; if((Sha $now.keys) -ne $FactoryKeys){throw 'The key layout was already customised and there is no backup here. Nothing was written.'}
    if($Install){New-Item -ItemType Directory -Force $bak|Out-Null;foreach($p in $pages){[IO.File]::WriteAllBytes((Join-Path $bak ($p[0]+'.bin')),$now[$p[0]])};"Backup saved in $bak"} }
  if($Restore){$want=$base}else{
    $cfgFile=Join-Path $PSScriptRoot 'config.local.json'; if(-not (Test-Path $cfgFile)){$cfgFile=Join-Path $PSScriptRoot 'config.json'}
    "Using $(Split-Path $cfgFile -Leaf)"; $cfg=Get-Content $cfgFile -Raw|ConvertFrom-Json; $keys=Get-Content (Join-Path $PSScriptRoot 'keys.json') -Raw|ConvertFrom-Json
    $mac=BuildMacros ([byte[]]($base.macros+$base.macros2+$base.macros3)) $cfg
    $want=@{colours=BuildColours $base.colours $keys $cfg;settings=BuildSettings $base.settings $now.settings;macros=[byte[]]$mac[0..1023];macros2=[byte[]]$mac[1024..2047];macros3=[byte[]]$mac[2048..3071];keys=BuildKeys $base.keys} }
  foreach($p in $pages){ $n=$p[0]
    if(Same $now[$n] $want[$n]){"{0}: already correct" -f $n;continue}
    if(-not ($Install -or $Restore)){"{0}: would change" -f $n;continue}
    WritePage $p[2] $p[1] $p[3] $want[$n]
    if(-not (Same (ReadPage $p[4] $p[1]) $want[$n])){ WritePage $p[2] $p[1] $p[3] $now[$n]
      throw ("{0}: did not verify. Previous content put back={1}" -f $n,(Same (ReadPage $p[4] $p[1]) $now[$n])) }
    "{0}: written and verified" -f $n }
  if($Install -or $Restore){'Done. Unplug the keyboard and plug it back in.'}
}finally{$c5.Close();$c6.Close()}
