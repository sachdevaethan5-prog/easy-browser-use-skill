# Opens a tab for the agent in a named Edge profile, in a window of its own that the user does not see.
# It also starts a profile that has no window open. The window is fully transparent, lets clicks through,
# stays off the taskbar and does not keep the focus. It goes away when its last tab is closed.
# The idea of a separate, transparent window for agents is Leeor Nahum's, from Easy Browser Use 4.0.0.
#   open-agent-tab.ps1 -Folder "Profile 1"     (the folder that edge-profiles.ps1 prints)
param(
  [Parameter(Mandatory = $true)][string]$Folder,
  [string]$UserData = "$env:LOCALAPPDATA\Microsoft\Edge\User Data",
  [int]$Seconds = 10
)
if (-not (Test-Path -LiteralPath "$UserData\$Folder\Preferences")) { "no such profile folder: $Folder"; exit 2 }
Add-Type -AssemblyName UIAutomationClient,UIAutomationTypes
Add-Type @'
using System; using System.Collections.Generic; using System.Runtime.InteropServices; using System.Text;
public static class AgentWindow {
  delegate bool Each(IntPtr h, IntPtr p);
  [DllImport("user32.dll")] static extern bool EnumWindows(Each f, IntPtr p);
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetClassName(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll")] static extern IntPtr GetWindow(IntPtr h, uint c);
  [DllImport("user32.dll", EntryPoint = "GetWindowLongPtrW")] static extern IntPtr GetLong(IntPtr h, int i);
  [DllImport("user32.dll", EntryPoint = "SetWindowLongPtrW")] static extern IntPtr SetLong(IntPtr h, int i, IntPtr v);
  [DllImport("user32.dll")] static extern bool SetLayeredWindowAttributes(IntPtr h, uint k, byte a, uint f);
  [DllImport("user32.dll")] static extern bool SetWindowPos(IntPtr h, IntPtr a, int x, int y, int w, int t, uint f);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool IsWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
  const long Hidden = 0x80000 | 0x20 | 0x80 | 0x8000000; // layered, click-through, no taskbar button, not activated
  public static List<IntPtr> All(HashSet<uint> pids) {
    var found = new List<IntPtr>();
    EnumWindows((h, p) => {
      uint pid; GetWindowThreadProcessId(h, out pid);
      var c = new StringBuilder(64); GetClassName(h, c, 64);
      if (pids.Contains(pid) && c.ToString() == "Chrome_WidgetWin_1" && GetWindow(h, 4) == IntPtr.Zero) found.Add(h);
      return true;
    }, IntPtr.Zero);
    return found;
  }
  public static string Title(IntPtr h) { var s = new StringBuilder(512); GetWindowText(h, s, 512); return s.ToString(); }
  public static long Hide(IntPtr h) {
    long old = GetLong(h, -20).ToInt64();
    SetLong(h, -20, new IntPtr((old | Hidden) & ~0x40000L));
    SetLayeredWindowAttributes(h, 0, 0, 2);
    return old;
  }
  public static void Show(IntPtr h, long old) {
    SetLayeredWindowAttributes(h, 0, 255, 2);
    SetLong(h, -20, new IntPtr(old));
    SetWindowPos(h, IntPtr.Zero, 0, 0, 0, 0, 0x37);
  }
  public static void Lower(IntPtr h) { SetWindowPos(h, new IntPtr(1), 0, 0, 0, 0, 0x13); }
}
'@
$edge = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\msedge.exe' -ErrorAction SilentlyContinue).'(default)'
if (-not $edge) { $edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe" }
# Only the Edge the user is running. Hidden test copies of Edge have a --user-data-dir of their own.
$main = @(Get-CimInstance Win32_Process -Filter "name='msedge.exe'" | Where-Object { $_.CommandLine -notmatch '--type=|--headless|--user-data-dir' } | ForEach-Object { [uint32]$_.ProcessId })
if (-not $main) { 'Edge is not running. Open it first.'; exit 2 }
$pids = New-Object 'System.Collections.Generic.HashSet[uint32]'
$main | ForEach-Object { [void]$pids.Add($_) }
$before = [AgentWindow]::All($pids)
$front = [AgentWindow]::GetForegroundWindow()
$mark = 'agent-' + [Guid]::NewGuid().ToString('N').Substring(0, 8)
# Edge swaps about:blank for its New tab page, so the tab starts on a small page with a title of its own.
$page = Join-Path ([IO.Path]::GetTempPath()) "$mark.html"
[IO.File]::WriteAllText($page, "<!doctype html><title>$mark</title>")
Start-Process -FilePath $edge -ArgumentList "--profile-directory=`"$Folder`"", '--new-window', "`"$(([Uri]$page).AbsoluteUri)`""
$changed = @{}
$mine = [IntPtr]::Zero
$end = (Get-Date).AddSeconds($Seconds)
while ((Get-Date) -lt $end -and $mine -eq [IntPtr]::Zero) {
  foreach ($h in [AgentWindow]::All($pids)) {
    if ($before.Contains($h)) { continue }
    if (-not $changed.ContainsKey($h)) { $changed[$h] = [AgentWindow]::Hide($h) }
    if ([AgentWindow]::Title($h) -like "$mark*") { $mine = $h; break }
  }
  Start-Sleep -Milliseconds 5
}
# Anything else that opened in the same moment is the user's, so it is shown again.
foreach ($h in @($changed.Keys)) { if ($h -ne $mine -and [AgentWindow]::IsWindow($h)) { [AgentWindow]::Show($h, $changed[$h]) } }
if ($mine -eq [IntPtr]::Zero) { 'no new window appeared'; exit 1 }
Start-Sleep -Milliseconds 400
Remove-Item -LiteralPath $page -ErrorAction SilentlyContinue
# A profile that restores its last session can put the user's own tabs in this window. Then it stays visible.
$isTab = New-Object System.Windows.Automation.PropertyCondition([System.Windows.Automation.AutomationElement]::ClassNameProperty, 'EdgeTab')
$tabs = [System.Windows.Automation.AutomationElement]::FromHandle($mine).FindAll('Descendants', $isTab).Count
if ($tabs -gt 1) {
  [AgentWindow]::Show($mine, $changed[$mine])
  "opened $mark in `"$Folder`", in a VISIBLE window that also holds $($tabs - 1) of the user's tabs"
} else {
  [void][AgentWindow]::Hide($mine)
  [AgentWindow]::Lower($mine)
  "opened $mark in `"$Folder`", out of sight"
}
if ($front -ne [IntPtr]::Zero -and [AgentWindow]::GetForegroundWindow() -ne $front) { [void][AgentWindow]::SetForegroundWindow($front) }
