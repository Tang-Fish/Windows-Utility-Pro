$page = New-Object Windows.Forms.Panel
$page.Dock = 'Fill'
$page.BackColor = $script:Palette.Window
Add-PageHeader $page 'Storage cleanup' 'Remove temporary files from your user and Windows temporary folders.'
$card = New-UiPanel 20
$card.Location = New-Object Drawing.Point(0,120)
$card.Size = New-Object Drawing.Size(700,270)
$title = New-UiLabel 'Temporary files' $script:Fonts.Section
$title.Location = New-Object Drawing.Point(20,20)
$description = New-UiLabel 'The cleanup targets temporary folders only. Files currently in use may be skipped.' $script:Fonts.Body $script:Palette.Muted
$description.Location = New-Object Drawing.Point(20,58)
$description.MaximumSize = New-Object Drawing.Size(640,0)
$scan = New-UiButton 'Calculate space' 'Secondary' 150
$scan.Location = New-Object Drawing.Point(20,115)
$clean = New-UiButton 'Clean temporary files' 'Danger' 180
$clean.Location = New-Object Drawing.Point(185,115)
$result = New-UiLabel 'No scan has been run yet.' $script:Fonts.Section
$result.Location = New-Object Drawing.Point(20,175)
$scan.Add_Click({
    $total = 0
    foreach ($folder in @($env:TEMP,(Join-Path $env:WINDIR 'Temp'))) {
        if (Test-Path $folder) { $total += (Get-ChildItem $folder -File -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum }
    }
    $result.Text = '{0:N1} MB of temporary files found' -f ($total/1MB)
}.GetNewClosure())
$clean.Add_Click({
    if (Confirm-AppAction 'Clean temporary files?' 'Files in the user and Windows temporary folders will be deleted where possible.') {
        Invoke-AppTask 'Temporary file cleanup' {
            $removed = 0
            foreach ($folder in @($env:TEMP,(Join-Path $env:WINDIR 'Temp'))) {
                if (Test-Path $folder) {
                    Get-ChildItem $folder -Force -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
                    $removed++
                }
            }
            "Cleanup checked $removed temporary locations."
        } -Completed { $result.Text = 'Cleanup finished. Re-scan to see remaining files.' }
    }
}.GetNewClosure())
$card.Controls.AddRange(@($title,$description,$scan,$clean,$result))
$page.Controls.Add($card)
$script:PageHost.Controls.Add($page)
