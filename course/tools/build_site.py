#!/usr/bin/env python3
"""build_site.py: turn the course's Markdown files into one self-contained course.html.

    pip install markdown pymdown-extensions     # once
    python3 course/tools/build_site.py            # or give an output path

Writes course.html at the top of the repository. Re-run it after editing any
course page. The page has no outside dependencies except a web font, so it
also works offline (falling back to a system font).
"""
import html
import json
import os
import re

import markdown

HERE = os.path.dirname(os.path.abspath(__file__))
COURSE = os.path.dirname(HERE)
ROOT = os.path.dirname(COURSE)
REPO_URL = "https://github.com/Alameen101/machinelanguage"

PAGES = [  # (slug, file, short label for the menu)
    ("start-here", "START-HERE.md", "Start here"),
    ("overview", "README.md", "Course overview"),
    ("module-01", "module-01-bits-and-bytes.md", "1 · Bits, bytes and the toy CPU"),
    ("module-02", "module-02-logic-to-cpu.md", "2 · Logic gates to a CPU"),
    ("module-03", "module-03-machine-language.md", "3 · Machine language"),
    ("module-04", "module-04-riscv.md", "4 · RISC-V assembly"),
    ("module-05", "module-05-x86-64.md", "5 · x86-64 assembly"),
    ("module-06", "module-06-c-to-machine-code.md", "6 · C to machine code"),
    ("module-07", "module-07-reverse-engineering.md", "7 · Reverse engineering"),
    ("module-08", "module-08-performance.md", "8 · Performance"),
    ("module-09", "module-09-capstone.md", "9 · Capstone"),
]
SLUG_BY_FILE = {f: s for s, f, _ in PAGES}


def fix_link(href):
    """Point a link from a course page at the right place from course.html."""
    if href.startswith(("http://", "https://", "mailto:", "#")):
        return href, True
    path, _, frag = href.partition("#")
    target = os.path.normpath(os.path.join(COURSE, path))
    name = os.path.relpath(target, COURSE)
    if name in SLUG_BY_FILE:                       # another course page
        return "#" + SLUG_BY_FILE[name], False
    rel = os.path.relpath(target, ROOT)
    if rel == "index.html":                        # the explainer sits beside course.html
        return "index.html", False
    kind = "tree" if os.path.isdir(target) else "blob"
    url = f"{REPO_URL}/{kind}/main/{rel}"
    return url + ("#" + frag if frag else ""), True


def render(slug, text):
    text = text.replace("<details>", '<details markdown="1">')
    body = markdown.markdown(text, extensions=["tables", "pymdownx.superfences", "md_in_html", "sane_lists"],
                             tab_length=2)  # course files indent list content by 2–3 spaces, GitHub-style

    def link(m):
        href, external = fix_link(html.unescape(m.group(1)))
        extra = ' target="_blank" rel="noopener"' if external and not href.startswith("#") else ""
        return f'<a href="{html.escape(href, quote=True)}"{extra}'
    body = re.sub(r'<a href="([^"]*)"', link, body)

    count = 0

    def task(m):
        nonlocal count
        count += 1
        return f'<li class="task"><label><input type="checkbox" data-k="{slug}-{count}"> <span>{m.group(1)}</span></label>'
    body = re.sub(r"<li>\[ \] (.*?)(?=</li>|<ul>)", task, body, flags=re.S)

    body = re.sub(r"<table>", '<div class="scroll"><table>', body).replace("</table>", "</table></div>")
    title = re.search(r"<h1>(.*?)</h1>", body).group(1)
    return title, body, count


def build(out=None):
    pages = []
    for slug, fname, label in PAGES:
        with open(os.path.join(COURSE, fname), encoding="utf-8") as f:
            title, body, tasks = render(slug, f.read())
        pages.append({"slug": slug, "label": label, "title": re.sub("<[^>]+>", "", title), "tasks": tasks})
        pages[-1]["html"] = body

    sections = "\n".join(
        f'<article id="p-{p["slug"]}" hidden>{p["html"]}</article>' for p in pages)
    meta = json.dumps([{k: p[k] for k in ("slug", "label", "title", "tasks")} for p in pages])

    with open(os.path.join(HERE, "site-template.html"), encoding="utf-8") as f:
        page = f.read()
    page = page.replace("/*PAGES*/[]", meta).replace("<!--SECTIONS-->", sections)
    out = out or os.path.join(ROOT, "course.html")
    with open(out, "w", encoding="utf-8") as f:
        f.write(page)
    total = sum(p["tasks"] for p in pages)
    print(f"wrote {os.path.relpath(out)}: {len(pages)} pages, {total} checklist items")


if __name__ == "__main__":
    import sys
    build(sys.argv[1] if len(sys.argv) > 1 else None)
