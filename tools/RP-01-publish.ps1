# RP-01 — create public repo CoCivium/RickPublic, first push, enable GitHub Pages, readback.
$ErrorActionPreference = 'Stop'; $root = 'D:\CoCivium\RickPublic'; $repo = 'CoCivium/RickPublic'
& "$root\tools\Build-Site.ps1"
"last-run.log`n.tmp/`n" | Set-Content "$root\.gitignore" -Encoding utf8NoBOM
@"
# RickPublic (mirror)

Owner-maintained, agent-readable mirror of [rickpublic.substack.com](https://rickpublic.substack.com), synced every 6 hours from the public RSS feed.

- Posts: ``posts/`` (Markdown + front matter with canonical Substack URL and SHA-256)
- Revisions: ``raw/<slug>/<sha>.html`` (every changed version kept)
- Machine indexes: ``llms.txt``, ``posts.json``, ``index.json``
- Site: https://cocivium.github.io/RickPublic/ (each page declares the Substack original as canonical)
- Coverage: posts from 2026-07-24 onward (RSS window); older posts pending Substack export backfill.
"@ | Set-Content "$root\README.md" -Encoding utf8NoBOM
$exists = $true; try { gh repo view $repo --json name 2>$null | Out-Null; if ($LASTEXITCODE) { $exists = $false } } catch { $exists = $false }
if ($exists) { throw "$repo already exists; not overwriting" }
gh repo create $repo --public --description "Agent-readable mirror of RickPublic (Substack) essays; canonical stays on Substack." | Out-Null
if (-not (Test-Path "$root\.git")) { git -C $root init --quiet -b main }
git -C $root config core.autocrlf false
git -C $root add -A
git -C $root commit --quiet -m "RickPublic mirror: 20 posts from RSS, llms.txt, posts.json, Pages site" -m "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>" -m "Claude-Session: https://claude.ai/code/session_01MeMzzyp6ZkufcnxQ5jR5WF"
git -C $root remote add origin "https://github.com/$repo.git"
git -C $root push --quiet -u origin main
$head = (git -C $root rev-parse HEAD).Trim(); $remote = ((git -C $root ls-remote origin refs/heads/main) -split '\s+')[0]
"readback match: $($head -eq $remote)  head=$head"
try { gh api -X POST "repos/$repo/pages" -f "source[branch]=main" -f "source[path]=/" --silent; 'pages: enabled (first build takes a few minutes)' } catch { "pages: FAILED $($_.Exception.Message)" }
('{"job":"RP-01","ts":"' + (Get-Date).ToString('o') + '","repo":"' + $repo + '","head":"' + $head + '","readback_match":' + ($head -eq $remote).ToString().ToLower() + '}') | Add-Content "$root\receipts.jsonl"
