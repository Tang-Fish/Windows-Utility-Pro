$page = New-Object Windows.Forms.Panel
$page.Dock = 'Fill'
$page.BackColor = $script:Palette.Window
Add-PageHeader $page 'App installer' 'Find and install applications through the Windows Package Manager.'
$search = New-UiTextBox 'Search packages'
$search.Location = New-Object Drawing.Point(0,112)
$search.Size = New-Object Drawing.Size(420,34)
$search.Text = 'Firefox'
$find = New-UiButton 'Search' 'Primary' 110
$find.Location = New-Object Drawing.Point(435,111)
$install = New-UiButton 'Install selected' 'Primary' 145
$install.Location = New-Object Drawing.Point(555,111)
$grid = New-UiGrid @('Name','Id','Version','Source')
$grid.Location = New-Object Drawing.Point(0,164)
$grid.Size = New-Object Drawing.Size(970,430)
$grid.Anchor = 'Top,Bottom,Left,Right'
$grid.AllowUserToResizeRows = $false

$layoutInstaller = {
    $right = $page.ClientSize.Width
    $install.Left = [Math]::Max(0,$right - $install.Width)
    $find.Left = [Math]::Max(0,$install.Left - $find.Width - 10)
    $search.Width = [Math]::Max(180,$find.Left - 10)
    $grid.Width = [Math]::Max(300,$right)
    $grid.Height = [Math]::Max(180,$page.ClientSize.Height - $grid.Top)
}.GetNewClosure()
$page.Add_Resize($layoutInstaller)
& $layoutInstaller

$find.Add_Click({
    if (-not (Test-WingetAvailable)) {
        [void][Windows.Forms.MessageBox]::Show('WinGet was not found. Install App Installer from Microsoft Store.','WinGet unavailable')
        return
    }
    $query = [string]$search.Text
    if ([string]::IsNullOrWhiteSpace($query)) {
        [void][Windows.Forms.MessageBox]::Show('Enter an application name to search for.','Search packages')
        return
    }
    $action = { & winget.exe search --name $query --accept-source-agreements 2>&1 }.GetNewClosure()
    $output = Invoke-AppTask 'Search packages' $action
    if ($null -eq $output) { return }
    $grid.Rows.Clear()
    $lines = @(([string]$output) -split "`r?`n")
    $started = $false
    foreach ($line in $lines) {
        if ($line -match '^\s*-{3,}') { $started = $true; continue }
        if (-not $started -or [string]::IsNullOrWhiteSpace($line)) { continue }
        $parts = @($line.Trim() -split '\s{2,}')
        if ($parts.Count -ge 2) {
            $name = [string]$parts[0]
            $id = [string]$parts[1]
            $version = if ($parts.Count -ge 3) { [string]$parts[2] } else { '' }
            $source = if ($parts.Count -ge 4) { [string]$parts[3] } else { '' }
            if (-not [string]::IsNullOrWhiteSpace($id) -and $id -notmatch '^[-]+$') {
                [void]$grid.Rows.Add($name,$id,$version,$source)
            }
        }
    }
    if ($grid.Rows.Count -eq 0) {
        [void][Windows.Forms.MessageBox]::Show('No packages were found, or WinGet returned an unfamiliar result format.','Search complete')
    }
}.GetNewClosure())

$install.Add_Click({
    if ($grid.SelectedRows.Count -eq 0) {
        [void][Windows.Forms.MessageBox]::Show('Select an application from the results first.','Install application')
        return
    }
    $id = [string]$grid.SelectedRows[0].Cells['Id'].Value
    if ([string]::IsNullOrWhiteSpace($id)) { return }
    if (-not (Confirm-AppAction "Install $id?" 'WinGet will download and install this package.')) { return }
    $action = { & winget.exe install --id $id --exact --silent --accept-package-agreements --accept-source-agreements }.GetNewClosure()
    $null = Invoke-AppTask "Install $id" $action
}.GetNewClosure())

$page.Controls.AddRange(@($search,$find,$install,$grid))
$script:PageHost.Controls.Add($page)
