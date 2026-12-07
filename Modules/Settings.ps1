function Initialize-Settings {
    $script:Settings = [ordered]@{
        Theme = 'Dark'
        Accent = 'Blue'
        WindowWidth = 1440
        WindowHeight = 920
        ConfirmDestructiveActions = $true
        RefreshInterval = 5
        LastPage = 'Dashboard'
    }
    if ($script:Settings.Theme -notin @('Dark','Light')) { $script:Settings.Theme = 'Dark' }
    if (Test-Path $script:SettingsFile) {
        try {
            $saved = Get-Content -LiteralPath $script:SettingsFile -Raw | ConvertFrom-Json
            foreach ($property in $saved.PSObject.Properties) {
                if ($script:Settings.Contains($property.Name)) {
                    $script:Settings[$property.Name] = $property.Value
                }
            }
            if ($script:Settings.Theme -notin @('Dark','Light')) { $script:Settings.Theme = 'Dark' }
            if ([int]$script:Settings.WindowWidth -lt 900) { $script:Settings.WindowWidth = 1440 }
            if ([int]$script:Settings.WindowHeight -lt 650) { $script:Settings.WindowHeight = 920 }
        } catch {
            Write-AppLog "Settings could not be loaded: $($_.Exception.Message)" 'WARN'
        }
    }
}
function Save-Settings {
    try {
        $script:Settings | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $script:SettingsFile -Encoding UTF8
        Write-AppLog 'Settings saved' 'SUCCESS'
    } catch {
        Write-AppLog "Settings could not be saved: $($_.Exception.Message)" 'ERROR'
    }
}
