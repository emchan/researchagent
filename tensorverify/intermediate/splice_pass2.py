#!/usr/bin/env python3
"""Pass 2: replace {{BUGTABLE}} and {{CODESAMPLES}} tokens once the subagent files exist.
Extracts the substantive content from the subagent pages and inlines it, so the findings
file stays self-contained. Idempotent: skips tokens that are already gone."""
import io, os, re, sys

SRC = "/mnt/f/researchagent/tensorverify/findings-qwen4-35B-A3B.html"

def rd(p):
    with io.open(p, encoding="utf-8") as f: return f.read()

content = rd(SRC)
orig = len(content)
log = []

def extract_body(path):
    """Return (body_inner, style_text) from a full HTML page."""
    src = rd(path)
    styles = "\n".join(re.findall(r"<style>([\s\S]*?)</style>", src))
    m = re.search(r"<body[^>]*>([\s\S]*)</body>", src)
    body = m.group(1) if m else src
    return body.strip(), styles

def replace_token(token, path, transform=None):
    global content
    if ("{{" + token + "}}") not in content:
        log.append(f"SKIP token {token}: not present (already replaced)")
        return
    if not os.path.exists(path):
        log.append(f"WARN token {token}: source {path} missing — leaving token")
        return
    body, styles = extract_body(path)
    if transform:
        body = transform(body, styles)
    content = content.replace("{{" + token + "}}", body)
    log.append(f"OK replaced {{{{{token}}}}} with {os.path.basename(path)} content ({len(body)} chars)")

# --- bug table: keep everything except the first banner div; scope styles under .bugtable-wrap ---
def bug_transform(body, styles):
    # drop the AI banner paragraph/div (the findings page has its own disclaimer)
    body = re.sub(r'<div class="banner">[\s\S]*?</div>', '', body, count=1)
    body = re.sub(r'<p class="warn">[\s\S]*?</p>', '', body, count=1)
    # scope the subagent's CSS to avoid collisions: prefix selectors with .bt-scope
    scoped = []
    for rule in re.findall(r'([^{}]+)\{([^{}]*)\}', styles):
        sel, decl = rule[0].strip(), rule[1].strip()
        if not sel or sel.startswith("@"):
            continue
        sels = []
        for s in sel.split(","):
            s = s.strip()
            if not s: continue
            if s in ("body", "html"):
                sels.append(".bt-scope")
            else:
                sels.append(".bt-scope " + s)
        if sels:
            scoped.append(",\n".join(sels) + "{" + decl + "}")
    style_tag = "<style>\n.bt-scope{max-width:none;margin:0;padding:0;font-size:inherit}\n" + "\n".join(scoped) + "\n</style>"
    return '<div class="bt-scope">\n' + style_tag + "\n" + body + "\n</div>"

# --- code samples: keep the summary table + all sample blocks; scope styles similarly ---
def code_transform(body, styles):
    body = re.sub(r'<div class="banner">[\s\S]*?</div>', '', body, count=1)
    body = re.sub(r'<p class="warn">[\s\S]*?</p>', '', body, count=1)
    scoped = []
    for rule in re.findall(r'([^{}]+)\{([^{}]*)\}', styles):
        sel, decl = rule[0].strip(), rule[1].strip()
        if not sel or sel.startswith("@"):
            continue
        sels = []
        for s in sel.split(","):
            s = s.strip()
            if not s: continue
            if s in ("body", "html"):
                sels.append(".cs-scope")
            else:
                sels.append(".cs-scope " + s)
        if sels:
            scoped.append(",\n".join(sels) + "{" + decl + "}")
    style_tag = "<style>\n.cs-scope{max-width:none;margin:0;padding:0;font-size:inherit}\n" + "\n".join(scoped) + "\n</style>"
    return '<div class="cs-scope">\n' + style_tag + "\n" + body + "\n</div>"

replace_token("BUGTABLE", "/tmp/opencode/bug_table.html", bug_transform)
replace_token("CODESAMPLES", "/tmp/opencode/code_samples.html", code_transform)

if "{{BUGTABLE}}" in content or "{{CODESAMPLES}}" in content:
    print("WARNING: tokens remain:", re.findall(r"\{\{[A-Z]+\}\}", content))

with io.open(SRC, "w", encoding="utf-8", newline="") as f:
    f.write(content)
print("\n".join(log))
print(f"bytes: {orig} -> {len(content)}")