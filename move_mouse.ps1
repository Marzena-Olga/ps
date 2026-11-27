# ===============================
# Uniwersalny skrypt utrzymujący status Teams
# ===============================

#.\ActivitySimulator.ps1 -StartHour 8 -StopHour 20 -IntervalSec 180 -Method mouse

param(
    [ValidateSet("mouse","key")]
    [string]$Method = "mouse",   # wybierz metodę: mouse / key
    [int]$StartHour = 8,
    [int]$StopHour = 22,
    [int]$IntervalSec = 300      # co ile sekund wykonywać akcję
)

# ---- Import funkcji Win32 dla myszy ----
$Signature = @"
[DllImport("user32.dll")]
public static extern void mouse_event(Int32 dwFlags, Int32 dx, Int32 dy, Int32 dwData, UIntPtr dwExtraInfo);
"@
Add-Type -MemberDefinition $Signature -Name "Win32Mouse" -Namespace Win32Functions
$MOUSEEVENTF_MOVE = 0x0001

# ---- Obiekt do wysyłania klawiszy ----
$wsh = New-Object -ComObject WScript.Shell

$x = $null

Write-Host "Starting activity simulator using method: $Method"

while ($true) {
    $s = Get-Date

    if (($s.Hour -ge $StartHour) -and ($s.Hour -lt $StopHour)) {
        # ===== Aktywna godzina pracy =====
        switch ($Method) {
            "mouse" {
                # delikatny ruch myszy w prawo i z powrotem
                [Win32Functions.Win32Mouse]::mouse_event($MOUSEEVENTF_MOVE, 1, 0, 0, [UIntPtr]::Zero)
                Start-Sleep -Milliseconds 200
                [Win32Functions.Win32Mouse]::mouse_event($MOUSEEVENTF_MOVE, -1, 0, 0, [UIntPtr]::Zero)
            }
            "key" {
                # naciśnij i zwolnij Scroll Lock dwukrotnie (stan wraca do pierwotnego)
                $wsh.SendKeys('{SCROLLLOCK}')
                Start-Sleep -Milliseconds 100
                $wsh.SendKeys('{SCROLLLOCK}')
            }
        }

        if ($x -ne $s.Hour) { Write-Host -NoNewline -ForegroundColor Red "`nWork time $($s.Hour) " }
        Write-Host -ForegroundColor Red -NoNewline ".$($s.Minute)"
    } else {
        # ===== Poza godzinami pracy =====
        if ($x -ne $s.Hour) { Write-Host -NoNewline -ForegroundColor Green "`nSleep time $($s.Hour) " }
        Write-Host -ForegroundColor Green -NoNewline ".$($s.Minute)"
    }

    $x = $s.Hour
    Start-Sleep -Seconds $IntervalSec
}
