function Write-AppLog {
    param(
        [Parameter(Mandatory)][string]$Message,
        [ValidateSet('INFO','WARN','ERROR','SUCCESS')][string]$Level = 'INFO'
    )
    $line = '[{0}] [{1}] {2}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Level, $Message
    try {
        [System.IO.File]::AppendAllText($script:LogFile, $line + [Environment]::NewLine, [Text.Encoding]::UTF8)
    } catch {}
    if ($script:LogTextBox -and -not $script:LogTextBox.IsDisposed) {
        $script:LogTextBox.AppendText($line + [Environment]::NewLine)
    }
}
function Get-AppLogContent {
    if (Test-Path $script:LogFile) {
        return [System.IO.File]::ReadAllText($script:LogFile)
    }
    return ''
}
function Clear-AppLog {
    [System.IO.File]::WriteAllText($script:LogFile, '')
    Write-AppLog 'Log cleared'
}
