# Redragon K632 onboard setup

Writes zone colours, a Caps Lock arrow layer and macros into a Redragon K632. Start with `README.md`; the format is in `docs/PROTOCOL.md`.

- `horus.ps1 -Check` is read only. Run it first, from Windows PowerShell (from WSL: `powershell.exe -File "$(wslpath -w horus.ps1)" -Check`).
- `-Install` and `-Restore` write to real hardware. Ask the owner first.
- Never write pages other than CC, C6, DC, E0, E4 and D8, and never weaken the factory key table check.
- `backup/` holds the owner's original pages, and `config.local.json` their own macros. Both are gitignored; do not delete it.
- No em dashes in docs.
