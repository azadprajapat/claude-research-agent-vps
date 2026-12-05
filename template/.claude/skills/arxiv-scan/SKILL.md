---
name: arxiv-scan
description: Scan arXiv and the web for new papers and news relevant to the research programme and log them in literature/watch.md. Use when the last scan is 20 or more hours old.
---

# Literature and news scan (≤ 15 min)

1. Read the "Last scan" date and the already-logged IDs in `literature/watch.md`.
2. For every non-comment line of `literature/arxiv-queries.txt`, query the arXiv API (WebFetch or curl):
   `http://export.arxiv.org/api/query?search_query=<query>&sortBy=submittedDate&sortOrder=descending&max_results=25`
   Keep only papers submitted since the last scan. Wait ~3 s between API calls (arXiv rate limit).
   Also: one WebSearch for recent work citing the key references in `CLAUDE.md`, and one for recent news in the field.
3. For every new, relevant item (skip ones already in `watch.md`), add a row:
   `| date | arXiv ID / link | title (short) | relevance 1–3 | why it matters for which goal (G-number) | action |`
   Action: `none`, `skim later`, `read in depth → G<n>`, `candidate goal (propose in DIRECTIONS.md)`.
4. Relevance 3 (directly affects current results) → open the abstract (and intro if needed) now, and either note it for
   the active goal or propose it as a candidate in `DIRECTIONS.md` (only {{OWNER}} activates goals). If it already
   contains one of our claims, add a row to `literature/known-results.md`.
5. Update "Last scan: <YYYY-MM-DD HH:MM>" at the top of `watch.md`.
Never log a paper you did not actually see in the API/search results.
