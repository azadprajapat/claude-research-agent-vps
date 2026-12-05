#!/usr/bin/env python3
"""Add every report / weekly summary / council review not yet listed in READING.md under "To read".

Run by run-agent.sh after each iteration (and safe to run any time; idempotent).
{{OWNER}} (or the chat assistant) marks items read by moving them to "## Read" and ticking them: - [x].
"""
import glob
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
READING = os.path.join(ROOT, "READING.md")
PATTERNS = ["reports/*.md", "reports/weekly/*.md", "reviews/*.md"]

HEADER = """# Reading tracker — what {{OWNER}} has read / still needs to read

New reports, weekly summaries and council reviews are added under **To read** automatically after every run
(`tools/track_reading.py`). When you have read one, move it to **Read** and tick it (`- [x]`), or just tell the
chat assistant "mark X read" / "mark all read".

## To read

## Read
"""


def summary_for(path):
    """One-line summary: the PROGRESS.md line that links this file, else the file's first heading."""
    try:
        with open(os.path.join(ROOT, "PROGRESS.md"), encoding="utf-8") as f:
            for line in f:
                if path in line and line.startswith("- "):
                    s = line[2:].strip()
                    s = s.replace(f" – {path}", "").replace(f" - {path}", "")
                    return s[:300]
    except FileNotFoundError:
        pass
    try:
        with open(os.path.join(ROOT, path), encoding="utf-8") as f:
            for line in f:
                if line.startswith("#"):
                    return line.lstrip("#").strip()[:200]
    except OSError:
        pass
    return os.path.basename(path)


def main():
    if not os.path.exists(READING):
        with open(READING, "w", encoding="utf-8") as f:
            f.write(HEADER)
    with open(READING, encoding="utf-8") as f:
        text = f.read()

    files = sorted({p for pat in PATTERNS for p in glob.glob(os.path.join(ROOT, pat))}, reverse=True)
    rel = [os.path.relpath(p, ROOT) for p in files]
    new = [p for p in rel if f"`{p}`" not in text]
    if not new:
        return

    lines = [f"- [ ] {summary_for(p)} — `{p}`" for p in new]
    m = re.search(r"^## To read[ \t]*\n", text, re.M)
    if m is None:
        text = text.rstrip("\n") + "\n\n## To read\n"
        m = re.search(r"^## To read[ \t]*\n", text, re.M)
    text = text[: m.end()] + "\n".join(lines) + "\n" + text[m.end():]
    with open(READING, "w", encoding="utf-8") as f:
        f.write(text)
    print(f"track_reading: added {len(new)} item(s) to READING.md")


if __name__ == "__main__":
    main()
