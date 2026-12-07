$page = New-Object Windows.Forms.Panel
$page.Dock = 'Fill'
$page.BackColor = $script:Palette.Window

Add-PageHeader $page 'Good day.' 'A clear view of your PC, with the tools to keep it running smoothly.'

$snapshot = Get-SystemSnapshot
if ($null -eq $snapshot) { throw 'System information could not be loaded.' }
$uptimeValue = [TimeSpan]::Zero
if ($null -ne $snapshot.Uptime) { $uptimeValue = [TimeSpan]$snapshot.Uptime }

$metrics = New-Object Windows.Forms.FlowLayoutPanel
$metrics.Location = New-Object Drawing.Point(0,112)
$metrics.Size = New-Object Drawing.Size(980,132)
$metrics.WrapContents = $false
$metrics.FlowDirection = 'LeftToRight'
$metrics.AutoScroll = $true
$metrics.HorizontalScroll.Enabled = $true
$metrics.HorizontalScroll.Visible = $true
$metrics.Anchor = 'Top,Left,Right'

$null = Add-MetricCard $metrics 'MEMORY IN USE' "$($snapshot.RamUsed) GB" "of $($snapshot.RamTotal) GB installed" 0 0 185
$null = Add-MetricCard $metrics 'SYSTEM DRIVE FREE' "$($snapshot.DiskFree) GB" "of $($snapshot.DiskTotal) GB total" 0 0 185
$null = Add-MetricCard $metrics 'WINDOWS BUILD' "$($snapshot.Build)" ([string]$snapshot.Version) 0 0 185
$null = Add-MetricCard $metrics 'PRIVILEGE' $(if ($snapshot.IsAdmin) { 'Admin' } else { 'Standard' }) 'Current session' 0 0 185
$page.Controls.Add($metrics)

$body = New-Object Windows.Forms.Panel
$body.Location = New-Object Drawing.Point(0,264)
$body.Size = New-Object Drawing.Size(980,300)
$body.Anchor = 'Top,Bottom,Left,Right'
$body.BackColor = $script:Palette.Window
$page.Controls.Add($body)

$systemCard = New-UiPanel 18
$systemCard.Location = New-Object Drawing.Point(0,0)
$systemCard.Size = New-Object Drawing.Size(570,280)
$systemCard.Anchor = 'Top,Bottom,Left,Right'

$systemTitle = New-UiLabel 'System overview' $script:Fonts.Section
$systemTitle.Location = New-Object Drawing.Point(18,16)

$systemDetails = @(
    [string]$snapshot.ComputerName
    [string]$snapshot.Windows
    [string]$snapshot.Cpu
    ("Uptime: {0} days, {1} hours" -f [int]$uptimeValue.TotalDays,$uptimeValue.Hours)
) -join "`r`n"

$systemText = New-UiLabel $systemDetails $script:Fonts.Body $script:Palette.Muted
$systemText.Location = New-Object Drawing.Point(20,55)
$systemText.MaximumSize = New-Object Drawing.Size(520,0)

$systemCard.Controls.AddRange(@($systemTitle,$systemText))
$body.Controls.Add($systemCard)

$quickCard = New-UiPanel 18
$quickCard.Location = New-Object Drawing.Point(590,0)
$quickCard.Size = New-Object Drawing.Size(350,280)
$quickCard.Anchor = 'Top,Bottom,Right'

$quickTitle = New-UiLabel 'Quick actions' $script:Fonts.Section
$quickTitle.Location = New-Object Drawing.Point(18,16)
$quickCard.Controls.Add($quickTitle)

$actions = @(
    @{Text='Check for updates';Page='Updates'},
    @{Text='Install an application';Page='App Installer'},
    @{Text='Clean temporary files';Page='Cleanup'},
    @{Text='Run diagnostics';Page='Diagnostics'}
)

$ay = 55
foreach ($action in $actions) {
    $targetPage = [string]$action.Page
    $button = New-UiButton $action.Text 'Secondary' 275
    $button.Location = New-Object Drawing.Point(18,$ay)
    $button.Anchor = 'Top,Left,Right'
    $button.Add_Click({
        Show-AppPage $targetPage
    }.GetNewClosure())
    $quickCard.Controls.Add($button)
    $ay += 43
}

$body.Add_Resize(({
    $gap = 16
    $available = $body.ClientSize.Width
    $quickWidth = [Math]::Max(260,[int]($available * 0.36))
    $systemWidth = [Math]::Max(240,$available - $quickWidth - $gap)

    $systemCard.Location = New-Object Drawing.Point(0,0)
    $systemCard.Size = New-Object Drawing.Size($systemWidth,$body.ClientSize.Height)

    $quickCard.Location = New-Object Drawing.Point(($systemWidth + $gap),0)
    $quickCard.Size = New-Object Drawing.Size($quickWidth,$body.ClientSize.Height)
}).GetNewClosure())

$page.Add_Resize({
    $metrics.Width = $page.ClientSize.Width
    $body.Width = $page.ClientSize.Width
    $body.Height = [Math]::Max(220,$page.ClientSize.Height - 280)
})

$script:PageHost.Controls.Add($page)
