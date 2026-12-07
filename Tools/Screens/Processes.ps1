$page = New-Object Windows.Forms.Panel
$page.Dock = 'Fill'
$page.BackColor = $script:Palette.Window
Add-PageHeader $page 'Processes' 'View running processes and inspect their resource usage.'
$refresh = New-UiButton 'Refresh' 'Secondary' 110
$refresh.Location = New-Object Drawing.Point(0,112)
$end = New-UiButton 'End process' 'Danger' 125
$end.Location = New-Object Drawing.Point(124,112)
$grid = New-UiGrid @('Name','PID','CPU time','Memory MB')
$grid.Location = New-Object Drawing.Point(0,164)
$grid.Size = New-Object Drawing.Size(970,470)
$grid.Anchor = 'Top,Bottom,Left,Right'
$load = {
    $grid.Rows.Clear()
    foreach ($proc in Get-Process | Sort-Object WorkingSet64 -Descending) {
        [void]$grid.Rows.Add($proc.ProcessName,$proc.Id,[math]::Round($proc.CPU,1),[math]::Round($proc.WorkingSet64/1MB,1))
    }
}.GetNewClosure()
$refresh.Add_Click($load)
$end.Add_Click({
    if ($grid.SelectedRows.Count -eq 0) { return }
    $pidValue = [int]$grid.SelectedRows[0].Cells['PID'].Value
    $name = [string]$grid.SelectedRows[0].Cells['Name'].Value
    if (Confirm-AppAction "End $name?" 'Unsaved work in this process may be lost.') {
        try { Stop-Process -Id $pidValue -Force; Write-AppLog "Ended process $name ($pidValue)" 'WARN'; & $load } catch { [Windows.Forms.MessageBox]::Show($_.Exception.Message,'Could not end process') | Out-Null }
    }
}.GetNewClosure())
& $load
$page.Controls.AddRange(@($refresh,$end,$grid))
$script:PageHost.Controls.Add($page)
