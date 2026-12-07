function New-UiPanel {
    param([int]$Padding = 18,[string]$Role='surface')
    $panel = New-Object Windows.Forms.Panel
    $panel.BackColor = $script:Palette.Surface
    $panel.Padding = New-Object Windows.Forms.Padding($Padding)
    $panel.Margin = New-Object Windows.Forms.Padding(0,0,14,14)
    $panel.Tag = $Role
    return $panel
}
function New-UiLabel {
    param([string]$Text,[Drawing.Font]$Font=$script:Fonts.Body,[Drawing.Color]$Color=$script:Palette.Text)
    $label = New-Object Windows.Forms.Label
    $label.Text = $Text
    $label.Font = $Font
    $label.ForeColor = $Color
    $label.AutoSize = $true
    return $label
}
function New-UiButton {
    param([string]$Text,[ValidateSet('Primary','Secondary','Danger','Quiet')][string]$Kind='Primary',[int]$Width=132)
    $button = New-Object Windows.Forms.Button
    $button.Text = $Text
    $button.Size = New-Object Drawing.Size($Width,36)
    $button.FlatStyle = 'Flat'
    $button.FlatAppearance.BorderSize = 0
    $button.Font = $script:Fonts.BodyBold
    $button.Cursor = [Windows.Forms.Cursors]::Hand
    $button.ForeColor = [Drawing.Color]::White
    $button.BackColor = switch ($Kind) {
        'Secondary' {$script:Palette.Surface2}
        'Danger' {$script:Palette.Bad}
        'Quiet' {$script:Palette.Sidebar}
        default {$script:Palette.Accent}
    }
    if ($Kind -eq 'Secondary' -or $Kind -eq 'Quiet') { $button.ForeColor = $script:Palette.Text }
    return $button
}
function New-UiTextBox {
    param([string]$Placeholder='')
    $box = New-Object Windows.Forms.TextBox
    $box.BorderStyle = 'FixedSingle'
    $box.BackColor = $script:Palette.Input
    $box.ForeColor = $script:Palette.Text
    $box.Font = $script:Fonts.Body
    $box.Height = 32
    $box.Tag = $Placeholder
    return $box
}
function New-UiGrid {
    param([string[]]$Columns)
    $grid = New-Object Windows.Forms.DataGridView
    $grid.Dock = 'None'
    $grid.BackgroundColor = $script:Palette.Surface
    $grid.BorderStyle = 'None'
    $grid.AllowUserToAddRows = $false
    $grid.AllowUserToDeleteRows = $false
    $grid.ReadOnly = $true
    $grid.MultiSelect = $false
    $grid.SelectionMode = 'FullRowSelect'
    $grid.AutoSizeColumnsMode = 'Fill'
    $grid.RowHeadersVisible = $false
    $grid.EnableHeadersVisualStyles = $false
    $grid.ColumnHeadersDefaultCellStyle.BackColor = $script:Palette.Surface2
    $grid.ColumnHeadersDefaultCellStyle.ForeColor = $script:Palette.Text
    $grid.DefaultCellStyle.BackColor = $script:Palette.Surface
    $grid.DefaultCellStyle.ForeColor = $script:Palette.Text
    $grid.DefaultCellStyle.SelectionBackColor = $script:Palette.Accent
    $grid.DefaultCellStyle.SelectionForeColor = [Drawing.Color]::White
    $grid.GridColor = $script:Palette.Border
    $grid.Font = $script:Fonts.Body
    foreach ($column in $Columns) { [void]$grid.Columns.Add($column,$column) }
    return $grid
}
function Add-PageHeader {
    param([Windows.Forms.Control]$Parent,[string]$Title,[string]$Subtitle)
    $header = New-Object Windows.Forms.Panel
    $header.Dock = 'Top'
    $header.Height = 92
    $titleLabel = New-UiLabel $Title $script:Fonts.Page
    $titleLabel.Location = New-Object Drawing.Point(0,0)
    $subtitleLabel = New-UiLabel $Subtitle $script:Fonts.Body $script:Palette.Muted
    $subtitleLabel.Location = New-Object Drawing.Point(2,48)
    $header.Controls.AddRange(@($titleLabel,$subtitleLabel))
    $Parent.Controls.Add($header)
    return $header
}
function Add-MetricCard {
    param([Windows.Forms.Control]$Parent,[string]$Caption,[string]$Value,[string]$Footnote,[int]$X,[int]$Y,[int]$Width=210)
    $card = New-UiPanel 16
    $card.Location = New-Object Drawing.Point($X,$Y)
    $card.Size = New-Object Drawing.Size($Width,116)
    $captionLabel = New-UiLabel $Caption $script:Fonts.Small $script:Palette.Muted
    $valueLabel = New-UiLabel $Value $script:Fonts.Metric
    $footLabel = New-UiLabel $Footnote $script:Fonts.Small $script:Palette.Muted
    $captionLabel.Location = New-Object Drawing.Point(16,13)
    $valueLabel.Location = New-Object Drawing.Point(15,35)
    $footLabel.Location = New-Object Drawing.Point(17,84)
    $card.Controls.AddRange(@($captionLabel,$valueLabel,$footLabel))
    $Parent.Controls.Add($card)
    return $card
}
