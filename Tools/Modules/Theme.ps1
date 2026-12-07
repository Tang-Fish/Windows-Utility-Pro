function Initialize-Theme {
    $script:Palettes = @{
        Dark = @{
            Window = [Drawing.Color]::FromArgb(15,18,26)
            Sidebar = [Drawing.Color]::FromArgb(19,24,35)
            Surface = [Drawing.Color]::FromArgb(25,31,44)
            Surface2 = [Drawing.Color]::FromArgb(31,39,54)
            Input = [Drawing.Color]::FromArgb(17,22,32)
            Border = [Drawing.Color]::FromArgb(47,57,76)
            Text = [Drawing.Color]::FromArgb(235,240,248)
            Muted = [Drawing.Color]::FromArgb(151,164,185)
            Accent = [Drawing.Color]::FromArgb(65,130,245)
            Good = [Drawing.Color]::FromArgb(73,190,132)
            Warn = [Drawing.Color]::FromArgb(235,180,75)
            Bad = [Drawing.Color]::FromArgb(231,91,103)
        }
        Light = @{
            Window = [Drawing.Color]::FromArgb(241,244,249)
            Sidebar = [Drawing.Color]::FromArgb(232,237,245)
            Surface = [Drawing.Color]::White
            Surface2 = [Drawing.Color]::FromArgb(245,247,251)
            Input = [Drawing.Color]::FromArgb(248,249,252)
            Border = [Drawing.Color]::FromArgb(211,219,231)
            Text = [Drawing.Color]::FromArgb(31,40,56)
            Muted = [Drawing.Color]::FromArgb(99,112,132)
            Accent = [Drawing.Color]::FromArgb(38,104,220)
            Good = [Drawing.Color]::FromArgb(28,145,88)
            Warn = [Drawing.Color]::FromArgb(180,117,24)
            Bad = [Drawing.Color]::FromArgb(194,56,68)
        }
    }
    $script:Palette = $script:Palettes[[string]$script:Settings.Theme]
    $script:Fonts = @{
        Brand = New-Object Drawing.Font('Segoe UI Semibold', 14)
        Page = New-Object Drawing.Font('Segoe UI Semibold', 23)
        Section = New-Object Drawing.Font('Segoe UI Semibold', 12)
        Body = New-Object Drawing.Font('Segoe UI', 9.5)
        BodyBold = New-Object Drawing.Font('Segoe UI Semibold', 9.5)
        Small = New-Object Drawing.Font('Segoe UI', 8.5)
        Metric = New-Object Drawing.Font('Segoe UI Semibold', 25)
        Mono = New-Object Drawing.Font('Consolas', 9)
    }
}
function Set-ApplicationTheme {
    param([ValidateSet('Dark','Light')][string]$Theme)
    $script:Settings.Theme = $Theme
    Initialize-Theme
    if ($script:MainForm) {
        foreach ($control in $script:MainForm.Controls) {
            Set-ControlTheme -Control $control
        }
        if ($script:PageHost) {
            $page = $script:CurrentPage
            Show-AppPage $page
        }
    }
    Save-Settings
}
function Set-ControlTheme {
    param([Windows.Forms.Control]$Control)
    if (-not $Control) { return }
    if ($Control.Tag -is [string] -and $Control.Tag -eq 'surface') {
        $Control.BackColor = $script:Palette.Surface
        $Control.ForeColor = $script:Palette.Text
    } elseif ($Control.Tag -is [string] -and $Control.Tag -eq 'canvas') {
        $Control.BackColor = $script:Palette.Window
        $Control.ForeColor = $script:Palette.Text
    } elseif ($Control.Tag -is [string] -and $Control.Tag -eq 'sidebar') {
        $Control.BackColor = $script:Palette.Sidebar
        $Control.ForeColor = $script:Palette.Text
    }
    foreach ($child in $Control.Controls) {
        Set-ControlTheme -Control $child
    }
}
