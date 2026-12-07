$page = New-Object Windows.Forms.Panel
$page.Dock = 'Fill'
$page.BackColor = $script:Palette.Window
Add-PageHeader $page 'Windows services' 'Inspect service state. Changing service configuration requires care.'
$refresh = New-UiButton 'Refresh' 'Secondary' 110
$refresh.Location = New-Object Drawing.Point(0,112)
$start = New-UiButton 'Start' 'Primary' 90
$start.Location = New-Object Drawing.Point(124,112)
$stop = New-UiButton 'Stop' 'Danger' 90
$stop.Location = New-Object Drawing.Point(228,112)
$grid = New-UiGrid @('Name','Display name','Status','Start type')
$grid.Location = New-Object Drawing.Point(0,164)
$grid.Size = New-Object Drawing.Size(970,470)
$grid.Anchor = 'Top,Bottom,Left,Right'
$load = {
    $grid.Rows.Clear()
    foreach ($svc in Get-CimInstance Win32_Service | Sort-Object DisplayName) {
        [void]$grid.Rows.Add($svc.Name,$svc.DisplayName,$svc.State,$svc.StartMode)
    }
}.GetNewClosure()
$refresh.Add_Click($load)
$start.Add_Click({
    if ($grid.SelectedRows.Count -eq 0) { return }
    $name = [string]$grid.SelectedRows[0].Cells['Name'].Value
    if (Confirm-AppAction "Start service $name?" 'The service will be started.') { try { Start-Service -Name $name -ErrorAction Stop; & $load } catch { [Windows.Forms.MessageBox]::Show($_.Exception.Message,'Service error') | Out-Null } }
}.GetNewClosure())
$stop.Add_Click({
    if ($grid.SelectedRows.Count -eq 0) { return }
    $name = [string]$grid.SelectedRows[0].Cells['Name'].Value
    if (Confirm-AppAction "Stop service $name?" 'Stopping a Windows service can affect apps or Windows features.') { try { Stop-Service -Name $name -Force -ErrorAction Stop; & $load } catch { [Windows.Forms.MessageBox]::Show($_.Exception.Message,'Service error') | Out-Null } }
}.GetNewClosure())
& $load
$page.Controls.AddRange(@($refresh,$start,$stop,$grid))
$script:PageHost.Controls.Add($page)
