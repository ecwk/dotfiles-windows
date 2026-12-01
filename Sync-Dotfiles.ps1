#Requires -Version 5.1
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)]
    [ValidateSet('Save', 'Apply')]
    [string]$Mode,

    [ValidateSet('PowerShell', 'WindowsTerminal', 'PowerToys', 'Zed')]
    [string[]]$App = @('PowerShell', 'WindowsTerminal', 'PowerToys', 'Zed'),

    [string]$LocalAppData = [Environment]::GetFolderPath('LocalApplicationData')
)

$ErrorActionPreference = 'Stop'
$documents = [Environment]::GetFolderPath('MyDocuments')
$roaming = [Environment]::GetFolderPath('ApplicationData')
$backupRoot = Join-Path $PSScriptRoot ('.backups/' + (Get-Date -Format 'yyyyMMdd-HHmmss-fffffff'))
$entries = [ordered]@{}

if ($App -contains 'PowerShell') {
    foreach ($edition in 'PowerShell', 'WindowsPowerShell') {
        foreach ($name in 'profile.ps1', 'Microsoft.PowerShell_profile.ps1', 'Microsoft.VSCode_profile.ps1', 'Microsoft.PowerShellISE_profile.ps1') {
            $entries["shell/powershell/$edition/$name"] = Join-Path $documents "$edition/$name"
        }
    }
}

if ($App -contains 'WindowsTerminal') {
    $terminalPaths = [ordered]@{
        stable = 'Packages/Microsoft.WindowsTerminal_8wekyb3d8bbwe/LocalState/settings.json'
        preview = 'Packages/Microsoft.WindowsTerminalPreview_8wekyb3d8bbwe/LocalState/settings.json'
        canary = 'Packages/Microsoft.WindowsTerminalCanary_8wekyb3d8bbwe/LocalState/settings.json'
        unpackaged = 'Microsoft/Windows Terminal/settings.json'
    }
    foreach ($variant in $terminalPaths.Keys) {
        $entries["shell/windows-terminal/$variant/settings.json"] = Join-Path $LocalAppData $terminalPaths[$variant]
    }
}

if ($App -contains 'PowerToys') {
    $powerToysRoot = Join-Path $LocalAppData 'Microsoft/PowerToys'
    $powerToysFiles = @(
        'settings.json'
        'AlwaysOnTop/settings.json'
        'Awake/settings.json'
        'ColorPicker/settings.json'
        'FancyZones/settings.json'
        'FancyZones/custom-layouts.json'
        'FancyZones/layout-hotkeys.json'
        'FancyZones/layout-templates.json'
        'File Locksmith/file-locksmith-settings.json'
        'Image Resizer/image-resizer-settings.json'
        'Keyboard Manager/settings.json'
        'Keyboard Manager/default.json'
        'Measure Tool/settings.json'
        'MouseHighlighter/settings.json'
        'Peek/settings.json'
        'Peek/preview-settings.json'
        'PowerRename/power-rename-settings.json'
        'Shortcut Guide/settings.json'
    )
    foreach ($name in $powerToysFiles) {
        $entries["desktop/powertoys/$name"] = Join-Path $powerToysRoot $name
    }
    $entries['desktop/powertoys/command-palette/settings.json'] = Join-Path $LocalAppData 'Packages/Microsoft.CommandPalette_8wekyb3d8bbwe/LocalState/settings.json'
}

if ($App -contains 'Zed') {
    $zedRoot = Join-Path $roaming 'Zed'
    foreach ($name in 'settings.json', 'keymap.json', 'AGENTS.md') {
        $entries["tools/zed/$name"] = Join-Path $zedRoot $name
    }
    $assetRoot = if ($Mode -eq 'Save') { $zedRoot } else { Join-Path $PSScriptRoot 'tools/zed' }
    foreach ($folder in 'themes', 'snippets') {
        $assetDirectory = Join-Path $assetRoot $folder
        if (Test-Path -LiteralPath $assetDirectory -PathType Container) {
            Get-ChildItem -LiteralPath $assetDirectory -File -Filter '*.json' | ForEach-Object {
                $name = "$folder/$($_.Name)"
                $entries["tools/zed/$name"] = Join-Path $zedRoot $name
            }
        }
    }
}

foreach ($relativePath in $entries.Keys) {
    $repoPath = Join-Path $PSScriptRoot $relativePath
    $livePath = $entries[$relativePath]
    $source, $destination = if ($Mode -eq 'Save') { $livePath, $repoPath } else { $repoPath, $livePath }
    if (-not (Test-Path -LiteralPath $source -PathType Leaf)) { continue }

    $destinationExists = Test-Path -LiteralPath $destination -PathType Leaf
    if ($destinationExists -and (Get-FileHash -LiteralPath $source).Hash -eq (Get-FileHash -LiteralPath $destination).Hash) { continue }

    if ($PSCmdlet.ShouldProcess($destination, "Copy from $source")) {
        if ($Mode -eq 'Apply' -and $destinationExists) {
            $backup = Join-Path $backupRoot $relativePath
            [IO.Directory]::CreateDirectory((Split-Path -Parent $backup)) | Out-Null
            Copy-Item -LiteralPath $destination -Destination $backup
        }
        [IO.Directory]::CreateDirectory((Split-Path -Parent $destination)) | Out-Null
        Copy-Item -LiteralPath $source -Destination $destination -Force
        Write-Output "$Mode $relativePath"
    }
}
