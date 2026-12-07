function Write-AppLog {
    param(
        [Parameter(Mandatory)][string]$Message,
        [ValidateSet('INFO','WARN','ERROR','SUCCESS')][string]$Level = 'INFO'
    )
    $line = '[{0}] [{1}] {2}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Level, $Message
    try {
        if (-not [string]::IsNullOrWhiteSpace($script:LogFile)) {
            [System.IO.File]::AppendAllText($script:LogFile, $line + [Environment]::NewLine, [Text.Encoding]::UTF8)
        }
    } catch { }
    if ($null -ne $script:LogTextBox) {
        try { if (-not $script:LogTextBox.IsDisposed) { $script:LogTextBox.AppendText($line + [Environment]::NewLine) } } catch { }
    }
}
function Get-AppLogContent {
    if (-not [string]::IsNullOrWhiteSpace($script:LogFile) -and (Test-Path -LiteralPath $script:LogFile)) {
        try { return [System.IO.File]::ReadAllText($script:LogFile) } catch { return "Could not read log: $($_.Exception.Message)" }
    }
    return ''
}
function Clear-AppLog {
    try {
        [System.IO.File]::WriteAllText($script:LogFile, '')
        Write-AppLog 'Log cleared'
    } catch { Write-AppLog "Could not clear log: $($_.Exception.Message)" 'ERROR' }
}
