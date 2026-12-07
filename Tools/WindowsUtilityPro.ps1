#Requires -Version 5.1
$ErrorActionPreference = 'Stop'
$script:ProjectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$script:ModuleRoot = Join-Path $script:ProjectRoot 'Modules'
$script:ScreenRoot = Join-Path $script:ProjectRoot 'Screens'
$script:ComponentRoot = Join-Path $script:ProjectRoot 'Components'
$script:AppDataRoot = Join-Path $env:LOCALAPPDATA 'WindowsUtilityPro'
$script:SettingsFile = Join-Path $script:AppDataRoot 'settings.json'
$script:LogFile = Join-Path $script:AppDataRoot 'utility.log'

try {
    New-Item -ItemType Directory -Path $script:AppDataRoot -Force | Out-Null
    Add-Type -AssemblyName System.Windows.Forms
    Add-Type -AssemblyName System.Drawing
    [System.Windows.Forms.Application]::EnableVisualStyles()
    [System.Windows.Forms.Application]::SetCompatibleTextRenderingDefault($false)

    $loadOrder = @(
        'Logging.ps1','Confirmation.ps1','Settings.ps1','Theme.ps1',
        'SystemInfo.ps1','ProcessRunner.ps1','Controls.ps1','Navigation.ps1'
    )
    foreach ($module in $loadOrder) {
        $modulePath = Join-Path $script:ModuleRoot $module
        if (-not (Test-Path -LiteralPath $modulePath)) { throw "Required module is missing: $modulePath" }
        . $modulePath
    }
    Initialize-Settings
    Initialize-Theme
    Initialize-Application
}
catch {
    $details = $_.Exception.ToString()
    try {
        [System.IO.File]::AppendAllText($script:LogFile, "[$(Get-Date -Format s)] STARTUP ERROR: $details`r`n", [Text.Encoding]::UTF8)
    } catch { }
    try {
        [void][System.Windows.Forms.MessageBox]::Show($details,'Windows Utility Pro startup error',[System.Windows.Forms.MessageBoxButtons]::OK,[System.Windows.Forms.MessageBoxIcon]::Error)
    } catch { Write-Error $details }
    exit 1
}
