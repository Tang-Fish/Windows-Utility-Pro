$page = New-Object Windows.Forms.Panel
$page.Dock = 'Fill'
$page.BackColor = $script:Palette.Window
Add-PageHeader $page 'Installed applications' 'Review software registered with Windows and launch its uninstaller.'
$search = New-UiTextBox 'Filter applications'
$search.Location = New-Object Drawing.Point(0,112)
$search.Size = New-Object Drawing.Size(420,34)
$refresh = New-UiButton 'Refresh list' 'Secondary' 120
$refresh.Location = New-Object Drawing.Point(434,111)
$remove = New-UiButton 'Uninstall selected' 'Danger' 160
$remove.Location = New-Object Drawing.Point(568,111)
$grid = New-UiGrid @('Name','Version','Publisher','Key')
$grid.Location = New-Object Drawing.Point(0,164)
$grid.Size = New-Object Drawing.Size(970,470)
$grid.Anchor = 'Top,Bottom,Left,Right'
$script:InstalledRows = @(Get-InstalledApplications | Sort-Object Name -Unique)
function Update-InstalledGrid {
    $grid.Rows.Clear()
    foreach ($app in $script:InstalledRows | Where-Object {$_.Name -like "*$($search.Text)*"}) {
        [void]$grid.Rows.Add($app.Name,$app.Version,$app.Publisher,$app.Key)
    }
}
$refresh.Add_Click({ $script:InstalledRows = @(Get-InstalledApplications | Sort-Object Name -Unique); Update-InstalledGrid })
$search.Add_TextChanged({ Update-InstalledGrid })
$remove.Add_Click({
    if ($grid.SelectedRows.Count -eq 0) { return }
    $selectedName = [string]$grid.SelectedRows[0].Cells['Name'].Value
    $app = $script:InstalledRows | Where-Object Name -eq $selectedName | Select-Object -First 1
    if (-not $app -or -not $app.Uninstall) { return }
    if (Confirm-AppAction "Uninstall $selectedName?" 'The selected program uninstall command will be started.') {
        Start-Process cmd.exe -ArgumentList "/c $($app.Uninstall)" 
        Write-AppLog "Launched uninstaller: $selectedName" 'WARN'
    }
}.GetNewClosure())
Update-InstalledGrid
$page.Controls.AddRange(@($search,$refresh,$remove,$grid))
$script:PageHost.Controls.Add($page)
