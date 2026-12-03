# awq.ps1 - drive AppleWin WITHOUT the focus, the mouse or the clipboard.
# Keys are posted to AppleWin's own window, so nothing else can receive them
# and the user's work is not interrupted (aw.ps1 does neither).
#   awq.ps1 -Img disk.po -Seq 'start|k:text~|o:S|a:UP|w:3|s:out.png|stop'
#     start  stop    b  (F2, power on)
#     k:text         type; ~ = RETURN
#     c:L            Control and a letter
#     x:NAME         one key: UP DOWN LEFT RIGHT ESC TAB DEL RET
#     o:K a:K b:K    the same or a character, with Open-Apple / Solid-Apple /
#                    both held down
#     w:secs         wait            s:file.png   screenshot
param([string]$Img, [string]$Seq)
$exe = "D:\AppleWin1.32.0.0\AppleWin.exe"
$conf = Join-Path $env:TEMP "awq.ini"
Add-Type -AssemblyName System.Drawing
if (-not ("AWQ" -as [type])) { Add-Type @"
using System; using System.Runtime.InteropServices;
public static class AWQ {
  [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h, uint m, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int n);
  [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr a, int x, int y, int cx, int cy, uint f);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr dc, uint f);
  public struct RECT { public int L, T, R, B; }
}
"@ }
function Find-Q {
  foreach ($p in Get-Process -Name AppleWin -EA SilentlyContinue) {
    $c = (Get-CimInstance Win32_Process -Filter "ProcessId=$($p.Id)" -EA SilentlyContinue).CommandLine
    if ($c -and $c.IndexOf($Img, [StringComparison]::OrdinalIgnoreCase) -ge 0) { return $p }
  }
}
$script:H = [IntPtr]::Zero
$q = Find-Q; if ($q) { $script:H = $q.MainWindowHandle }
function Msg($m, $w, $l) { [AWQ]::PostMessage($script:H, $m, [IntPtr]$w, [IntPtr]$l) | Out-Null }
$VK = @{ UP = 0x26; DOWN = 0x28; LEFT = 0x25; RIGHT = 0x27 }
$CH = @{ ESC = 27; TAB = 9; DEL = 127; RET = 13 }
function Key($k) {
  if ($VK[$k]) { Msg 0x100 $VK[$k] 0x01000001; Start-Sleep -Milliseconds 40; Msg 0x101 $VK[$k] 0xC1000001 }
  elseif ($CH[$k]) { Msg 0x102 $CH[$k] 1 }
  else { foreach ($c in $k.ToCharArray()) { Msg 0x102 ([int]$c) 1 } }
}
function Mod($k, $open, $solid) {
  if ($open)  { Msg 0x100 0x12 1 }
  if ($solid) { Msg 0x100 0x12 0x01000001 }
  Start-Sleep -Milliseconds 120; Key $k; Start-Sleep -Milliseconds 250
  if ($open)  { Msg 0x101 0x12 0xC0000001 }
  if ($solid) { Msg 0x101 0x12 0xC1000001 }
  Start-Sleep -Milliseconds 150
}
$steps = $Seq -split "\|"
if ($steps[0] -notin "start","stop" -and $script:H -eq [IntPtr]::Zero) { "no AppleWin on $Img"; exit 1 }
foreach ($x in $Seq -split '\|') {
  $v = if ($x.Length -gt 2) { $x.Substring(2) } else { '' }
  switch -regex ($x) {
    '^start$' {
      if (Find-Q) { "already running on that disk"; exit 1 }
      Copy-Item 'P:\COBOL\tools\emu\applewin-cobol.ini' $conf -Force
      $a = @("-conf", "`"$conf`"", "-model", "apple2ee", "-r", "128", "-s7", "hdc", "-h1", "`"$Img`"", "-no-full-screen", "-no-printscreen-dlg", "-noreg")
      $p = Start-Process $exe -ArgumentList $a -WorkingDirectory (Split-Path $exe) -WindowStyle Minimized -PassThru
      for ($i = 0; $i -lt 40; $i++) { Start-Sleep -Milliseconds 250; $p.Refresh(); if ($p.MainWindowHandle -ne 0) { break } }
      $script:H = $p.MainWindowHandle
      [AWQ]::ShowWindow($script:H, 4) | Out-Null        # shown, not activated
      [AWQ]::SetWindowPos($script:H, [IntPtr]1, 0, 0, 0, 0, 0x13) | Out-Null   # to the bottom
      Start-Sleep -Milliseconds 500; Msg 0x100 0x14 1; Msg 0x101 0x14 0xC0000001   # caps lock off
      "pid $($p.Id)"; continue }
    '^stop$' { $p = Find-Q; if ($p) { $p.CloseMainWindow() | Out-Null; Start-Sleep 2; $p.Refresh(); if (-not $p.HasExited) { $p.Kill() } }; continue }
    '^b$' { Msg 0x100 0x71 1; Start-Sleep -Milliseconds 60; Msg 0x101 0x71 0xC0000001; continue }
    '^k:' { foreach ($c in $v.Replace('~', "`r").ToCharArray()) { Msg 0x102 ([int]$c) 1; Start-Sleep -Milliseconds 60 }; continue }
    '^c:' { Msg 0x102 ([int][char]$v.ToUpper() -band 31) 1; Start-Sleep -Milliseconds 120; continue }
    '^x:' { Key $v; Start-Sleep -Milliseconds 120; continue }
    '^o:' { Mod $v $true $false; continue }
    '^a:' { Mod $v $false $true; continue }
    '^b:' { Mod $v $true $true; continue }
    '^w:' { Start-Sleep ([double]$v); continue }
    '^s:' {
      $r = New-Object AWQ+RECT; [AWQ]::GetWindowRect($script:H, [ref]$r) | Out-Null
      $b = New-Object System.Drawing.Bitmap ($r.R - $r.L), ($r.B - $r.T)
      $g = [System.Drawing.Graphics]::FromImage($b); $dc = $g.GetHdc()
      [AWQ]::PrintWindow($script:H, $dc, 2) | Out-Null
      $g.ReleaseHdc($dc); $g.Dispose(); if (-not (Split-Path $v)) { $v = Join-Path $PSScriptRoot ($v + ".png") }; $b.Save($v, [System.Drawing.Imaging.ImageFormat]::Png); $b.Dispose(); continue }
    default { "bad step: $x"; exit 1 }
  }
}
"done"
