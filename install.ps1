$ErrorActionPreference = 'Stop'

$repoZip = 'https://github.com/Tang-Fish/Windows-Utility-Pro/archive/refs/heads/main.zip'
$installDir = Join-Path $env:LOCALAPPDATA 'Programs\WindowsUtilityPro'
$tempDir = Join-Path $env:TEMP ('WindowsUtilityPro-' + [guid]::NewGuid().ToString('N'))
$zipPath = Join-Path $tempDir 'project.zip'

try {
    Write-Host ''
    Write-Host 'Windows Utility Pro installer' -ForegroundColor Cyan
    Write-Host 'Downloading the latest version...' -ForegroundColor Gray

    New-Item -ItemType Directory -Path $tempDir -Force | Out-Null
    Invoke-WebRequest -Uri $repoZip -OutFile $zipPath
    Expand-Archive -LiteralPath $zipPath -DestinationPath $tempDir -Force

    $extractedRoot = Join-Path $tempDir 'Windows-Utility-Pro-main'
    $entryPoint = Join-Path $extractedRoot 'WindowsUtilityPro.ps1'

    if (-not (Test-Path -LiteralPath $entryPoint)) {
        throw 'WindowsUtilityPro.ps1 was not found in the downloaded project.'
    }

    Write-Host 'Installing files...' -ForegroundColor Gray
    if (Test-Path -LiteralPath $installDir) {
        Remove-Item -LiteralPath $installDir -Recurse -Force
    }

    New-Item -ItemType Directory -Path $installDir -Force | Out-Null
    Copy-Item -Path (Join-Path $extractedRoot '*') -Destination $installDir -Recurse -Force

    $installedScript = Join-Path $installDir 'WindowsUtilityPro.ps1'
    if (-not (Test-Path -LiteralPath $installedScript)) {
        throw 'The application files were copied, but the main script is missing.'
    }

    # Create Start Menu and Desktop shortcuts.
    $shell = New-Object -ComObject WScript.Shell
    $powershellExe = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'

    $startMenuDir = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs'
    $desktopDir = [Environment]::GetFolderPath('Desktop')
    New-Item -ItemType Directory -Path $startMenuDir -Force | Out-Null

    foreach ($shortcutPath in @(
        (Join-Path $startMenuDir 'Windows Utility Pro.lnk'),
        (Join-Path $desktopDir 'Windows Utility Pro.lnk')
    )) {
        $shortcut = $shell.CreateShortcut($shortcutPath)
        $shortcut.TargetPath = $powershellExe
        $shortcut.Arguments = '-NoProfile -ExecutionPolicy Bypass -File "' + $installedScript + '"'
        $shortcut.WorkingDirectory = $installDir
        $shortcut.Description = 'Windows Utility Pro'
        $shortcut.Save()
    }

    Write-Host ''
    Write-Host 'Windows Utility Pro has been installed!' -ForegroundColor Green
    Write-Host "Location: $installDir" -ForegroundColor Gray
    Write-Host 'A Desktop shortcut and Start Menu shortcut have been created.' -ForegroundColor Gray
    Write-Host 'Starting Windows Utility Pro...' -ForegroundColor Cyan

    Start-Process -FilePath $powershellExe -ArgumentList @(
        '-NoProfile',
        '-ExecutionPolicy', 'Bypass',
        '-File', "`"$installedScript`""
    ) -WorkingDirectory $installDir
}
catch {
    Write-Host ''
    Write-Host "Installation failed: $($_.Exception.Message)" -ForegroundColor Red
    throw
}
finally {
    if (Test-Path -LiteralPath $tempDir) {
        Remove-Item -LiteralPath $tempDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}
