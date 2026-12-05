# Monthly: turn reader stats (feedback.csv, filled by rick or from a Substack export) into lessons.md that steer the next drafts.
$base = 'D:\CoCivium\CoCivia'; $fb = Join-Path $base 'feedback.csv'
if (-not (Test-Path $fb)) { 'date,title,url,views,open_rate_pct,likes,comments,restacks,new_subs,rick_notes' | Set-Content $fb -Encoding utf8NoBOM; 'feedback.csv created; no stats yet'; exit 0 }
$rows = Import-Csv $fb; if (@($rows).Count -lt 2) { 'need at least 2 rows of stats to learn from'; exit 0 }
$table = ($rows | ConvertTo-Csv -NoTypeInformation) -join "`n"
$b = @{ model = 'qwen3:14b'; stream = $false; think = $false; options = @{ temperature = 0.3; num_predict = 700 }
  messages = @(@{ role = 'system'; content = 'You analyse newsletter performance. Be concrete and brief. No hype.' },
               @{ role = 'user'; content = "Stats for CoCivia dispatches (with rick's notes):`n$table`n`nWrite at most 5 short lessons about what readers respond to and what to stop doing. Rules: use only the numeric columns and the titles as evidence; rick_notes are context, never features of the post. Never claim anything about length, images or openings unless a column measures it. With fewer than 30 views per post, say the differences are small and may be noise, and phrase lessons as tentative. Plain lines, no bullet symbols." }) } | ConvertTo-Json -Depth 6
$l = ((Invoke-RestMethod http://127.0.0.1:11434/api/chat -Method Post -Body $b -ContentType 'application/json' -TimeoutSec 600).message.content -replace '(?s)<think>.*?</think>', '').Trim()
Set-Content (Join-Path $base 'lessons.md') ("lessons as of $(Get-Date -f 'yyyy-MM-dd') from $(@($rows).Count) posts:`n$l") -Encoding utf8NoBOM
'lessons.md updated'
