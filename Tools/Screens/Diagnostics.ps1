$page = New-Object Windows.Forms.Panel
$page.Dock = 'Fill'
$page.BackColor = $script:Palette.Window
Add-PageHeader $page 'Diagnostics' 'Run built-in Windows checks and generate useful reports.'
$card = New-UiPanel 20
$card.Location = New-Object Drawing.Point(0,120)
$card.Size = New-Object Drawing.Size(740,360)
$items = @(
    @{Title='System File Checker';Description='Scans protected Windows system files.';Command='sfc.exe';Args=@('/scannow');Admin=$true},
    @{Title='DISM image health';Description='Checks the Windows component store for corruption.';Command='DISM.exe';Args=@('/Online','/Cleanup-Image','/CheckHealth');Admin=$true},
    @{Title='Battery report';Description='Creates an HTML battery report when supported.';Command='powercfg.exe';Args=@('/batteryreport','/output',"$env:USERPROFILE\Desktop\battery-report.html");Admin=$false}
)
$y = 18
foreach ($item in $items) {
    $title = New-UiLabel $item.Title $script:Fonts.Section
    $title.Location = New-Object Drawing.Point(20,$y)
    $desc = New-UiLabel $item.Description $script:Fonts.Small $script:Palette.Muted
    $desc.Location = New-Object Drawing.Point(22,($y+26))
    $button = New-UiButton 'Run' 'Secondary' 90
    $button.Location = New-Object Drawing.Point(610,($y+4))
    $button.Tag = $item
    $button.Add_Click({
        $task = $this.Tag
        if (Confirm-AppAction "Run $($task.Title)?" $task.Description) {
            $exe = $task.Command
            $arguments = $task.Args
            Invoke-AppTask $task.Title ({ & $exe @arguments }.GetNewClosure()) -Elevated:$task.Admin
        }
    }.GetNewClosure())
    $card.Controls.AddRange(@($title,$desc,$button))
    $y += 96
}
$page.Controls.Add($card)
$script:PageHost.Controls.Add($page)
