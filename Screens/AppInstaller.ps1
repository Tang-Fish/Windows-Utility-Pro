$page = New-Object Windows.Forms.Panel
$page.Dock = 'Fill'
$page.BackColor = $script:Palette.Window

Add-PageHeader $page 'App installer' 'Find and install applications through the Windows Package Manager.'

$search = New-UiTextBox 'Search packages'
$search.Location = New-Object Drawing.Point(0,112)
$search.Size = New-Object Drawing.Size(420,34)
$search.Anchor = 'Top,Left'
$search.Text = 'Firefox'

$find = New-UiButton 'Search' 'Primary' 110
$find.Location = New-Object Drawing.Point(435,111)
$find.Anchor = 'Top,Right'

$install = New-UiButton 'Install selected' 'Primary' 145
$install.Location = New-Object Drawing.Point(555,111)
$install.Anchor = 'Top,Right'

$grid = New-UiGrid @('Name','Id','Version','Source')
$grid.Dock = 'None'
$grid.Location = New-Object Drawing.Point(0,164)
$grid.Size = New-Object Drawing.Size(970,430)
$grid.Anchor = 'Top,Bottom,Left,Right'
$grid.AllowUserToResizeRows = $false
$grid.RowHeadersVisible = $false
$grid.AutoSizeRowsMode = 'None'

$layoutInstallerControls = {
    $rightEdge = $page.ClientSize.Width
    $install.Left = [Math]::Max(0,$rightEdge - $install.Width)
    $find.Left = [Math]::Max(0,$install.Left - $find.Width - 10)
    $search.Width = [Math]::Max(220,$find.Left - $search.Left - 10)
    $grid.Width = [Math]::Max(300,$rightEdge - $grid.Left)
    $grid.Height = [Math]::Max(180,$page.ClientSize.Height - $grid.Top)
}.GetNewClosure()

$page.Add_Resize($layoutInstallerControls)
& $layoutInstallerControls

$find.Add_Click({
    if (-not (Test-WingetAvailable)) {
        [Windows.Forms.MessageBox]::Show(
            'WinGet was not found. Install App Installer from Microsoft Store.',
            'WinGet unavailable',
            [Windows.Forms.MessageBoxButtons]::OK,
            [Windows.Forms.MessageBoxIcon]::Warning
        ) | Out-Null
        return
    }

    $query = $search.Text.Trim()
    if ([string]::IsNullOrWhiteSpace($query)) {
        [Windows.Forms.MessageBox]::Show('Enter an application name to search for.','Search packages') | Out-Null
        return
    }

    $action = {
        winget search --name $query --accept-source-agreements
    }.GetNewClosure()

    $completed = {
        param($output)

        $grid.Rows.Clear()
        $lines = @($output -split "`r?`n")
        $startIndex = 0

        for ($i = 0; $i -lt $lines.Count; $i++) {
            if ($lines[$i] -match '^-{3,}') {
                $startIndex = $i + 1
                break
            }
        }

        for ($i = $startIndex; $i -lt $lines.Count; $i++) {
            $line = $lines[$i].Trim()
            if (-not $line) { continue }

            $parts = @($line -split '\s{2,}')
            if ($parts.Count -ge 2) {
                $name = $parts[0].Trim()
                $id = $parts[1].Trim()
                $version = if ($parts.Count -gt 2) { $parts[2].Trim() } else { '' }
                $source = if ($parts.Count -gt 3) { $parts[3].Trim() } else { '' }

                if ($id -and $id -notmatch '^[-]+$') {
                    [void]$grid.Rows.Add($name,$id,$version,$source)
                }
            }
        }

        if ($grid.Rows.Count -eq 0) {
            [Windows.Forms.MessageBox]::Show(
                'No packages were found. Try a shorter search term.',
                'Search complete'
            ) | Out-Null
        }
    }.GetNewClosure()

    Invoke-AppTask 'Search packages' $action -Completed $completed
}.GetNewClosure())

$install.Add_Click({
    if ($grid.SelectedRows.Count -eq 0) {
        [Windows.Forms.MessageBox]::Show('Select an application from the results first.','Install application') | Out-Null
        return
    }

    $id = [string]$grid.SelectedRows[0].Cells['Id'].Value
    if ([string]::IsNullOrWhiteSpace($id)) { return }

    if (Confirm-AppAction "Install $id?" 'WinGet will download and install this package.') {
        $action = {
            winget install --id $id --exact --silent --accept-package-agreements --accept-source-agreements
        }.GetNewClosure()

        Invoke-AppTask "Install $id" $action
    }
}.GetNewClosure())

$page.Controls.AddRange(@($search,$find,$install,$grid))
$script:PageHost.Controls.Add($page)
