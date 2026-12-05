$pwsh = (Get-Command pwsh).Source; $s = 'D:\CoCivium\RickPublic\tools\Run-Sync.ps1'
$act = New-ScheduledTaskAction -Execute 'conhost.exe' -Argument "--headless `"$pwsh`" -NoProfile -File `"$s`""
$trg = New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes(30) -RepetitionInterval (New-TimeSpan -Hours 6)
Register-ScheduledTask -TaskName 'CoRickPublic-RSSSync' -Action $act -Trigger $trg -Settings (New-ScheduledTaskSettingsSet -StartWhenAvailable -ExecutionTimeLimit (New-TimeSpan -Minutes 15)) -Force | Out-Null
'task CoRickPublic-RSSSync: every 6 h, windowless (remove: Unregister-ScheduledTask CoRickPublic-RSSSync)'
'posts mirrored: ' + (Get-ChildItem 'D:\CoCivium\RickPublic\posts' -Filter *.md).Count
'oldest in feed: ' + ((Get-ChildItem 'D:\CoCivium\RickPublic\posts' -Filter *.md | Sort-Object Name | Select-Object -First 1).Name)
