$w = 'D:\CoCivium\CoCivia\whisperer'
ollama create cocivia-whisperer:r0 -f "$w\Modelfile.cocivia-whisperer.r0" | Select-Object -Last 1
& "$w\New-Dispatch.ps1"
$pwsh = (Get-Command pwsh).Source
$act = New-ScheduledTaskAction -Execute 'conhost.exe' -Argument "--headless `"$pwsh`" -NoProfile -File `"$w\New-Dispatch.ps1`""
Register-ScheduledTask -TaskName 'CoCivia-WeeklyDispatchDraft' -Action $act -Trigger (New-ScheduledTaskTrigger -Weekly -DaysOfWeek Monday -At 8:43am) `
  -Settings (New-ScheduledTaskSettingsSet -StartWhenAvailable -ExecutionTimeLimit (New-TimeSpan -Minutes 30)) -Force | Out-Null
'task CoCivia-WeeklyDispatchDraft: Mondays 08:43, windowless, drafts only (remove: Unregister-ScheduledTask CoCivia-WeeklyDispatchDraft)'
