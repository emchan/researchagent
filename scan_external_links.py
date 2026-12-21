#!/usr/bin/env python3
"""Scan the whole researchagent repo for external links and report uniques.

Excludes VCS metadata and vendored/cloned source trees (git-repos, node_modules,
.git) which contain third-party code, not authored content.
"""
import os, re, sys, sqlite3, collections, json

ROOT = "/mnt/f/researchagent"
EXCLUDE_DIRS = {".git", "node_modules", "git-repos", "venv", ".venv", "__pycache__",
                ".mypy_cache", ".pytest_cache", "build", "dist", ".ra-cache"}
# file types that carry authored content with links
SCAN_EXT = {".html", ".htm", ".md", ".markdown", ".txt", ".rst"}

# external link: http(s) or protocol-relative, not pointing back into the repo
LINK_RE = re.compile(r'''(?:href|src)\s*=\s*["']?(https?://[^"'\s>]+)''', re.I)
BARE_RE = re.compile(r'''(?<![\w/.-])(https?://[^\s<>"')\]]+)''', re.I)

def norm(u):
    u = u.strip().rstrip('.,;:')
    # strip trailing fragment for dedupe? keep fragment out of identity
    return u

def main():
    files = []
    for dirpath, dirnames, filenames in os.walk(ROOT):
        dirnames[:] = [d for d in dirnames if d not in EXCLUDE_DIRS and not d.startswith('.')]
        for fn in filenames:
            ext = os.path.splitext(fn)[1].lower()
            if ext in SCAN_EXT:
                files.append(os.path.join(dirpath, fn))
    files.sort()

    per_file = collections.OrderedDict()
    domain_counts = collections.Counter()
    total_links = 0
    for fp in files:
        try:
            with open(fp, encoding="utf-8", errors="replace") as f:
                data = f.read()
        except Exception as e:
            print("READ ERR", fp, e, file=sys.stderr)
            continue
        urls = set()
        for m in LINK_RE.finditer(data):
            urls.add(norm(m.group(1)))
        for m in BARE_RE.finditer(data):
            urls.add(norm(m.group(1)))
        # drop empty / repo-internal
        clean = set()
        for u in urls:
            if not u:
                continue
            clean.add(u)
        per_file[os.path.relpath(fp, ROOT)] = sorted(clean)
        total_links += len(clean)
        for u in clean:
            try:
                host = u.split('/', 2)[1] if '://' in u else u.split('/',1)[0]
            except Exception:
                host = u
            domain_counts[host.lower()] += 1

    # existing db urls
    con = sqlite3.connect(os.path.join(ROOT, "articles.db"))
    existing = set(r[0] for r in con.execute("SELECT url FROM articles"))
    con.close()

    all_urls = set()
    for s in per_file.values():
        all_urls.update(s)

    # normalize existing for comparison (strip trailing punct)
    existing_norm = set(norm(u) for u in existing)
    new_urls = sorted(u for u in all_urls if norm(u) not in existing_norm)

    print("=== SUMMARY ===")
    print("files scanned:", len(files))
    print("total link occurrences (dedup per file):", total_links)
    print("unique external URLs found:", len(all_urls))
    print("already in articles.db:", len(all_urls & existing_norm))
    print("NEW unique external URLs:", len(new_urls))
    print()
    print("=== TOP 40 DOMAINS by link count ===")
    for host, c in domain_counts.most_common(40):
        print(f"{c:6d}  {host}")
    print()
    print("=== TOP-LEVEL DOMAIN GROUPS ===")
    tld = collections.Counter()
    for host in domain_counts:
        parts = host.split('.')
        tld['.'.join(parts[-2:]) if len(parts) >= 2 else host] += domain_counts[host]
    for k, v in tld.most_common(30):
        print(f"{v:6d}  {k}")

    # write full new-URL list to a file for review
    out = os.path.join(ROOT, "new_external_links.txt")
    with open(out, "w", encoding="utf-8") as f:
        for u in new_urls:
            f.write(u + "\n")
    print()
    print("wrote new unique URLs ->", out, f"({len(new_urls)} lines)")

    # also dump per-file map
    with open(os.path.join(ROOT, "external_links_map.json"), "w", encoding="utf-8") as f:
        json.dump(per_file, f, indent=1, ensure_ascii=False)

if __name__ == "__main__":
    main()
