# How it works

The keyboard has a SinoWealth 8051 type controller (USB `258A:0049`, "BY Tech Gaming Keyboard"). Its settings live in flash pages that can be read and written with HID feature reports on interface 1.

| Action | Report |
|---|---|
| Ask for a page | report 5: `05 OP PAGE 00 00 00`, OP `83` for settings, `84` for the rest |
| Read it | report 6, 1032 bytes: echo of the request, data from byte 8 |
| Write it | report 6: `06 OP PAGE 00 LEN 00 00 00` + 1024 bytes |

Always check that the reply echoes OP and PAGE. Otherwise it may be the answer to an earlier request.

## Pages this project writes

| Page | Write OP | LEN | Holds |
|---|---|---|---|
| `CC00` | `09` | `40` | key colours: `colour * 0x7E + key`, for R, G, B |
| `C600` | `03` | `00` | settings. `0x0C=1`, `0x0D=21`, `0x0E=0x20` selects the stored key colours |
| `DC00`, `E000`, `E400` | `04` | `40` | macros, 128 bytes each |
| `D800` | `04` | `40` | key table |

**Never write other pages.** Low addresses hold the firmware.

`D400` holds a factory copy of the key table. Its hash is the model check in `horus.ps1`.

## Key table

256 entries, 4 bytes each, big-endian.

| Entry | Meaning |
|---|---|
| 0 to 127 | matrix position (`matrix` in `keys.json`) |
| 132 + n | normal code of slot n |
| 180 + n | Fn1 code of slot n |

`000000xx` is a plain key. `020000nn` points to slot n, which gives the key an Fn1 function. `20000000` is Fn1 itself. The arrow layer puts I J K L U O into slots that the factory table leaves unused.

## Macros

Slot = `(M - 1) * 5 + (G - 1)`, counted from `DC00` in steps of 128 bytes across the three pages. Every fifth slot belongs to a G5 key that this model does not have. Found by recording one letter on G1 and G4 of M2, M3 and M4 and reading the pages back.

Byte `0x19` of the settings page holds the selected profile, 1 to 4.

`00 01`, then two bytes per event, then `00 00`. In each event the first byte is the delay, plus `80` for a release. The second is the HID key code. A press needs a delay of at least 1, because 0 marks the end.

## Known quirk

After a settings write, the unused second half of page `C600` (from `0x0FF`) reads back with leftover controller data through OP `84`. OP `83` returns it as zeros. No effect seen.
