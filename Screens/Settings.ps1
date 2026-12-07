$page = New-Object Windows.Forms.Panel
$page.Dock = 'Fill'
$page.BackColor = $script:Palette.Window
Add-PageHeader $page 'Settings' 'Make Windows Utility Pro feel at home on your desktop.'
$card = New-UiPanel 20
$card.Location = New-Object Drawing.Point(0,120)
$card.Size = New-Object Drawing.Size(700,330)
$themeLabel = New-UiLabel 'Appearance' $script:Fonts.Section
$themeLabel.Location = New-Object Drawing.Point(20,20)
$themeDesc = New-UiLabel 'Choose a colour scheme for the application.' $script:Fonts.Small $script:Palette.Muted
$themeDesc.Location = New-Object Drawing.Point(22,50)
$theme = New-Object Windows.Forms.ComboBox
$theme.DropDownStyle = 'DropDownList'
$theme.Items.AddRange(@('Dark','Light'))
$theme.SelectedItem = [string]$script:Settings.Theme
$theme.Location = New-Object Drawing.Point(22,82)
$theme.Size = New-Object Drawing.Size(220,32)
$theme.BackColor = $script:Palette.Input
$theme.ForeColor = $script:Palette.Text
$confirm = New-Object Windows.Forms.CheckBox
$confirm.Text = 'Confirm destructive actions'
$confirm.Checked = [bool]$script:Settings.ConfirmDestructiveActions
$confirm.ForeColor = $script:Palette.Text
$confirm.Location = New-Object Drawing.Point(22,145)
$confirm.Size = New-Object Drawing.Size(260,28)
$save = New-UiButton 'Save settings' 'Primary' 145
$save.Location = New-Object Drawing.Point(22,205)
$theme.Add_SelectedIndexChanged({
    if ($theme.SelectedItem) { Set-ApplicationTheme ([string]$theme.SelectedItem) }
}.GetNewClosure())
$save.Add_Click({
    $script:Settings.ConfirmDestructiveActions = $confirm.Checked
    Save-Settings
    Set-TaskStatus 'Settings saved'
}.GetNewClosure())
$card.Controls.AddRange(@($themeLabel,$themeDesc,$theme,$confirm,$save))
$page.Controls.Add($card)
$script:PageHost.Controls.Add($page)
