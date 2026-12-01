# dotfiles-windows

Personal Windows configuration grouped by package. The apps keep their live settings in their usual Windows folders. This repo stores copies for review and restore.

| Package | Settings |
| --- | --- |
| `shell/powershell` | User profile scripts for PowerShell 7 and Windows PowerShell, when present in Documents |
| `shell/windows-terminal` | Terminal `settings.json`, grouped by installation variant |
| `desktop/powertoys` | General settings, selected utility preferences, keyboard remaps, portable FancyZones layouts, and Command Palette settings |
| `tools/zed` | User settings, keymap, instructions, and any top-level JSON themes or snippets |

## Save changes

```powershell
.\Sync-Dotfiles.ps1 -Mode Save
git status --short
git diff
```

Use `-App Zed` (or `-App PowerShell,WindowsTerminal`) to limit the operation. Review new files and staged changes before committing, including any paths, environment values, or credentials stored in app preferences. If you intentionally delete a live setting file, remove its tracked copy explicitly.

## Restore on another PC

Install the apps and open them once. Close them before restoring and select the apps you want to restore. Preview first.

```powershell
.\Sync-Dotfiles.ps1 -Mode Apply -WhatIf
.\Sync-Dotfiles.ps1 -Mode Apply
```

The script backs up each replaced file under the ignored `.backups/` folder. Restore a backup by copying it over the same live file. Terminal variants have separate destinations. If you switch variants or use portable Terminal, open that variant's settings file in Terminal and copy or merge the saved JSON manually. Assign FancyZones layouts to monitors after restoring. The live monitor assignments contain hardware identifiers and stay on the PC.

PowerShell had no user profile at the standard locations during initial capture. Run `$PROFILE | Select-Object *` in the shell you use to see its available profile paths. If you add a user profile later, run the save command again. PowerShell modules are installed separately.
