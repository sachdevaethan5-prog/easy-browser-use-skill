# Clicks Allow on one new "Allow remote debugging?" prompt in Edge, then exits.
# A timed out connection leaves its prompt on screen, and allowing that one opens nothing.
# So prompts already there are ignored. Make the connection only after this prints "ready".
param([int]$Seconds = 90)
Add-Type -AssemblyName UIAutomationClient,UIAutomationTypes
$UIA = [System.Windows.Automation.AutomationElement]
$walker = [System.Windows.Automation.TreeWalker]::ControlViewWalker
$isBtn = New-Object System.Windows.Automation.PropertyCondition($UIA::NameProperty, 'Allow')
$isTitle = New-Object System.Windows.Automation.PropertyCondition($UIA::NameProperty, 'Allow remote debugging?')
function Find-AllowButton {
  $edge = @(Get-Process msedge -ErrorAction SilentlyContinue | ForEach-Object { $_.Id })
  foreach ($b in $UIA::RootElement.FindAll('Descendants', $isBtn)) {
    try {
      if ($edge -notcontains $b.Current.ProcessId -or $b.Current.ClassName -ne 'MdTextButton') { continue }
      $p = $walker.GetParent($b)
      for ($i = 0; $i -lt 4 -and $p; $i++) {
        if ($p.FindFirst('Descendants', $isTitle)) { [pscustomobject]@{ Id = $b.GetRuntimeId() -join '.'; Button = $b }; break }
        $p = $walker.GetParent($p)
      }
    } catch [System.Windows.Automation.ElementNotAvailableException] { }
  }
}
$old = @(Find-AllowButton | ForEach-Object { $_.Id })
"ready, ignoring $($old.Count) older prompt(s)"
$end = (Get-Date).AddSeconds($Seconds)
while ((Get-Date) -lt $end) {
  $new = Find-AllowButton | Where-Object { $old -notcontains $_.Id } | Select-Object -First 1
  if ($new) { $new.Button.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke(); 'allowed'; exit 0 }
  Start-Sleep -Milliseconds 300
}
'no prompt'; exit 1
