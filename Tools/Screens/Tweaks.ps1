$page = New-Object Windows.Forms.Panel
$page.Dock = 'Fill'
$page.BackColor = $script:Palette.Window
Add-PageHeader $page 'System tweaks' 'Small preference switches. Each change is reversible.'
$card = New-UiPanel 20
$card.Location = New-Object Drawing.Point(0,120)
$card.Size = New-Object Drawing.Size(760,350)
$entries = @(
    @{Name='Show file extensions';Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced';Value='HideFileExt';Enabled=0;Disabled=1;Description='Show extensions such as .txt and .jpg in File Explorer.'},
    @{Name='Show hidden files';Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced';Value='Hidden';Enabled=1;Disabled=2;Description='Show files and folders marked as hidden.'}
)
$y = 20
foreach ($entry in $entries) {
    $label = New-UiLabel $entry.Name $script:Fonts.Section
    $label.Location = New-Object Drawing.Point(20,$y)
    $desc = New-UiLabel $entry.Description $script:Fonts.Small $script:Palette.Muted
    $desc.Location = New-Object Drawing.Point(22,($y+28))
    $check = New-Object Windows.Forms.CheckBox
    $check.Text = 'Enabled'
    $check.ForeColor = $script:Palette.Text
    $check.Font = $script:Fonts.Body
    $check.Location = New-Object Drawing.Point(600,($y+12))
    $check.Size = New-Object Drawing.Size(100,28)
    $current = (Get-ItemProperty -Path $entry.Path -Name $entry.Value -ErrorAction SilentlyContinue).($entry.Value)
    $check.Checked = ($current -eq $entry.Enabled)
    $check.Tag = $entry
    $check.Add_CheckedChanged({
        $data = $this.Tag
        $value = if ($this.Checked) {$data.Enabled} else {$data.Disabled}
        try {
            Set-ItemProperty -Path $data.Path -Name $data.Value -Value $value -ErrorAction Stop
            Write-AppLog "Changed tweak: $($data.Name) = $($this.Checked)" 'SUCCESS'
        } catch {
            [Windows.Forms.MessageBox]::Show($_.Exception.Message,'Could not apply tweak') | Out-Null
        }
    }.GetNewClosure())
    $card.Controls.AddRange(@($label,$desc,$check))
    $y += 100
}
$page.Controls.Add($card)
$script:PageHost.Controls.Add($page)
