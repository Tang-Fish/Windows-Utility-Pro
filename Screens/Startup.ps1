$page = New-Object Windows.Forms.Panel
$page.Dock = 'Fill'
$page.BackColor = $script:Palette.Window
Add-PageHeader $page 'Startup apps' 'Inspect programs configured to launch when you sign in.'
$refresh = New-UiButton 'Refresh' 'Secondary' 110
$refresh.Location = New-Object Drawing.Point(0,112)
$grid = New-UiGrid @('Name','Command','Location','Type')
$grid.Location = New-Object Drawing.Point(0,164)
$grid.Size = New-Object Drawing.Size(970,470)
$grid.Anchor = 'Top,Bottom,Left,Right'
$load = {
    $grid.Rows.Clear()
    foreach ($entry in Get-StartupEntries) { [void]$grid.Rows.Add($entry.Name,$entry.Command,$entry.Location,$entry.Kind) }
}.GetNewClosure()
$refresh.Add_Click($load)
& $load
$page.Controls.AddRange(@($refresh,$grid))
$script:PageHost.Controls.Add($page)
