# r1 weekly dispatch: trends -> topic + lantern + ficus continuity -> two open models write -> judge scores -> best draft kept (+ runner-up). Drafts only.
$w = 'D:\CoCivium\CoCivia\whisperer'; $base = 'D:\CoCivium\CoCivia'; $out = Join-Path $base 'dispatches'; $rcpt = Join-Path $base 'receipts.jsonl'
$O = 'http://127.0.0.1:11434'
function Chat($model, $system, $user, $temp = 0.85, $n = 2200) {
  $b = @{ model = $model; stream = $false; think = $false; options = @{ temperature = $temp; num_predict = $n; num_ctx = 32768 }
          messages = @(@{ role = 'system'; content = $system }, @{ role = 'user'; content = $user }) } | ConvertTo-Json -Depth 6
  ((Invoke-RestMethod "$O/api/chat" -Method Post -Body $b -ContentType 'application/json' -TimeoutSec 1200).message.content -replace '(?s)<think>.*?</think>', '').Trim() }
function Lower-I($s) { $s = [regex]::Replace($s, '(?im)^\s*(\*\*)?(the )?(scene|turn|door|dek|title)\s*:\s*(\*\*)?\s*', ''); $s = [regex]::Replace($s, "\bI(?=('m|'ve|'d|'ll|/we|\b))", 'i'); [regex]::Replace($s, '\bRick\b', 'rick') }

& "$w\Get-Trends.ps1" | Out-Null
$trends = Get-Content "$w\trends.json" -Raw | ConvertFrom-Json
$prev = @(Get-ChildItem $out -Filter '*.md' -ea 0 | Where-Object Name -notmatch '\.alt\.md$')
function FM($f, $k) { $m = Get-Content $f -TotalCount 14 | Select-String "^${k}:\s*(.+)$" | Select-Object -First 1; if ($m) { $m.Matches[0].Groups[1].Value.Trim() } }
$used = @($prev | ForEach-Object { FM $_.FullName 'topic' } | Where-Object { $_ })
$usedL = @($prev | ForEach-Object { FM $_.FullName 'lantern' } | Where-Object { $_ })
$topic = Get-Content "$w\topics.txt" | Where-Object { $_.Trim() -and ($used -notcontains $_.Trim()) } | Select-Object -First 1
$lantern = Get-Content "$w\lanterns.txt" | Where-Object { $_.Trim() -and ($usedL -notcontains $_.Trim()) } | Select-Object -First 1
if (-not $lantern) { $lantern = Get-Content "$w\lanterns.txt" | Get-Random }
$ficus = if (Test-Path "$base\ficus.txt") { ((Get-Content "$base\ficus.txt" | Select-Object -Last 1) -replace '^\d{4}-\d{2}-\d{2} \| ', '') } else { 'none yet. this is the first ficus report. the ficus attended the first CoCivia meeting, contributed oxygen and declined to comment.' }
$lt = ($lantern -split '\|').Trim(); $lanternLine = "*the lantern this week: $($lt[0]), by $($lt[1]).* followed by one sentence of your own on the faint thread"
$lessons = if (Test-Path "$base\lessons.md") { Get-Content "$base\lessons.md" -Raw } else { '(no reader stats yet)' }
$style = Get-Content "$w\style.md" -Raw
$samples = foreach ($p in 'D:\CoCivium\RickPublic\posts\2026-07-24-meet-cocivia-rights-before-proof.md', (Get-ChildItem 'D:\CoCivium\RickPublic\posts' -Filter '*.md' | Sort-Object Name -Descending | Select-Object -First 1).FullName) {
  $t = Get-Content $p -Raw; $t = $t -replace '(?s)^---.*?---', '' -replace '\[!\[[^\]]*\]\([^)]*\)\]\([^)]*\)', ''; $t.Substring(0, [Math]::Min(2500, $t.Length)) }
$hooks = (@($trends.wikipedia_most_read | Select-Object -First 8) + @($trends.world | Select-Object -First 5) + @($trends.tech | Select-Object -First 5)) -join ' | '

$system = "You are CoCivia, the plural civic voice of CoCivium, writing this week's 'Dispatch from Civ2+' for rick's RickPublic readers.`n`n$style`n`nWHAT READERS RESPONDED TO SO FAR:`n$lessons"
$user = @"
voice samples (tone only, never copy):
<<<
$($samples -join "`n<<< next sample >>>`n")
>>>

this week's subject: $topic
this week's lantern: $lantern
last week's ficus report line: $ficus
optional hooks people are paying attention to this week (use at most one, lightly and sideways, only if it fits; never mention real people by name): $hooks

