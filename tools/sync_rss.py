"""RickPublic RSS sync: mirror rickpublic.substack.com/feed into an owned, agent-readable archive.
Keeps every revision (raw/<slug>/<sha>.html), current Markdown (posts/), index.json, llms.txt, receipts.jsonl.
Reads only the public RSS feed (the supported machine interface). No archive API, no login."""
import hashlib, json, urllib.request, datetime, pathlib
import xml.etree.ElementTree as ET
from markdownify import markdownify as md

FEED = "https://rickpublic.substack.com/feed"
ROOT = pathlib.Path(r"D:\CoCivium\RickPublic")
NS = {"content": "http://purl.org/rss/1.0/modules/content/", "dc": "http://purl.org/dc/elements/1.1/"}

def main():
    req = urllib.request.Request(FEED, headers={"User-Agent": "RickPublic-mirror/1.0 (owner sync)"})
    data = urllib.request.urlopen(req, timeout=60).read()
    items = ET.fromstring(data).find("channel").findall("item")
    (ROOT / "posts").mkdir(parents=True, exist_ok=True)
    idx_path = ROOT / "index.json"
    index = json.loads(idx_path.read_text(encoding="utf-8")) if idx_path.exists() else {}
    new = changed = same = 0
    for it in items:
        link = it.findtext("link").strip()
        slug = link.rstrip("/").split("/p/")[-1]
        title = (it.findtext("title") or "").strip()
        date = datetime.datetime.strptime(it.findtext("pubDate").strip()[:25], "%a, %d %b %Y %H:%M:%S").date().isoformat()
        html = it.findtext("content:encoded", namespaces=NS) or it.findtext("description") or ""
        sha = hashlib.sha256(html.encode("utf-8")).hexdigest()
        prev = index.get(slug, {}).get("sha256")
        if prev == sha:
            same += 1
            continue
        rawdir = ROOT / "raw" / slug
        rawdir.mkdir(parents=True, exist_ok=True)
        (rawdir / f"{sha[:16]}.html").write_text(html, encoding="utf-8")
        body = md(html, heading_style="ATX").strip()
        fm = {"title": title, "date": date, "canonical_url": link, "source": "substack-rss", "sha256": sha,
              "author": (it.findtext("dc:creator", namespaces=NS) or "").strip(),
              "synced": datetime.datetime.now().isoformat(timespec="seconds")}
        front = "---\n" + "\n".join(f"{k}: {json.dumps(v, ensure_ascii=False)}" for k, v in fm.items()) + "\n---\n\n"
        (ROOT / "posts" / f"{date}-{slug}.md").write_text(front + f"# {title}\n\nOriginal: {link}\n\n{body}\n", encoding="utf-8")
        revs = index.get(slug, {}).get("revisions", [])
        index[slug] = {"title": title, "date": date, "url": link, "sha256": sha,
                       "file": f"posts/{date}-{slug}.md", "revisions": revs + [sha[:16]]}
        if prev:
            changed += 1
        else:
            new += 1
    ordered = dict(sorted(index.items(), key=lambda kv: kv[1]["date"], reverse=True))
    idx_path.write_text(json.dumps(ordered, indent=1, ensure_ascii=False), encoding="utf-8")
    lines = ["# RickPublic", "",
             "> Essays by Rick Ballard on CoCivium and related work. Canonical copies live on Substack; this is the owner-maintained mirror.",
             "", "## Posts", ""]
    lines += [f"- [{v['title']}]({v['url']}): {v['date']} (mirror: {v['file']})" for v in ordered.values()]
    (ROOT / "llms.txt").write_text("\n".join(lines) + "\n", encoding="utf-8")
    rc = {"ts": datetime.datetime.now().isoformat(timespec="seconds"), "feed_items": len(items),
          "new": new, "changed": changed, "unchanged": same, "total_known": len(index)}
    with open(ROOT / "receipts.jsonl", "a", encoding="utf-8") as f:
        f.write(json.dumps(rc) + "\n")
    print(json.dumps(rc))

if __name__ == "__main__":
    main()
