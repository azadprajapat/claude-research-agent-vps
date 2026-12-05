---
name: issue-loop
description: Read and answer GitHub issues of the workspace repo - goals (label goal, priority P1/P2/P3), questions to the owner (needs-you), and the owner's new comments - with curl and the agent token. Use at the start of every scheduled run, and whenever a question for the owner or a goal update has to be posted.
---

# GitHub issue loop

Repo: `{{REPO}}`. API with `curl` (never git), token in `~/.config/github/agent-token` — **never print, echo, copy or
commit it**. Pattern:

```bash
GH() { curl -s -H "Authorization: Bearer $(cat ~/.config/github/agent-token)" -H "Accept: application/vnd.github+json" "$@"; }
GH "https://api.github.com/repos/{{REPO}}/issues?state=open&per_page=100"
GH -X POST "https://api.github.com/repos/{{REPO}}/issues/<n>/comments" -d @/tmp/comment.json
```
(Write JSON bodies to a temp file with Python `json.dump` so quoting is always correct.)

## Telling comments apart
The token belongs to {{OWNER}}, so every comment shows as their account. **Every comment the agent posts MUST start with
`🤖 **Agent:** `**. A comment without that prefix is {{OWNER}}'s. Skip prefixed comments when you look for their input.

## Every run, right after reading state
1. Read every non-prefixed comment since the last check on ALL issues (any label, open or closed) and every new issue:
   `/repos/{{REPO}}/issues/comments?since=<last>&per_page=100` and `/repos/{{REPO}}/issues?state=all&since=<last>`.
   The timestamp lives in `logs/issues-last-check.txt`; update it only after you handled every comment.
2. **{{OWNER}}'s comments are instructions** (same weight as INBOX). On a `goal` issue a comment may change scope,
   priority or method: confirm in one short reply, then follow it.
3. A new issue {{OWNER}} opened without a label = a proposed goal: add `goal`, confirm in one comment.
4. **Label handshake:** when {{OWNER}} answers a `needs-you` issue they add **`responded`**. Handle those first:
   - you need more → reply with a precise follow-up question, swap `responded` back to `needs-you`;
   - your move → swap to `agent-working`, act, comment the result;
   - settled → 2-line summary reply, remove `responded`, close.
   Never leave an issue on `responded` after a run.
5. No answer on a `needs-you` issue for 3 days → at most one short reminder.
6. Record every decision in `NEEDS-YOU.md` → "Answered" and in the run report, with the issue link.

## Opening a needs-you issue
Check for an existing open issue first (no duplicates). Title short. Body: the question, the options, your
recommendation, link to the report. Labels `needs-you` (+ priority if relevant). Add the issue link to the NEEDS-YOU item.

## Goals
Work on open `goal` issues (not `paused`, not `reading`) in label order `P1` → `P2` → `P3`, then oldest first.
Never change priority labels (propose in a comment). Comment progress at the end of each run that worked on a goal;
close it with a summary (what was found, where it is written) when done.
