---
name: citation-check
description: Verify that every citation the agent writes is real and correctly attributed (arXiv ID, title, authors, year, and the theorem/equation number cited), and keep literature/references.bib in sync. Use before finishing any iteration that added or changed citations, and on any paper/ section before it is called done.
---

# Citation check

A citation is only allowed in the repository if it was checked against the primary record.

1. **Collect** every citation added or changed in this iteration (`git diff`; grep for `arXiv:`, `\d{4}\.\d{4,5}`, `doi`, `et al.`).
2. **Check metadata** for each arXiv ID with the arXiv API: `http://export.arxiv.org/api/query?id_list=<ID>` → confirm
   title, first author and year match what we wrote. For DOIs use `https://api.crossref.org/works/<DOI>`. If the ID was
   guessed or does not match: fix it, or replace it with `[CITATION NEEDED: <what>]`. Never "repair" a citation from memory.
3. **Check content pointers.** For every "Thm/Lemma/Prop/Eq./Sec. N of <paper>" written this iteration, confirm the number
   and the statement by opening the paper (`curl -sL https://arxiv.org/pdf/<ID> -o /tmp/<ID>.pdf && pdftotext -layout
   /tmp/<ID>.pdf /tmp/<ID>.txt`, or the arXiv HTML). Note the arXiv **version** (v1/v2…) — numbering can differ.
4. **Bibliography.** Add/update a BibTeX entry in `literature/references.bib` for each verified paper (key
   `firstauthorYEARword`, with `eprint`, `archivePrefix = {arXiv}`, `version`, `note = {verified YYYY-MM-DD}`).
5. **Report** in the iteration report: `Citations checked: N ok, M fixed, K unresolved` and list the fixes.
