#Requires -Version 5.1
$ErrorActionPreference = 'Stop'
$script:ProjectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$script:ModuleRoot = Join-Path $script:ProjectRoot 'Modules'
$script:ScreenRoot = Join-Path $script:ProjectRoot 'Screens'
$script:ComponentRoot = Join-Path $script:ProjectRoot 'Components'
$script:AppDataRoot = Join-Path $env:LOCALAPPDATA 'WindowsUtilityPro'
$script:SettingsFile = Join-Path $script:AppDataRoot 'settings.json'
$script:LogFile = Join-Path $script:AppDataRoot 'utility.log'
New-Item -ItemType Directory -Path $script:AppDataRoot -Force | Out-Null
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()
[System.Windows.Forms.Application]::SetCompatibleTextRenderingDefault($false)
$loadOrder = @(
    'Logging.ps1',
    'Confirmation.ps1',
    'Settings.ps1',
    'Theme.ps1',
    'SystemInfo.ps1',
    'ProcessRunner.ps1',
    'Controls.ps1',
    'Navigation.ps1'
)
foreach ($module in $loadOrder) {
    . (Join-Path $script:ModuleRoot $module)
}
Initialize-Settings
Initialize-Theme
Initialize-Application
