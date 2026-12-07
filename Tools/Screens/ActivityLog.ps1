$page = New-Object Windows.Forms.Panel
$page.Dock = 'Fill'
$page.BackColor = $script:Palette.Window
Add-PageHeader $page 'Activity log' 'A local record of actions performed by Windows Utility Pro.'
$refresh = New-UiButton 'Refresh' 'Secondary' 105
$refresh.Location = New-Object Drawing.Point(0,112)
$clear = New-UiButton 'Clear log' 'Danger' 105
$clear.Location = New-Object Drawing.Point(119,112)
$script:LogTextBox = New-Object Windows.Forms.TextBox
$script:LogTextBox.Multiline = $true
$script:LogTextBox.ReadOnly = $true
$script:LogTextBox.ScrollBars = 'Both'
$script:LogTextBox.WordWrap = $false
$script:LogTextBox.Font = $script:Fonts.Mono
$script:LogTextBox.BackColor = $script:Palette.Surface
$script:LogTextBox.ForeColor = $script:Palette.Text
$script:LogTextBox.BorderStyle = 'None'
$script:LogTextBox.Location = New-Object Drawing.Point(0,164)
$script:LogTextBox.Size = New-Object Drawing.Size(970,470)
$script:LogTextBox.Anchor = 'Top,Bottom,Left,Right'
$refresh.Add_Click({ $script:LogTextBox.Text = Get-AppLogContent })
$clear.Add_Click({ if (Confirm-AppAction 'Clear activity log?' 'The local activity log will be emptied.') { Clear-AppLog; $script:LogTextBox.Text = Get-AppLogContent } })
$script:LogTextBox.Text = Get-AppLogContent
$page.Controls.AddRange(@($refresh,$clear,$script:LogTextBox))
$script:PageHost.Controls.Add($page)
