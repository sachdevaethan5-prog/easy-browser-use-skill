param([int]$Seconds = 90)
Add-Type -AssemblyName UIAutomationClient,UIAutomationTypes
$UIA = [System.Windows.Automation.AutomationElement]
$root = $UIA::RootElement
$edge = @(Get-Process msedge -ErrorAction SilentlyContinue | ForEach-Object { $_.Id })
$isBtn = New-Object System.Windows.Automation.PropertyCondition($UIA::NameProperty, 'Allow')
$end = (Get-Date).AddSeconds($Seconds)
while ((Get-Date) -lt $end) {
  foreach ($b in $root.FindAll('Descendants', $isBtn)) {
    if ($edge -notcontains $b.Current.ProcessId) { continue }
    if ($b.Current.ClassName -ne 'MdTextButton') { continue }
    $p = [System.Windows.Automation.TreeWalker]::ControlViewWalker.GetParent($b)
    $hasTitle = $false
    for ($i = 0; $i -lt 4 -and $p; $i++) {
      $t = $p.FindFirst('Descendants', (New-Object System.Windows.Automation.PropertyCondition($UIA::NameProperty, 'Allow remote debugging?')))
      if ($t) { $hasTitle = $true; break }
      $p = [System.Windows.Automation.TreeWalker]::ControlViewWalker.GetParent($p)
    }
    if ($hasTitle) { $b.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke(); 'allowed'; exit 0 }
  }
  Start-Sleep -Milliseconds 300
}
'no prompt'; exit 1
