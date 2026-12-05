# Pulls a few public "what people are paying attention to" signals as optional hooks. Public machine feeds only.
$out = 'D:\CoCivium\CoCivia\whisperer\trends.json'; $ua = @{ 'User-Agent' = 'CoCivia-dispatch/1.0 (rick; weekly hook scan)' }
$t = [ordered]@{ ts = (Get-Date).ToString('o') }
try { $d = (Get-Date).AddDays(-2)
  $w = Invoke-RestMethod ("https://wikimedia.org/api/rest_v1/metrics/pageviews/top/en.wikipedia/all-access/{0:yyyy}/{0:MM}/{0:dd}" -f $d) -Headers $ua -TimeoutSec 30
  $t.wikipedia_most_read = @($w.items[0].articles | Where-Object { $_.article -notmatch '^(Main_Page|Special:|Wikipedia:|Portal:|File:)' } | Select-Object -First 15 | ForEach-Object { $_.article -replace '_', ' ' }) } catch { $t.wikipedia_most_read = @() }
foreach ($f in @(@{ k='tech'; u='https://news.ycombinator.com/rss' }, @{ k='world'; u='https://feeds.bbci.co.uk/news/rss.xml' })) {
  try { [xml]$x = (Invoke-WebRequest $f.u -Headers $ua -UseBasicParsing -TimeoutSec 30).Content; $t[$f.k] = @($x.rss.channel.item | Select-Object -First 12 | ForEach-Object { "$($_.title)" }) } catch { $t[$f.k] = @() } }
$t | ConvertTo-Json -Depth 4 | Set-Content $out -Encoding utf8NoBOM
"trends: wiki=$($t.wikipedia_most_read.Count) tech=$($t.tech.Count) world=$($t.world.Count)"
