# Builds Jekyll site files (GitHub Pages) from index.json: _config.yml, index.md, posts.json. Canonical stays on Substack.
$root = 'D:\CoCivium\RickPublic'
$idx = Get-Content (Join-Path $root 'index.json') -Raw | ConvertFrom-Json -AsHashtable
@'
title: RickPublic (mirror)
description: Owner-maintained, agent-readable mirror of Rick Ballard's RickPublic essays. Canonical copies live on Substack.
url: https://cocivium.github.io
baseurl: /RickPublic
plugins: [jekyll-seo-tag, jekyll-sitemap]
exclude: [raw, tools, receipts.jsonl, last-run.log, index.json, cocivia-engine]
include: [llms.txt]
defaults:
  - scope: { path: posts }
    values: { layout: default }
'@ | Set-Content (Join-Path $root '_config.yml') -Encoding utf8NoBOM
$rows = $idx.GetEnumerator() | Sort-Object { $_.Value.date } -Descending
$md = @('---', 'title: RickPublic (mirror)', '---', '',
  'Owner-maintained mirror of [rickpublic.substack.com](https://rickpublic.substack.com). Each page links its Substack original as canonical. Machine-readable: [llms.txt](llms.txt) · [posts.json](posts.json).', '')
$md += $rows | ForEach-Object { $f = $_.Value.file -replace '\.md$', '.html'; '- {0}: [{1}]({2}) ([original]({3}))' -f $_.Value.date, $_.Value.title, $f, $_.Value.url }
$md -join "`n" | Set-Content (Join-Path $root 'index.md') -Encoding utf8NoBOM
($rows | ForEach-Object { [ordered]@{ slug=$_.Key; title=$_.Value.title; date=$_.Value.date; canonical_url=$_.Value.url; markdown=$_.Value.file; sha256=$_.Value.sha256 } }) | ConvertTo-Json -Depth 4 | Set-Content (Join-Path $root 'posts.json') -Encoding utf8NoBOM
'site files built: ' + @($rows).Count + ' posts'