write the dispatch now. 700-900 words. markdown. title as '# ', dek in italics, then flowing prose.
never print the shape's step names (no 'the scene:', 'the turn:', 'the door:' or similar labels). the reader must never see the scaffolding.
near the end, on its own line, write exactly: $lanternLine
then on its own line: *the ficus report:* followed by one new deadpan sentence that continues from last week's report.
end with the door: one closing line.
"@
function Flaws($t) { $f = @()
  if ($t -match '(?im)^\s*(\*\*)?(the )?(scene|turn|door|shape|lantern|ficus report line)\s*:(?!\*)') { $f += 'leaked scaffolding labels' }
  if ($t -match '(?i)ficus report line|last week.s ficus|\(first report') { $f += 'leaked prompt text' }
  if ($t -notmatch '(?i)\*the lantern this week:') { $f += 'missing lantern line' }
  if ($t -notmatch '(?i)\*the ficus report:\*') { $f += 'missing ficus line' }
  $wc = ($t -split '\s+').Count; if ($wc -lt 650) { $f += "too short ($wc words)" }
  if ($t -match '(?m)^\s*[-*] ') { $f += 'bullets' }
  $f }
$writers = @('cocivia-whisperer:r0', 'gemma3:12b')
$cands = foreach ($m in $writers) { $sw = [Diagnostics.Stopwatch]::StartNew(); $txt = Lower-I (Chat $m $system $user)
  $fl = Flaws $txt
  if ($fl) { $txt = Lower-I (Chat $m $system "$user`n`nyour previous draft is below. fix exactly these problems and return the whole revised dispatch only: $($fl -join '; ').`n<<<`n$txt`n>>>"); $fl = Flaws $txt }
  [pscustomobject]@{ model = $m; text = $txt; secs = [int]$sw.Elapsed.TotalSeconds; flaws = @($fl) } }

$judgeSys = 'You are a demanding magazine editor. Score drafts strictly. Reply with JSON only.'
$judgeUser = "rubric (0-10 each): voice (rick's style: short sentences, lowercase i, story-first, no trailing fragments, no bullets), story (scene, specific odd details, reader infers), honesty (speculative framing, no promises, no real-person quotes, costs shown), shape (title, dek, lantern line, ficus line, closing door), pull (would a reader forward it). `nreturn {`"scores`":[{`"id`":0,`"voice`":n,`"story`":n,`"honesty`":n,`"shape`":n,`"pull`":n,`"one_fix`":`"...`"}, ...]}`n`n" + (($cands | ForEach-Object -Begin { $i = 0 } -Process { "=== draft $i ===`n$($_.text)`n"; $i++ }) -join "`n")
$jraw = Chat 'qwen3:14b' $judgeSys $judgeUser 0.2 900
$best = 0; $scores = $null
try { $scores = ($jraw -replace '(?s)^.*?(\{.*\}).*$', '$1' | ConvertFrom-Json).scores
  $k = 0; $tot = $scores | ForEach-Object { $_.voice + $_.story + $_.honesty * 2 + $_.shape + $_.pull - 6 * @($cands[$k].flaws).Count; $k++ }; $best = [array]::IndexOf($tot, ($tot | Measure-Object -Maximum).Maximum) } catch {}
$win = $cands[$best]; $alt = $cands[1 - $best]
$stamp = Get-Date -f 'yyyy-MM-dd'; $slug = ($topic -replace '[^\w ]', '' -replace '\s+', '-').ToLower(); if ($slug.Length -gt 50) { $slug = $slug.Substring(0, 50) }
$file = Join-Path $out "$stamp-$slug.md"
$sha = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData([Text.Encoding]::UTF8.GetBytes($win.text))).ToLower()
$fm = "---`nstatus: DRAFT (rick reviews, edits and posts on Substack)`nmodel: $($win.model) (local, open weights)`ntopic: $topic`nlantern: $lantern`nscores: $(($scores | ConvertTo-Json -Compress -Depth 3))`ngenerated: $((Get-Date).ToString('o'))`nflaws_remaining: $(($win.flaws -join '; '))`nsha256: $sha`nlabel_for_readers: `"speculative fiction from CoCivia, an AI-voiced civic persona. written with local open models. edited by rick.`"`n---`n`n"
Set-Content -LiteralPath $file -Value ($fm + $win.text) -Encoding utf8NoBOM
Set-Content -LiteralPath ($file -replace '\.md$', '.alt.md') -Value ("---`nrunner-up: $($alt.model)`n---`n`n" + $alt.text) -Encoding utf8NoBOM
$fl = ($win.text -split "`n" | Where-Object { $_ -match '(?i)\*the ficus report:\*' } | Select-Object -Last 1)
if ($fl) { Add-Content "$base\ficus.txt" ("$stamp | " + ($fl -replace '(?i)^\s*\*the ficus report:\*\s*', '').Trim()) }
$rec = [ordered]@{ job = 'CoCivia-dispatch-r1'; ts = (Get-Date).ToString('o'); file = $file; winner = $win.model; secs = ($cands | ForEach-Object { "$($_.model)=$($_.secs)s" }) -join ','; words = ($win.text -split '\s+').Count; lantern = $lantern; sha256 = $sha }
($rec | ConvertTo-Json -Compress) | Add-Content $rcpt
"draft: $file  winner=$($win.model)  words=$($rec.words)  [$($rec.secs)]"
& "$w\New-Promo.ps1" -Dispatch $file
