function Confirm-AppAction {
    param([string]$Title,[string]$Message)
    if (-not $script:Settings.ConfirmDestructiveActions) { return $true }
    $choice = [Windows.Forms.MessageBox]::Show($Message,$Title,[Windows.Forms.MessageBoxButtons]::YesNo,[Windows.Forms.MessageBoxIcon]::Warning)
    return ($choice -eq [Windows.Forms.DialogResult]::Yes)
}
