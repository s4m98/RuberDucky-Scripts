#requires -Version 5.1
<#
    Fake BSOD fullscreen lock.
    Exit with: Ctrl + Alt + Shift + Q
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$msg  = ":("
$body = "Your PC ran into a problem and needs to restart.`nWe're just collecting some error info, and then we'll restart for you."
$code = "Stop code: CRITICAL_PROCESS_DIED`n`nWhat failed: prank.sys"

$f = New-Object System.Windows.Forms.Form
$f.FormBorderStyle   = 'None'
$f.WindowState       = 'Maximized'
$f.TopMost           = $true
$f.ShowInTaskbar     = $true
$f.BackColor         = [Drawing.Color]::FromArgb(0, 120, 215)
$f.KeyPreview        = $true
$f.Text              = 'Windows'

$lbl = New-Object System.Windows.Forms.Label
$lbl.Dock      = 'Fill'
$lbl.ForeColor = 'White'
$lbl.Font      = New-Object Drawing.Font('Segoe UI', 30)
$lbl.TextAlign = 'MiddleLeft'
$lbl.Padding   = New-Object Drawing.Padding(80, 0, 80, 0)
$lbl.Text      = "$msg`n`n$body`n`n$code"
$f.Controls.Add($lbl)

$pct = New-Object System.Windows.Forms.Label
$pct.Dock      = 'Bottom'
$pct.Height    = 120
$pct.ForeColor = 'White'
$pct.Font      = New-Object Drawing.Font('Segoe UI', 20)
$pct.TextAlign = 'MiddleLeft'
$pct.Padding   = New-Object Drawing.Padding(80, 0, 0, 0)
$pct.Text      = '0% complete'
$f.Controls.Add($pct)

# block Alt+F4
$f.Add_KeyDown({
    param($s, $e)
    if ($e.Alt -and $e.KeyCode -eq 'F4') { $e.Handled = $true; $e.SuppressKeyPress = $true }
    if ($e.Control -and $e.Alt -and $e.Shift -and $e.KeyCode -eq 'Q') { $s.Close() }
})

# fake progress
$n = 0
$t = New-Object System.Windows.Forms.Timer
$t.Interval = 1200
$t.Add_Tick({
    if ($script:n -lt 100) {
        $script:n += (Get-Random -Minimum 1 -Maximum 4)
        if ($script:n -gt 100) { $script:n = 100 }
        $pct.Text = "$script:n% complete"
        if ($script:n -ge 100) { $pct.Text = "100% complete - Gathering information..." }
    }
})
$t.Start()

[Console]::Beep(380, 250) | Out-Null
[void]$f.ShowDialog()
$t.Stop()
