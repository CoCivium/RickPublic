# Companion drafts for a dispatch: a Substack Note and a LinkedIn post, in rick's voice. Drafts only; rick posts them himself.
param([string]$Dispatch)
if (-not $Dispatch) { $Dispatch = (Get-ChildItem 'D:\CoCivium\CoCivia\dispatches' -Filter '*.md' | Where-Object Name -notmatch '\.(alt|promo)\.md$' | Sort-Object LastWriteTime -Descending | Select-Object -First 1).FullName }
$txt = (Get-Content $Dispatch -Raw) -replace '(?s)^---.*?---', ''
$sys = @'
you write short companion posts for rick's weekly CoCivia dispatch. rick's style: lowercase i and rick, short sentences, no trailing half-sentences, story-first, the reader owns the conclusion.
honesty: it is speculative fiction from an AI-voiced persona; say so lightly. no hype, no fake urgency, no clickbait questions, no hashtag walls (max 2 hashtags on linkedin, none on the note). never name real people.
'@
$usr = @"
dispatch:
<<<
$txt
>>>
write two things, separated by a line '=====':
1. a Substack Note: 2-4 short sentences that open with one concrete image from the dispatch and end with a quiet pull to read it. no link text; rick adds the link.
2. a LinkedIn post: 4-7 short lines. one image from the story, one line on why it might matter for how we build things now, one line saying it is weekly speculative fiction written with local open models and edited by rick. end with a gentle invitation.
"@
$b = @{ model = 'gemma3:12b'; stream = $false; options = @{ temperature = 0.7; num_predict = 700 }; messages = @(@{ role = 'system'; content = $sys }, @{ role = 'user'; content = $usr }) } | ConvertTo-Json -Depth 6
$r = ((Invoke-RestMethod http://127.0.0.1:11434/api/chat -Method Post -Body $b -ContentType 'application/json' -TimeoutSec 600).message.content).Trim()
$r = [regex]::Replace($r, "\bI(?=('m|'ve|'d|'ll|\b))", 'i')
$out = $Dispatch -replace '\.md$', '.promo.md'
Set-Content $out ("---`nfor: $(Split-Path $Dispatch -Leaf)`nstatus: DRAFT (rick edits and posts)`n---`n`n" + $r) -Encoding utf8NoBOM
"promo: $out"
