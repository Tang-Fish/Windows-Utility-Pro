$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$required = @(
    'WindowsUtilityPro.ps1','Modules\Logging.ps1','Modules\Confirmation.ps1',
    'Modules\Settings.ps1','Modules\Theme.ps1','Modules\SystemInfo.ps1',
    'Modules\ProcessRunner.ps1','Modules\Controls.ps1','Modules\Navigation.ps1',
    'Screens\Dashboard.ps1','Screens\AppInstaller.ps1','Screens\Updates.ps1',
    'Screens\Uninstaller.ps1','Screens\Startup.ps1','Screens\Processes.ps1',
    'Screens\Services.ps1','Screens\Cleanup.ps1','Screens\Network.ps1',
    'Screens\Diagnostics.ps1','Screens\Tweaks.ps1','Screens\Settings.ps1',
    'Screens\ActivityLog.ps1'
)
$missing = @($required | Where-Object { -not (Test-Path -LiteralPath (Join-Path $root $_)) })
if ($missing.Count -gt 0) { throw "Missing project files:`r`n$($missing -join "`r`n")" }
$parseFailures = @()
$files = @(Get-ChildItem -LiteralPath $root -Filter '*.ps1' -Recurse -File)
foreach ($file in $files) {
    $tokens = $null; $errors = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile($file.FullName,[ref]$tokens,[ref]$errors)
    foreach ($parseError in $errors) {
        $parseFailures += [pscustomobject]@{File=$file.FullName;Line=$parseError.Extent.StartLineNumber;Column=$parseError.Extent.StartColumnNumber;Message=$parseError.Message}
    }
}
if ($parseFailures.Count -gt 0) {
    $parseFailures | Format-Table -AutoSize | Out-String | Write-Host
    throw "$($parseFailures.Count) PowerShell syntax error(s) found."
}
$runner = Get-Content -LiteralPath (Join-Path $root 'Modules\ProcessRunner.ps1') -Raw
if ($runner -match 'BackgroundWorker|RunspaceFactory') { throw 'Unexpected threaded runner code found. The current build intentionally uses the main UI runspace.' }
Write-Host "PASS: $($required.Count) required files found."
Write-Host "PASS: $($files.Count) PowerShell files passed the PowerShell parser."
Write-Host 'PASS: BackgroundWorker/runspace implementation is not present.'
Write-Host 'NOTE: This is a static check. Test actual Windows features before relying on system-changing actions.'
