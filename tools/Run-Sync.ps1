# Runs the RickPublic RSS mirror, rebuilds site files, and pushes to CoCivium/RickPublic only if something changed.
$env:PYTHONUTF8 = '1'; $root = 'D:\CoCivium\RickPublic'
uv run --quiet --python 3.12 --with markdownify python "$root\tools\sync_rss.py" 2>&1 | Tee-Object -FilePath "$root\last-run.log"
& "$root\tools\Build-Site.ps1" | Add-Content "$root\last-run.log"
# keep a public backup of the CoCivia engine (voice, lore, tools; never drafts, stats or notes)
$eng = "$root\cocivia-engine"; New-Item -ItemType Directory -Force "$eng\whisperer","$eng\lore" | Out-Null
robocopy 'D:\CoCivium\CoCivia\whisperer' "$eng\whisperer" *.md *.txt *.ps1 Modelfile.* /XF trends.json /NJH /NJS /NFL /NDL /NP | Out-Null
robocopy 'D:\CoCivium\CoCivia\lore' "$eng\lore" *.md /NJH /NJS /NFL /NDL /NP | Out-Null
Copy-Item 'D:\CoCivium\CoCivia\ficus.txt' "$eng\ficus.txt" -Force
if (Test-Path "$root\.git") {
  git -C $root add -A
  if (git -C $root diff --cached --name-only) {
    git -C $root commit --quiet -m ("RickPublic sync " + (Get-Date -f 'yyyy-MM-dd HH:mm')) -m "Automated RSS mirror (owner sync)."
    git -C $root push --quiet origin main 2>&1 | Add-Content "$root\last-run.log"
    ('{"ts":"' + (Get-Date).ToString('o') + '","pushed":"' + (git -C $root rev-parse HEAD) + '"}') | Add-Content "$root\receipts.jsonl"
  } }
