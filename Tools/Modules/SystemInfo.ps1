function Test-IsAdministrator {
    try {
        $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    }
    catch { return $false }
}

function Get-SystemSnapshot {
    $os = $null
    $cpu = $null
    $computer = $null
    $drive = $null
    try { $os = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop } catch { Write-AppLog "Could not read operating system information: $($_.Exception.Message)" 'WARN' }
    try { $cpu = Get-CimInstance Win32_Processor -ErrorAction Stop | Select-Object -First 1 } catch { }
    try { $computer = Get-CimInstance Win32_ComputerSystem -ErrorAction Stop } catch { }
    try { $drive = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='$($env:SystemDrive)'" -ErrorAction Stop | Select-Object -First 1 } catch { }

    $memoryTotal = 0.0
    if ($null -ne $computer -and $null -ne $computer.TotalPhysicalMemory) { $memoryTotal = [math]::Round(([double]$computer.TotalPhysicalMemory / 1GB),1) }
    $memoryFree = 0.0
    if ($null -ne $os -and $null -ne $os.FreePhysicalMemory) { $memoryFree = [math]::Round(([double]$os.FreePhysicalMemory / 1MB),1) }
    $memoryUsed = [math]::Max(0,[math]::Round(($memoryTotal - $memoryFree),1))
    $diskTotal = 0.0
    $diskFree = 0.0
    if ($null -ne $drive) {
        if ($null -ne $drive.Size) { $diskTotal = [math]::Round(([double]$drive.Size / 1GB),1) }
        if ($null -ne $drive.FreeSpace) { $diskFree = [math]::Round(([double]$drive.FreeSpace / 1GB),1) }
    }
    $uptime = [TimeSpan]::Zero
    if ($null -ne $os -and $null -ne $os.LastBootUpTime) { try { $uptime = New-TimeSpan -Start $os.LastBootUpTime -End (Get-Date) } catch { } }

    return [pscustomobject]@{
        ComputerName = [Environment]::MachineName
        UserName = [Environment]::UserName
        Windows = if ($null -ne $os -and $os.Caption) { [string]$os.Caption } else { 'Windows information unavailable' }
        Version = if ($null -ne $os -and $os.Version) { [string]$os.Version } else { 'Unavailable' }
        Build = if ($null -ne $os -and $os.BuildNumber) { [string]$os.BuildNumber } else { 'Unavailable' }
        Uptime = $uptime
        Cpu = if ($null -ne $cpu -and $cpu.Name) { [string]$cpu.Name } else { 'Unavailable' }
        RamTotal = $memoryTotal
        RamUsed = $memoryUsed
        RamFree = $memoryFree
        DiskTotal = $diskTotal
        DiskFree = $diskFree
        IsAdmin = (Test-IsAdministrator)
    }
}

function Get-InstalledApplications {
    $paths = @(
        'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*'
    )
    foreach ($path in $paths) {
        Get-ItemProperty -Path $path -ErrorAction SilentlyContinue |
            Where-Object { $_.DisplayName -and -not $_.SystemComponent } |
            Select-Object @{n='Name';e={$_.DisplayName}},@{n='Version';e={$_.DisplayVersion}},@{n='Publisher';e={$_.Publisher}},@{n='Uninstall';e={$_.UninstallString}},@{n='Key';e={$_.PSChildName}}
    }
}

function Get-StartupEntries {
    $items = @()
    $runKeys = @(
        'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run',
        'HKLM:\Software\Microsoft\Windows\CurrentVersion\Run',
        'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Run'
    )
    foreach ($key in $runKeys) {
        if (Test-Path -LiteralPath $key) {
            $props = Get-ItemProperty -LiteralPath $key -ErrorAction SilentlyContinue
            if ($null -ne $props) {
                foreach ($property in $props.PSObject.Properties) {
                    if ($property.Name -notin @('PSPath','PSParentPath','PSChildName','PSDrive','PSProvider')) {
                        $items += [pscustomobject]@{Name=$property.Name;Command=[string]$property.Value;Location=$key;Kind='Registry'}
                    }
                }
            }
        }
    }
    $startupFolders = @([Environment]::GetFolderPath('Startup'),[Environment]::GetFolderPath('CommonStartup'))
    foreach ($folder in $startupFolders) {
        if (-not [string]::IsNullOrWhiteSpace($folder) -and (Test-Path -LiteralPath $folder)) {
            Get-ChildItem -LiteralPath $folder -File -ErrorAction SilentlyContinue | ForEach-Object {
                $items += [pscustomobject]@{Name=$_.Name;Command=$_.FullName;Location=$folder;Kind='File'}
            }
        }
    }
    return $items
}
