#requires -Version 5.1
param(
    [switch]$Child,
    [int]$Count = 10,
    [switch]$Stubborn
)

Add-Type -AssemblyName System.Windows.Forms, System.Drawing

# ================= spawner =================
if (-not $Child) {
    for ($i = 0; $i -lt $Count; $i++) {
        $a = @(
            '-NoProfile','-ExecutionPolicy','Bypass','-WindowStyle','Hidden',
            '-File', "`"$PSCommandPath`"", '-Child'
        )
        if ($Stubborn) { $a += '-Stubborn' }
        Start-Process powershell -ArgumentList $a -WindowStyle Hidden
        Start-Sleep -Milliseconds (Get-Random -Minimum 200 -Maximum 800)
    }
    exit
}

# ================= child =================
$msgs = @(
    @{ T = 'System Warning';      I = 'Warning';     M = "Your computer is running low on virtual memory.`nWindows will now allocate additional paging file space." }
    @{ T = 'Windows Security';    I = 'Error';       M = "Threat detected: Trojan:Win32/Prank.Gen`nLocation: C:\Windows\Temp\payload.dll`nAction required: Quarantine now." }
    @{ T = 'Critical Error';      I = 'Error';       M = "A fatal exception 0E has occurred at 0028:C0011E36 in VXD VMM(01) + 00010E36.`nThe current application will be terminated." }
    @{ T = 'Windows Defender';    I = 'Warning';     M = "Real-time protection has been turned off.`nYour device may be vulnerable." }
    @{ T = 'Disk Check';          I = 'Warning';     M = "Windows detected a hard disk problem.`nBack up your files immediately to prevent information loss." }
    @{ T = 'Update Service';      I = 'Information'; M = "A required component is missing: wuaueng.dll`nSetup will continue with reduced functionality." }
    @{ T = 'Explorer';            I = 'Error';       M = "The instruction at 0x77f5a12c referenced memory at 0x00000000.`nThe memory could not be read." }
    @{ T = 'Windows Activation';  I = 'Warning';     M = "Your Windows license will expire soon.`nActivate Windows in Settings to avoid interruption." }
    @{ T = 'Network';             I = 'Error';       M = "Limited connectivity. No internet access detected.`nTroubleshooting has found 3 unresolved issues." }
    @{ T = 'System';              I = 'Warning';     M = "Low disk space.`nYou are running out of disk space on Local Disk (C:)." }
    @{ T = 'Windows Security';    I = 'Error';       M = "PUA:Win32/Prankware detected.`nSeverity: Severe. Recommended action: Remove." }
    @{ T = 'Hardware';            I = 'Warning';     M = "SMART predicts a failure on disk 0.`nBack up and replace the disk." }
)

$m = $msgs | Get-Random

$f = New-Object Windows.Forms.Form
$f.Text            = $m.T
$f.FormBorderStyle = 'FixedDialog'
$f.MaximizeBox     = $false
$f.MinimizeBox     = $false
$f.ShowInTaskbar   = $true
$f.StartPosition   = 'Manual'
$f.ClientSize      = New-Object Drawing.Size(430, 185)
$f.BackColor       = [Drawing.Color]::FromArgb(240, 240, 240)
$f.Font            = New-Object Drawing.Font('Segoe UI', 9)

$pic = New-Object Windows.Forms.PictureBox
$pic.Location = New-Object Drawing.Point(16, 20)
$pic.Size     = New-Object Drawing.Size(32, 32)
$pic.SizeMode = 'CenterImage'
$pic.Image    = [Drawing.SystemIcons].GetProperty($m.I).GetValue($null).ToBitmap()
$f.Controls.Add($pic)

$lbl = New-Object Windows.Forms.Label
$lbl.Location  = New-Object Drawing.Point(60, 18)
$lbl.Size      = New-Object Drawing.Size(350, 100)
$lbl.Text      = $m.M
$lbl.AutoSize  = $false
$f.Controls.Add($lbl)

$ok = New-Object Windows.Forms.Button
$ok.Text         = 'OK'
$ok.Size         = New-Object Drawing.Size(80, 26)
$ok.Location     = New-Object Drawing.Point(334, 145)
$ok.DialogResult = 'OK'
$f.Controls.Add($ok)
$f.AcceptButton  = $ok

function Set-RandomSpot {
    $wa = [Windows.Forms.Screen]::PrimaryScreen.WorkingArea
    $x = Get-Random -Minimum $wa.Left -Maximum ([Math]::Max($wa.Left + 1, $wa.Right  - $f.Width  - 10))
    $y = Get-Random -Minimum $wa.Top  -Maximum ([Math]::Max($wa.Top  + 1, $wa.Bottom - $f.Height - 10))
    $f.Location = New-Object Drawing.Point($x, $y)
}
Set-RandomSpot

if ($Stubborn) {
    # OK never closes it — it just jumps somewhere else
    $ok.Add_Click({ Set-RandomSpot; [System.Media.SystemSounds]::Exclamation.Play() })
}

[System.Media.SystemSounds]::Exclamation.Play()
[void]$f.ShowDialog()
