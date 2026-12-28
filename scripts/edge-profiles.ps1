# Lists every Edge profile, and the tabs open in each one, read from Edge's own windows.
# The browser server lists the tabs of all profiles together without saying which is which.
# Read only: it clicks nothing and brings nothing forward.
param([string]$UserData = "$env:LOCALAPPDATA\Microsoft\Edge\User Data")
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
Add-Type -AssemblyName UIAutomationClient,UIAutomationTypes
$UIA = [System.Windows.Automation.AutomationElement]
$state = Get-Content -LiteralPath "$UserData\Local State" -Raw -Encoding UTF8 | ConvertFrom-Json
$profiles = @($state.profile.info_cache.PSObject.Properties | ForEach-Object {
  $label = if ($_.Value.shortcut_name) { $_.Value.shortcut_name } else { $_.Value.name }
  [pscustomobject]@{ Folder = $_.Name; Name = $_.Value.name; Label = $label; Account = $_.Value.user_name; Windows = @() }
})
$unknown = @()
$edge = @(Get-Process msedge -ErrorAction SilentlyContinue | ForEach-Object { $_.Id })
$isWindow = New-Object System.Windows.Automation.PropertyCondition($UIA::ClassNameProperty, 'Chrome_WidgetWin_1')
$isTab = New-Object System.Windows.Automation.PropertyCondition($UIA::ClassNameProperty, 'EdgeTab')
foreach ($w in $UIA::RootElement.FindAll('Children', $isWindow)) {
  try {
    if ($edge -notcontains $w.Current.ProcessId) { continue }
    # A window is named "<tab title> - <profile label> - Microsoft Edge", with an invisible U+200B before "Edge"
    $title = $w.Current.Name -replace [string][char]0x200B, ''
    if ($title -notmatch ' - Microsoft Edge$') { continue }
    $title = $title -replace ' - Microsoft Edge$', ''
    $tabs = @($w.FindAll('Descendants', $isTab) | ForEach-Object { $_.Current.Name -replace ' - Memory usage - .*$', '' })
    $window = [pscustomobject]@{ Title = $title; Tabs = $tabs }
    $owner = @($profiles | Where-Object { $title.EndsWith(" - $($_.Label)") })
    if ($owner.Count -eq 1) { $owner[0].Windows += $window } else { $unknown += $window }
  } catch [System.Windows.Automation.ElementNotAvailableException] { }
}
function Show-Windows($windows) {
  foreach ($w in $windows) {
    "  window: $($w.Title)"
    foreach ($t in $w.Tabs) { "    tab: $t" }
    if (-not $w.Tabs) { '    (tabs not readable)' }
  }
}
foreach ($p in $profiles) {
  $account = if ($p.Account) { $p.Account } else { 'not signed in to Edge' }
  "$($p.Label) | named `"$($p.Name)`" in Edge | folder `"$($p.Folder)`" | $account"
  if ($p.Windows) { Show-Windows $p.Windows } else { '  no open window' }
}
if ($unknown) { 'PROFILE UNKNOWN (InPrivate, guest, or two profiles with one label)'; Show-Windows $unknown }
