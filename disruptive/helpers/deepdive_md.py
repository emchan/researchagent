#!/usr/bin/env python3
"""Convert the deep-dive wave's sources/*.md files to the report's HTML dialect.

Convention (enforced by the generator's census):
  - one file per topic, filename NN-slug.md
  - first line `# Title` -> section <h2> (returned separately)
  - `##`/`###`/`####` -> <h3>/<h4>/<h5>
  - paragraphs, - lists, 1. ordered lists, pipe tables, inline code, links,
    **bold**, *italic*, > blockquotes are supported
  - a heading whose text starts with "Takeaways" is rendered as the report's
    .takeaways box (<div class="takeaways"><strong>..</strong><ul>..</ul></div>)
  - `## References` must be followed by a pipe table whose rows the generator
    counts (reference-count census); links are emitted as real <a href>.
  - raw HTML in the md is escaped (no raw-HTML injection from sources)
  - anchor ids for headings: deepdive-{nn}-{slug}-{n} (deterministic)
"""
import html as _h
import re

INLINE_CODE = re.compile(r'`([^`]+)`')
LINK = re.compile(r'\[([^\]]+)\]\(([^()\s]+)\)')  # http(s) + relative (cross-subproject links)
BOLD = re.compile(r'\*\*([^*]+)\*\*')
ITALIC = re.compile(r'(?<!\*)\*([^*\n]+)\*(?!\*)')


def _inline(text):
    """md inline -> html (escaped first, then re-open allowed constructs)."""
    s = _h.escape(text, quote=False)
    s = INLINE_CODE.sub(lambda m: f'<code>{m.group(1)}</code>', s)
    s = LINK.sub(lambda m: f'<a href="{m.group(2)}">{m.group(1)}</a>', s)
    s = BOLD.sub(lambda m: f'<strong>{m.group(1)}</strong>', s)
    s = ITALIC.sub(lambda m: f'<em>{m.group(1)}</em>', s)
    return s


def _split_row(line):
    line = line.strip()
    if line.startswith('|'):
        line = line[1:]
    if line.endswith('|'):
        line = line[:-1]
    return [c.strip() for c in line.split('|')]


def md_to_html(md, id_prefix):
    """md text -> (body_html, title, n_ref_rows)."""
    lines = md.splitlines()
    title = None
    out = []
    i = 0
    n = 0
    hid = 0
    ref_rows = 0
    in_takeaways = False

    def close_takeaways():
        nonlocal in_takeaways
        if in_takeaways:
            out.append('</ul></div>')
            in_takeaways = False

    while i < len(lines):
        line = lines[i]
        stripped = line.strip()
        if not stripped:
            i += 1
            continue
        # headings
        m = re.match(r'^(#{1,6})\s+(.*)$', stripped)
        if m:
            level = len(m.group(1))
            text = m.group(2).strip()
            if level == 1:
                if title is None:
                    title = text
                i += 1
                continue
            close_takeaways()
            hid += 1
            aid = f'{id_prefix}-{hid}'
            tag = f'h{min(level + 1, 6)}'  # h1 is the section h2; shift down
            if text.lower().startswith('takeaways'):
                out.append(f'<div class="takeaways" id="{aid}"><strong>{_inline(text)}</strong>')
                in_takeaways = True
            else:
                out.append(f'<{tag} id="{aid}">{_inline(text)}</{tag}>')
            i += 1
            continue
        # pipe table
        if stripped.startswith('|') and i + 1 < len(lines) and re.match(r'^\|[\s:|-]+\|?$', lines[i + 1].strip()):
            header = _split_row(stripped)
            i += 2
            rows = []
            while i < len(lines) and lines[i].strip().startswith('|'):
                rows.append(_split_row(lines[i]))
                i += 1
            close_takeaways()
            ncols = len(header)
            th = ''.join(f'<th>{_inline(c)}</th>' for c in header)
            trs = []
            for r in rows:
                r = (r + [''] * ncols)[:ncols]
                trs.append('<tr>' + ''.join(f'<td>{_inline(c)}</td>' for c in r) + '</tr>')
            out.append(f'<div class="tablewrap"><table class="deepdive-table"><thead><tr>{th}</tr></thead>'
                       f'<tbody>{"".join(trs)}</tbody></table></div>')
            continue
        # unordered list
        if re.match(r'^[-*]\s+', stripped):
            close_takeaways()
            items = []
            while i < len(lines) and re.match(r'^\s*[-*]\s+', lines[i]):
                items.append([re.sub(r'^\s*[-*]\s+', '', lines[i]).strip()])
                i += 1
            # wrapped continuation lines (indented, non-block) belong to the
            # last list item — otherwise inline spans split across lines leak
            if items and i < len(lines) and lines[i][:1] in (" ", "\t"):
                while i < len(lines):
                    nx = lines[i]
                    sx = nx.strip()
                    if not sx or not nx[:1].isspace():
                        break
                    if re.match(r"^(#{1,6}\s|\||```|>|<)", sx):
                        break
                    items[-1].append(sx)
                    i += 1
            out.append('<ul>' + ''.join(f'<li>{_inline(' '.join(t))}</li>' for t in items) + '</ul>')
            continue
        # ordered list
        if re.match(r'^\d+[.)]\s+', stripped):
            close_takeaways()
            items = []
            while i < len(lines) and re.match(r'^\s*\d+[.)]\s+', lines[i]):
                items.append([re.sub(r'^\s*\d+[.)]\s+', '', lines[i]).strip()])
                i += 1
            # wrapped continuation lines (indented, non-block) belong to the
            # last list item — otherwise inline spans split across lines leak
            if items and i < len(lines) and lines[i][:1] in (" ", "\t"):
                while i < len(lines):
                    nx = lines[i]
                    sx = nx.strip()
                    if not sx or not nx[:1].isspace():
                        break
                    if re.match(r"^(#{1,6}\s|\||```|>|<)", sx):
                        break
                    items[-1].append(sx)
                    i += 1
            out.append('<ol>' + ''.join(f'<li>{_inline(' '.join(t))}</li>' for t in items) + '</ol>')
            continue
        # blockquote
        if stripped.startswith('>'):
            close_takeaways()
            buf = []
            while i < len(lines) and lines[i].strip().startswith('>'):
                buf.append(re.sub(r'^\s*>\s?', '', lines[i]))
                i += 1
            out.append(f'<blockquote>{_inline(" ".join(buf))}</blockquote>')
            continue
        # paragraph: consume until blank line
        close_takeaways()
        buf = [stripped]
        i += 1
        while i < len(lines) and lines[i].strip() and not re.match(r'^(#{1,6}\s|[-*]\s|\d+[.)]\s|\||>)', lines[i].strip()):
            buf.append(lines[i].strip())
            i += 1
        out.append(f'<p>{_inline(" ".join(buf))}</p>')
    close_takeaways()
    body = '\n'.join(out)
    # references census: count rows of the table under a "References" heading
    rm = re.search(r'<h3[^>]*>References[^<]*</h3>\s*<div class="tablewrap"><table class="deepdive-table">.*?<tbody>(.*?)</tbody>',
                   body, re.S)
    if rm:
        ref_rows = len(re.findall(r'<tr>', rm.group(1)))
    return body, (title or 'Untitled'), ref_rows


def convert_topic(md_text, nn, slug):
    body, title, ref_rows = md_to_html(md_text, f'dd-{nn}-{slug}')
    return body, title, ref_rows
