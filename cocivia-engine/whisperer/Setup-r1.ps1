$w = 'D:\CoCivium\CoCivia\whisperer'; $pwsh = (Get-Command pwsh).Source
& "$w\Evolve.ps1"
$ws = New-ScheduledTaskSettingsSet -StartWhenAvailable -ExecutionTimeLimit (New-TimeSpan -Minutes 45)
$a2 = New-ScheduledTaskAction -Execute 'conhost.exe' -Argument "--headless `"$pwsh`" -NoProfile -File `"$w\Evolve.ps1`""
Register-ScheduledTask -TaskName 'CoCivia-MonthlyEvolve' -Action $a2 -Trigger (New-ScheduledTaskTrigger -Weekly -WeeksInterval 4 -DaysOfWeek Sunday -At 7:47pm) -Settings $ws -Force | Out-Null
'task CoCivia-MonthlyEvolve: every 4 weeks Sun 19:47 (remove: Unregister-ScheduledTask CoCivia-MonthlyEvolve)'
& "$w\New-Dispatch.ps1"
