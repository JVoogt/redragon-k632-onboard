# Manual and key mappings

**Fn1** is the key marked FN. **Fn2** is the key to its right. After installing, **Caps Lock also works as Fn1**.

## Colour zones

| Zone | Keys | Colour |
|---|---|---|
| Letters | A to Z except I J K L, and punctuation | blue `#0060FF` |
| Numbers | 1 to 0 | green `#00FF40` |
| Arrows | I J K L | orange `#FF5000` |
| Function | Esc, Tab, Caps, Shift, Ctrl, Win, Alt, Space, Enter, Backspace, Fn1, Fn2 | purple `#A000FF` |

## Hold Caps Lock (or Fn1)

```
 Esc   1   2   3   4   5   6   7   8   9   0   -   =   Backspace
  `    F1  F2  F3  F4  F5  F6  F7  F8  F9  F10 F11 F12  Delete

 Tab   Q   W   E   R   T   Y   U    I    O    P     [     ]    \
                               Home Up   End  PrtSc Home  End  light effect

 Caps    A   S   D   F   G   H   J    K    L     ;     '    Enter
 (hold)                          Left Down Right PgUp  PgDn Caps Lock

 Shift     Z   X   C   V   B   N   M   ,   .    /    Shift
                                           Ins  Del
```

| Hold Caps + | Does | Added by this project |
|---|---|---|
| I / K / J / L | up / down / left / right | yes |
| U / O | Home / End | yes |
| Backspace | Delete | yes |
| Enter | Caps Lock on or off | yes |
| 1 to 0, `-`, `=` | F1 to F12 | factory |
| `;` / `'` | Page Up / Page Down | factory |
| `[` / `]` | Home / End | factory |
| P | Print Screen | factory |
| `.` / `/` | Insert / Delete | factory |
| Esc | `` ` `` and, with Shift, `~` | factory |

Combine with other keys as usual:

| Keys | Does |
|---|---|
| Caps + Shift + J / L | select text |
| Caps + Ctrl + J / L | jump a word |
| Caps + Ctrl + Shift + J / L | select a word |

## Macros

Four profiles (M1 to M4) with four G keys each. These are the defaults in `config.json`. ⏎ means it presses Enter.

| Profile | G1 | G2 | G3 | G4 |
|---|---|---|---|---|
| **M1 General** (Windows) | Screenshot: Win+Shift+S | Clipboard history: Win+V | Paste as plain text: Ctrl+Shift+V | Lock the PC: Win+L |
| **M2 Claude Code** | `/compact` ⏎ | `/clear` | `/model opus` ⏎ | `/model sonnet` ⏎ |
| **M3 Prompting** | `progress update?` ⏎ | `proceed` ⏎ | `go with your recommendations` ⏎ | `merge and deploy` |
| **M4 Projects** | `git status` ⏎ | `git pull` ⏎ | `cd ..` ⏎ | `claude` ⏎ |

Choose the profile first, then press the G key. The keyboard stores the selected profile. Redragon's manual also mentions a G5, but this model has no such key.

The keyboard types macros one key at a time, at roughly 75 ms per key (measured on the K631, not on this model). It cannot paste text instantly.

### Record one on the keyboard

From Redragon's manual:

1. Choose a profile, M1 to M4. The manual says FN + 1 to 4. That is probably Fn2, because Fn1 + 1 to 4 gives F1 to F4 (not tested).
2. Press **MR**, then the G key you want.
3. Type the macro.
4. Press **MR** again.

A recording keeps your typing pauses, so it plays back slowly. For full speed, put the text in your config instead.

To delete one: choose the profile, press MR, press the G key twice, press MR.

## Factory shortcuts

From Redragon's manual, not all tested:

| Keys | Does |
|---|---|
| Fn1 + `\` | next light effect. This leaves the zone colours |
| Fn2 + Backspace | set key colours by hand. Can overwrite the zone colours |
| Fn2 + Enter | effect colour |
| Fn2 + Z / X | effect speed |
| Fn2 + W | swap W A S D with the arrow keys |
| Fn2 + Win | lock or unlock the Windows key |
| Wheel | volume, or brightness when its button light is white |

## Factory reset

Redragon's manual says holding **FN + Caps Lock for 3 seconds** resets the keyboard and deletes all macros. Run `-Install` again afterwards.

## Fixing problems

| Problem | Try |
|---|---|
| Colours or macros did not change | Unplug and replug |
| Colours are moving again | An effect shortcut was pressed. Run `-Install`, then replug |
| Typing in capitals | Caps + Enter |
| "Expected one keyboard" | Use the USB cable, and connect only one keyboard with this ID |
| "does not have the K632 factory key table" | Different model or version. Do not force it |
| "already customised and there is no backup" | Copy the original `backup/` folder into this project |
| Keys behave wrongly | Run `-Restore` from another keyboard |

Redragon's own manual: [K632_user_manual.pdf](https://cdn.shopify.com/s/files/1/0012/4957/4961/files/K632_user_manual.pdf?v=1717493071)
