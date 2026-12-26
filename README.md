# Redragon K632 Horus Mini: onboard setup

Stores three things inside the keyboard, so they work on any computer with nothing installed:

- **Fixed zone colours** instead of the moving rainbow
- **Arrow keys** on the home row while you hold Caps Lock
- **16 fast macros**: four G keys in each of four profiles

It changes the keyboard's stored settings only. The firmware is not touched.

- [Manual and key mappings](docs/MANUAL.md)
- [How it works](docs/PROTOCOL.md)

## Which keyboard

The **wired** Redragon K632 RGB (Horus Mini, also sold as Noctis), 61 keys, US layout. Built and tested on one keyboard, USB ID `258A:0049`, revision 1.04.

Not for the wireless K632 PRO or any other model. Many keyboards share this USB ID, so the script checks the factory key table first and refuses anything that does not match.

## Install

You need Windows, the keyboard on its USB cable, and a second keyboard (a laptop's own is fine) in case you need to undo.

1. Download or clone this repo.
2. For your own colours or macros, copy `config.json` to `config.local.json` and edit the copy. The script uses the copy when it exists, and git ignores it.
3. Close any Redragon software and open PowerShell in this folder.
4. See what would change. This writes nothing:

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\horus.ps1 -Check
   ```

5. Install:

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\horus.ps1 -Install
   ```

6. Unplug the keyboard and plug it back in.

The first install saves the original settings in `backup/`. **Keep that folder**: it is what undo uses, and it is not committed to git. Each page is read back after writing. If one does not match, the script puts the previous content back and stops.

## Undo

```powershell
powershell -ExecutionPolicy Bypass -File .\horus.ps1 -Restore
```

Then unplug and replug.

## Change colours or macros

Edit `config.local.json` (or `config.json` if you have no copy), run `-Install` again, then replug. Only the pages that differ are written.

| Setting | Rule |
|---|---|
| `colours` | `#RRGGBB` for `letters`, `numbers`, `arrows`, `function` |
| `slot` | Profile and key, `M1 G1` to `M4 G4`. Leave one out and it goes back to what is in `backup/` |
| `text` | US keyboard characters, about 31 key presses at most. Capitals and symbols that need Shift use more room |
| `keys` | Instead of `text`: a shortcut such as `Win+Shift+S`. Ctrl, Shift, Alt or Win, ending in a letter |
| `enter` | `true` presses Enter at the end. Take care: it also sends in chat apps |

To move a key to another colour zone, change its `zone` in `keys.json`.

Recording a macro on the keyboard afterwards works, but the next `-Install` overwrites it with your config.

## Risks

This is unofficial and comes with no guarantee. Writing to a different keyboard could stop it working, so do not remove the model check.

## Credits

The storage format was worked out by [slimani-dev/k631](https://github.com/slimani-dev/k631) for the sister model K631. Not affiliated with Redragon.
