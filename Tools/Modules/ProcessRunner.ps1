function Invoke-AppTask {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Name,
        [Parameter(Mandatory)][scriptblock]$Action,
        [scriptblock]$Completed,
        [switch]$Elevated
    )

    if ($Elevated -and -not (Test-IsAdministrator)) {
        $answer = [Windows.Forms.MessageBox]::Show(
            'This action requires administrator access. Restart Windows Utility Pro as administrator, then run the action again?',
            'Administrator access',
            [Windows.Forms.MessageBoxButtons]::YesNo,
            [Windows.Forms.MessageBoxIcon]::Question
        )
        if ($answer -eq [Windows.Forms.DialogResult]::Yes) {
            $entryPoint = Join-Path $script:ProjectRoot 'WindowsUtilityPro.ps1'
            Start-Process -FilePath 'powershell.exe' -Verb RunAs -ArgumentList @('-NoProfile','-ExecutionPolicy','Bypass','-File',('"{0}"' -f $entryPoint))
        }
        return $null
    }

    Set-TaskStatus "$Name is running..."
    Write-AppLog "Started task: $Name"
    try {
        [Windows.Forms.Application]::DoEvents()
        $global:LASTEXITCODE = 0
        $captured = @(& $Action 2>&1)
        $exitCode = $global:LASTEXITCODE
        $output = ($captured | Out-String -Width 4096)
        if ($null -eq $output) { $output = '' }

        if ($exitCode -ne 0) {
            Write-AppLog "$Name returned exit code $exitCode" 'WARN'
        }
        Write-AppLog "Finished task: $Name"
        Set-TaskStatus "$Name completed"

        if ($null -ne $Completed) {
            try { & $Completed ([string]$output) }
            catch {
                Write-AppLog "Completion handler failed for ${Name}: $($_.Exception.ToString())" 'ERROR'
                [void][Windows.Forms.MessageBox]::Show(
                    "The command finished, but its results could not be displayed.`r`n`r`n$($_.Exception.Message)",
                    'Result display error',
                    [Windows.Forms.MessageBoxButtons]::OK,
                    [Windows.Forms.MessageBoxIcon]::Warning
                )
            }
        }
        return [string]$output
    }
    catch {
        $message = $_.Exception.ToString()
        Write-AppLog "Task failed (${Name}): $message" 'ERROR'
        Set-TaskStatus "$Name failed"
        [void][Windows.Forms.MessageBox]::Show(
            $_.Exception.Message,
            'Task failed',
            [Windows.Forms.MessageBoxButtons]::OK,
            [Windows.Forms.MessageBoxIcon]::Error
        )
        return $null
    }
}

function Set-TaskStatus {
    param([string]$Message)
    if ($null -ne $script:StatusLabel) {
        if (-not $script:StatusLabel.IsDisposed) {
            $script:StatusLabel.Text = [string]$Message
            $script:StatusLabel.Refresh()
        }
    }
}

function Invoke-ExternalCommand {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$FilePath,[string[]]$Arguments = @())
    $start = New-Object Diagnostics.ProcessStartInfo
    $start.FileName = $FilePath
    $start.Arguments = [string]::Join(' ', $Arguments)
    $start.UseShellExecute = $false
    $start.CreateNoWindow = $true
    $start.RedirectStandardOutput = $true
    $start.RedirectStandardError = $true
    $process = New-Object Diagnostics.Process
    $process.StartInfo = $start
    try {
        [void]$process.Start()
        $stdout = $process.StandardOutput.ReadToEnd()
        $stderr = $process.StandardError.ReadToEnd()
        $process.WaitForExit()
        return [pscustomobject]@{ ExitCode = $process.ExitCode; Output = $stdout; Error = $stderr }
    }
    finally { $process.Dispose() }
}

function Test-WingetAvailable {
    return ($null -ne (Get-Command 'winget.exe' -ErrorAction SilentlyContinue) -or $null -ne (Get-Command 'winget' -ErrorAction SilentlyContinue))
}
