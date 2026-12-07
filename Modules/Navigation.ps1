$script:NavButtons = @()
function Initialize-Application {
    $script:MainForm = New-Object Windows.Forms.Form
    $script:MainForm.Text = 'Windows Utility Pro'
    $script:MainForm.StartPosition = 'CenterScreen'
    $script:MainForm.MinimumSize = New-Object Drawing.Size(1120,720)
    $script:MainForm.Size = New-Object Drawing.Size([int]$script:Settings.WindowWidth,[int]$script:Settings.WindowHeight)
    $script:MainForm.BackColor = $script:Palette.Window
    $script:MainForm.ForeColor = $script:Palette.Text
    $script:MainForm.Font = $script:Fonts.Body
    $script:MainForm.KeyPreview = $true
    $script:MainForm.Add_FormClosing({
        $script:Settings.WindowWidth = $script:MainForm.Width
        $script:Settings.WindowHeight = $script:MainForm.Height
        Save-Settings
    })
    $script:Shell = New-Object Windows.Forms.TableLayoutPanel
    $script:Shell.Dock = 'Fill'
    $script:Shell.ColumnCount = 2
    $script:Shell.RowCount = 1
    $script:Shell.ColumnStyles.Add((New-Object Windows.Forms.ColumnStyle([Windows.Forms.SizeType]::Absolute,248)))
    $script:Shell.ColumnStyles.Add((New-Object Windows.Forms.ColumnStyle([Windows.Forms.SizeType]::Percent,100)))
    $script:MainForm.Controls.Add($script:Shell)
    $script:Sidebar = New-Object Windows.Forms.Panel
    $script:Sidebar.Dock = 'Fill'
    $script:Sidebar.AutoScroll = $true
    $script:Sidebar.BackColor = $script:Palette.Sidebar
    $script:Sidebar.Padding = New-Object Windows.Forms.Padding(16,20,14,14)
    $script:Sidebar.Tag = 'sidebar'
    $script:Shell.Controls.Add($script:Sidebar,0,0)
    $script:ContentRoot = New-Object Windows.Forms.Panel
    $script:ContentRoot.Dock = 'Fill'
    $script:ContentRoot.BackColor = $script:Palette.Window
    $script:ContentRoot.Padding = New-Object Windows.Forms.Padding(26,20,20,16)
    $script:ContentRoot.Tag = 'canvas'
    $script:Shell.Controls.Add($script:ContentRoot,1,0)
    Build-Sidebar
    Build-TopBar
    $script:PageHost = New-Object Windows.Forms.Panel
    $script:PageHost.Dock = 'Fill'
    $script:PageHost.BackColor = $script:Palette.Window
    $script:PageHost.Tag = 'canvas'
    $script:ContentRoot.Controls.Add($script:PageHost)
    if ($script:TopBar) { $script:TopBar.BringToFront() }
    Show-AppPage ([string]$script:Settings.LastPage)
    [Windows.Forms.Application]::Run($script:MainForm)
}
function Build-Sidebar {
    $brand = New-UiLabel 'WINUTIL PRO' $script:Fonts.Brand
    $brand.Location = New-Object Drawing.Point(5,4)
    $version = New-UiLabel 'SYSTEM CONTROL CENTER' $script:Fonts.Small $script:Palette.Muted
    $version.Location = New-Object Drawing.Point(7,34)
    $script:Sidebar.Controls.AddRange(@($brand,$version))
    $groups = [ordered]@{
        'WORKSPACE' = @(
            @{Name='Dashboard';Icon='[D]'},
            @{Name='App Installer';Icon='[+]'},
            @{Name='Updates';Icon='[U]'},
            @{Name='Uninstaller';Icon='[X]'}
        )
        'SYSTEM' = @(
            @{Name='Startup Apps';Icon='[S]'},
            @{Name='Processes';Icon='[P]'},
            @{Name='Services';Icon='[C]'},
            @{Name='Cleanup';Icon='[C]'},
            @{Name='Network';Icon='[N]'},
            @{Name='Diagnostics';Icon='[D]'},
            @{Name='Tweaks';Icon='[T]'}
        )
        'PREFERENCES' = @(
            @{Name='Settings';Icon='[C]'},
            @{Name='Activity Log';Icon='[L]'}
        )
    }
    $y = 78
    foreach ($group in $groups.Keys) {
        $heading = New-UiLabel $group $script:Fonts.Small $script:Palette.Muted
        $heading.Location = New-Object Drawing.Point(8,$y)
        $script:Sidebar.Controls.Add($heading)
        $y += 27
        foreach ($item in $groups[$group]) {
            $button = New-Object Windows.Forms.Button
            $button.Text = "$($item.Icon)    $($item.Name)"
            $button.TextAlign = 'MiddleLeft'
            $button.FlatStyle = 'Flat'
            $button.FlatAppearance.BorderSize = 0
            $button.Size = New-Object Drawing.Size(210,38)
            $button.Location = New-Object Drawing.Point(0,$y)
            $button.BackColor = $script:Palette.Sidebar
            $button.ForeColor = $script:Palette.Muted
            $button.Font = $script:Fonts.Body
            $button.Cursor = [Windows.Forms.Cursors]::Hand
            $button.Tag = $item.Name
            $button.Add_Click({ Show-AppPage ([string]$this.Tag) }.GetNewClosure())
            $script:Sidebar.Controls.Add($button)
            $script:NavButtons += $button
            $y += 42
        }
        $y += 12
    }
    $footer = New-UiLabel 'LOCAL TOOLS  |  WINDOWS' $script:Fonts.Small $script:Palette.Muted
    $footer.Location = New-Object Drawing.Point(7,($script:MainForm.ClientSize.Height - 42))
    $footer.Anchor = 'Left,Bottom'
    $script:Sidebar.Controls.Add($footer)
}
function Build-TopBar {
    $top = New-Object Windows.Forms.Panel
    $top.Dock = 'Top'
    $script:TopBar = $top
    $top.Height = 46
    $top.BackColor = $script:Palette.Window
    $pageName = New-UiLabel 'Dashboard' $script:Fonts.Section
    $pageName.Location = New-Object Drawing.Point(0,10)
    $script:TopPageLabel = $pageName
    $script:StatusLabel = New-UiLabel 'Ready' $script:Fonts.Small $script:Palette.Muted
    $script:StatusLabel.Anchor = 'Top,Right'
    $script:StatusLabel.AutoSize = $false
    $script:StatusLabel.TextAlign = 'MiddleRight'
    $script:StatusLabel.Size = New-Object Drawing.Size(320,28)
    $script:StatusLabel.Location = New-Object Drawing.Point(($script:ContentRoot.Width - 350),5)
    $top.Controls.AddRange(@($pageName,$script:StatusLabel))
    $script:ContentRoot.Controls.Add($top)
    $top.BringToFront()
    $script:ContentRoot.Add_Resize({
        if ($script:StatusLabel -and -not $script:StatusLabel.IsDisposed) {
            $script:StatusLabel.Left = [Math]::Max(0,$script:ContentRoot.ClientSize.Width - $script:StatusLabel.Width - 8)
        }
    })
}
function Show-AppPage {
    param([string]$Name)
    $map = @{
        'Dashboard'='Dashboard.ps1'
        'App Installer'='AppInstaller.ps1'
        'Updates'='Updates.ps1'
        'Uninstaller'='Uninstaller.ps1'
        'Startup Apps'='Startup.ps1'
        'Processes'='Processes.ps1'
        'Services'='Services.ps1'
        'Cleanup'='Cleanup.ps1'
        'Network'='Network.ps1'
        'Diagnostics'='Diagnostics.ps1'
        'Tweaks'='Tweaks.ps1'
        'Settings'='Settings.ps1'
        'Activity Log'='ActivityLog.ps1'
    }
    if (-not $map.ContainsKey($Name)) { $Name = 'Dashboard' }
    $script:CurrentPage = $Name
    $script:Settings.LastPage = $Name
    $script:TopPageLabel.Text = $Name
    $script:PageHost.Controls.Clear()
    foreach ($button in $script:NavButtons) {
        if ($button.Tag -eq $Name) {
            $button.BackColor = $script:Palette.Surface2
            $button.ForeColor = $script:Palette.Text
        } else {
            $button.BackColor = $script:Palette.Sidebar
            $button.ForeColor = $script:Palette.Muted
        }
    }
    $path = Join-Path $script:ScreenRoot $map[$Name]
    try {
        if (-not (Test-Path -LiteralPath $path)) { throw "Screen file not found: $path" }
        . $path
        Write-AppLog "Opened page: $Name"
    }
    catch {
        Write-AppLog "Could not load page ${Name}: $($_.Exception.ToString())" 'ERROR'
        $errorPanel = New-Object Windows.Forms.Panel
        $errorPanel.Dock = 'Fill'
        $errorLabel = New-UiLabel ("Could not load {0}.`r`n`r`n{1}`r`n`r`nCheck the Activity Log for details." -f $Name,$_.Exception.Message) $script:Fonts.Body $script:Palette.Bad
        $errorLabel.Location = New-Object Drawing.Point(20,20)
        $errorLabel.MaximumSize = New-Object Drawing.Size(850,0)
        $errorPanel.Controls.Add($errorLabel)
        $script:PageHost.Controls.Add($errorPanel)
    }
}
