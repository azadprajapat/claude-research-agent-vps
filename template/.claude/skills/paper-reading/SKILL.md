---
name: paper-reading
description: Read a research paper in depth and write a structured, reusable note (claims, assumptions, theorems with numbers, methods, limitations, relevance to the programme), or compare several papers side by side. Use whenever a direction requires understanding a paper, and for every relevance-3 paper from the arXiv scan.
---

# Reading a paper

Get the full text: `curl -sL https://arxiv.org/pdf/<ID> -o /tmp/<ID>.pdf && pdftotext -layout /tmp/<ID>.pdf /tmp/<ID>.txt`
(or WebFetch the arXiv HTML). Read with a purpose: which goal (G-number) does this serve, and what exactly do we need?

Write `literature/papers/<bibkey>.md`:

```
# <Title> — <Authors> (<year>), arXiv:<ID>v<k>
Read: <date>, depth: abstract | skim | sections X–Y | full. For: G<n>.

## One-paragraph summary (own words)
## Setting and assumptions
## Main results              (each as: "Thm N (p. P): statement" — exact numbering, version-specific)
## Methods / key techniques
## Resource / cost numbers   (with units, constants, regime)
## Limitations and caveats   (what is NOT shown; hidden constants; asymptotic vs concrete)
## Relevance to the programme
   - what we can reuse directly (formula, bound, construction)
   - what it changes in DIRECTIONS.md
## Open questions it raises
## Critique                  (referee-style: correctness concerns, missing comparisons, overclaims)
```

Rules: theorem/equation numbers only from the text you opened; label anything inferred `[inferred]`.
After writing, run `citation-check` for the paper, update its row in `literature/watch.md`, and add rows to
`literature/known-results.md` for any programme claim the paper already contains.

## Comparing papers
When two or more papers address the same question, write `literature/compare-<topic>.md`: one table with rows =
assumptions, primitives, cost model, asymptotic cost, concrete numbers, noise/error treatment, and a short "what this
means for us" section.
