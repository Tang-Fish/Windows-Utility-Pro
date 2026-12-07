function Test-IsAdministrator {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}
function Get-SystemSnapshot {
    $os = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop
    $cpu = Get-CimInstance Win32_Processor -ErrorAction SilentlyContinue | Select-Object -First 1
    $computer = Get-CimInstance Win32_ComputerSystem -ErrorAction Stop
    $drive = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='$($env:SystemDrive)'" -ErrorAction SilentlyContinue | Select-Object -First 1

    $memoryTotal = [math]::Round(([double]$computer.TotalPhysicalMemory / 1GB),1)
    $memoryFree = [math]::Round(([double]$os.FreePhysicalMemory / 1MB),1)
    $memoryUsed = [math]::Max(0,[math]::Round(($memoryTotal - $memoryFree),1))
    $diskTotal = if ($null -ne $drive -and $drive.Size) { [math]::Round(([double]$drive.Size / 1GB),1) } else { 0 }
    $diskFree = if ($null -ne $drive -and $drive.FreeSpace) { [math]::Round(([double]$drive.FreeSpace / 1GB),1) } else { 0 }

    [pscustomobject]@{
        ComputerName = $env:COMPUTERNAME
        UserName = [Environment]::UserName
        Windows = [string]$os.Caption
        Version = [string]$os.Version
        Build = [string]$os.BuildNumber
        Uptime = (New-TimeSpan -Start $os.LastBootUpTime -End (Get-Date))
        Cpu = if ($null -ne $cpu) { [string]$cpu.Name } else { 'Unavailable' }
        RamTotal = $memoryTotal
        RamUsed = $memoryUsed
        RamFree = $memoryFree
        DiskTotal = $diskTotal
        DiskFree = $diskFree
        IsAdmin = Test-IsAdministrator
    }
}
function Get-InstalledApplications {
    $paths = @(
        'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*'
    )
    foreach ($path in $paths) {
        Get-ItemProperty $path -ErrorAction SilentlyContinue |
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
        if (Test-Path $key) {
            $props = Get-ItemProperty $key
            foreach ($property in $props.PSObject.Properties) {
                if ($property.Name -notin 'PSPath','PSParentPath','PSChildName','PSDrive','PSProvider') {
                    $items += [pscustomobject]@{Name=$property.Name;Command=[string]$property.Value;Location=$key;Kind='Registry'}
                }
            }
        }
    }
    $startupFolders = @(
        [Environment]::GetFolderPath('Startup'),
        [Environment]::GetFolderPath('CommonStartup')
    )
    foreach ($folder in $startupFolders) {
        if (Test-Path $folder) {
            Get-ChildItem $folder -File -ErrorAction SilentlyContinue | ForEach-Object {
                $items += [pscustomobject]@{Name=$_.Name;Command=$_.FullName;Location=$folder;Kind='File'}
            }
        }
    }
    return $items
}
