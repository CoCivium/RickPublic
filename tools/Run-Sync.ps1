# Runs the RickPublic RSS mirror (uv supplies markdownify in an isolated env). Used by the scheduled task.
$env:PYTHONUTF8 = '1'
uv run --quiet --python 3.12 --with markdownify python 'D:\CoCivium\RickPublic\tools\sync_rss.py' 2>&1 | Tee-Object -FilePath 'D:\CoCivium\RickPublic\last-run.log'
