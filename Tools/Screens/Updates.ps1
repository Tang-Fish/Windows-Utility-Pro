$page = New-Object Windows.Forms.Panel
$page.Dock = 'Fill'
$page.BackColor = $script:Palette.Window
Add-PageHeader $page 'Software updates' 'Review available package updates before installing them.'

$check = New-UiButton 'Check for updates' 'Primary' 160
$check.Location = New-Object Drawing.Point(0,112)
$selected = New-UiButton 'Update selected' 'Secondary' 145
$selected.Location = New-Object Drawing.Point(174,112)
$upgrade = New-UiButton 'Upgrade all' 'Secondary' 130
$upgrade.Location = New-Object Drawing.Point(333,112)
$grid = New-UiGrid @('Name','Id','Current','Available','Source')
$grid.Location = New-Object Drawing.Point(0,164)
$grid.Size = New-Object Drawing.Size(970,470)
$grid.Anchor = 'Top,Bottom,Left,Right'
$grid.ReadOnly = $true
$grid.MultiSelect = $false
$grid.SelectionMode = 'FullRowSelect'

$resizeUpdates = {
    if ($null -ne $page -and -not $page.IsDisposed -and $null -ne $grid -and -not $grid.IsDisposed) {
        $grid.Width = [Math]::Max(300,$page.ClientSize.Width)
        $grid.Height = [Math]::Max(180,$page.ClientSize.Height - $grid.Top)
    }
}.GetNewClosure()
$page.Add_Resize($resizeUpdates)

$check.Add_Click({
    if (-not (Test-WingetAvailable)) {
        [void][Windows.Forms.MessageBox]::Show('WinGet is unavailable. Install or update App Installer from Microsoft Store.','Updates')
        return
    }
    $check.Enabled = $false
    $check.Text = 'Checking...'
    try {
        $result = Invoke-AppTask 'Check for updates' { & winget.exe upgrade --include-unknown --accept-source-agreements 2>&1 }
        if ($null -eq $result) { return }
        $grid.Rows.Clear()
        $lines = @(([string]$result) -split "`r?`n")
        $tableStarted = $false
        foreach ($line in $lines) {
            if ($line -match '^\s*-{3,}') { $tableStarted = $true; continue }
            if (-not $tableStarted -or [string]::IsNullOrWhiteSpace($line)) { continue }
            $parts = @($line.Trim() -split '\s{2,}')
            if ($parts.Count -ge 4 -and $parts[1] -notmatch '^(Id|[-]+)$') {
                $source = if ($parts.Count -ge 5) { [string]$parts[4] } else { '' }
                [void]$grid.Rows.Add([string]$parts[0],[string]$parts[1],[string]$parts[2],[string]$parts[3],$source)
            }
        }
        if ($grid.Rows.Count -eq 0) {
            [void][Windows.Forms.MessageBox]::Show('No updates were found, or WinGet returned an output format this version could not read.','Update check complete')
        }
    }
    finally { $check.Enabled = $true; $check.Text = 'Check for updates' }
}.GetNewClosure())

$selected.Add_Click({
    if ($grid.SelectedRows.Count -eq 0) {
        [void][Windows.Forms.MessageBox]::Show('Select an application in the list first.','Update selected')
        return
    }
    $id = [string]$grid.SelectedRows[0].Cells['Id'].Value
    if ([string]::IsNullOrWhiteSpace($id)) { return }
    if (-not (Confirm-AppAction "Update $id?" 'WinGet will download and install this update.')) { return }
    $updateAction = { & winget.exe upgrade --id $id --exact --silent --accept-package-agreements --accept-source-agreements }.GetNewClosure()
    $null = Invoke-AppTask "Update $id" $updateAction
    $check.PerformClick()
}.GetNewClosure())

$upgrade.Add_Click({
    if (-not (Test-WingetAvailable)) {
        [void][Windows.Forms.MessageBox]::Show('WinGet is unavailable.','Updates')
        return
    }
    if (-not (Confirm-AppAction 'Upgrade all packages?' 'WinGet will attempt to update every package it can identify.')) { return }
    $null = Invoke-AppTask 'Upgrade all packages' { & winget.exe upgrade --all --silent --accept-package-agreements --accept-source-agreements }
    $check.PerformClick()
}.GetNewClosure())

$page.Controls.AddRange(@($check,$selected,$upgrade,$grid))
$script:PageHost.Controls.Add($page)
