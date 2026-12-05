$p = gh api repos/CoCivium/RickPublic/pages | ConvertFrom-Json
"pages status: $($p.status)  url: $($p.html_url)"
try { $h = (Invoke-WebRequest 'https://cocivium.github.io/RickPublic/' -UseBasicParsing -TimeoutSec 30).Content
  'home: ' + ([regex]::Match($h, '<title>[^<]*</title>').Value) } catch { "home not up yet: $($_.Exception.Message)" }
$f = (Get-ChildItem 'D:\CoCivium\RickPublic\posts' -Filter *.md | Sort-Object Name -Descending | Select-Object -First 1).BaseName
try { $h = (Invoke-WebRequest "https://cocivium.github.io/RickPublic/posts/$f.html" -UseBasicParsing -TimeoutSec 30).Content
  'post canonical: ' + ([regex]::Match($h, '<link rel="canonical"[^>]*>').Value) } catch { "post not up yet: $($_.Exception.Message)" }
try { 'llms.txt lines: ' + ((Invoke-WebRequest 'https://cocivium.github.io/RickPublic/llms.txt' -UseBasicParsing -TimeoutSec 30).Content -split "`n").Count } catch { 'llms.txt not up yet' }
