# RickPublic (mirror)

Owner-maintained, agent-readable mirror of [rickpublic.substack.com](https://rickpublic.substack.com), synced every 6 hours from the public RSS feed.

- Posts: `posts/` (Markdown + front matter with canonical Substack URL and SHA-256)
- Revisions: `raw/<slug>/<sha>.html` (every changed version kept)
- Machine indexes: `llms.txt`, `posts.json`, `index.json`
- Site: https://cocivium.github.io/RickPublic/ (each page declares the Substack original as canonical)
- Coverage: posts from 2026-07-24 onward (RSS window); older posts pending Substack export backfill.
