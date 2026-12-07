$page = New-Object Windows.Forms.Panel
$page.Dock = 'Fill'
$page.BackColor = $script:Palette.Window
Add-PageHeader $page 'Network tools' 'Run common connectivity checks and view your active network configuration.'
$ping = New-UiButton 'Ping 1.1.1.1' 'Primary' 135
$ping.Location = New-Object Drawing.Point(0,112)
$dns = New-UiButton 'Flush DNS cache' 'Secondary' 145
$dns.Location = New-Object Drawing.Point(149,112)
$ip = New-UiButton 'Show IP configuration' 'Secondary' 180
$ip.Location = New-Object Drawing.Point(308,112)
$output = New-Object Windows.Forms.TextBox
$output.Multiline = $true
$output.ReadOnly = $true
$output.ScrollBars = 'Vertical'
$output.Font = $script:Fonts.Mono
$output.BackColor = $script:Palette.Surface
$output.ForeColor = $script:Palette.Text
$output.BorderStyle = 'None'
$output.Location = New-Object Drawing.Point(0,164)
$output.Size = New-Object Drawing.Size(970,470)
$output.Anchor = 'Top,Bottom,Left,Right'
$ping.Add_Click({ Invoke-AppTask 'Network ping' ({ ping.exe -n 4 1.1.1.1 }.GetNewClosure()) -Completed ({ $output.Text = $args[0] }.GetNewClosure()) })
$dns.Add_Click({
    if (Confirm-AppAction 'Flush DNS cache?' 'Windows will clear its local DNS resolver cache.') {
        try { $output.Text = ipconfig.exe /flushdns | Out-String } catch { $output.Text = $_.Exception.Message }
    }
}.GetNewClosure())
$ip.Add_Click({ $output.Text = ipconfig.exe /all | Out-String })
$page.Controls.AddRange(@($ping,$dns,$ip,$output))
$script:PageHost.Controls.Add($page)
