# 5. GitHub: a private repo and two credentials

Each research workspace is its own **private** GitHub repo. The agent's work lands there after every run, so you can
read it on github.com or the GitHub app, and you steer it with issues.

## 5.1 Create the repo

On github.com → **New repository**:
- Name: e.g. `my-research`
- **Private**
- **Do not** add a README, .gitignore or license (it must be empty; `new-project.sh` makes the first commit).

## 5.2 Deploy key (for git push) — made by the script

`new-project.sh` generates an SSH key on the VPS and prints it. You add it at
`https://github.com/<you>/<repo>/settings/keys` → **Add deploy key** → paste → tick **Allow write access**.
This key can only touch this one repo.

## 5.3 Fine-grained token (for issues) — you make it now

The agent reads goals and posts questions through the GitHub API.

1. github.com → your avatar → **Settings → Developer settings → Personal access tokens → Fine-grained tokens →
   Generate new token**.
2. Name `research-agent`, expiration e.g. 90 days or 1 year (put a reminder in your calendar).
3. **Repository access: Only select repositories** → your research repo.
4. **Permissions → Repository permissions:** **Issues: Read and write**. (Metadata: Read-only is added automatically.)
5. Generate, copy it. `new-project.sh` asks for it (hidden input) and stores it in `~/.config/github/agent-token`
   with mode 600. Do not paste it anywhere else.

Because it is your token, the agent's comments appear under your name. The agent therefore starts every comment with
**`🤖 Agent:`**; comments without it are yours.

## 5.4 Labels

`new-project.sh` creates them:

| Label | Meaning |
|---|---|
| `goal` | A goal for the agent. **Only you create these.** No open goal → the agent does not run |
| `P1` `P2` `P3` | Priority. The agent works P1 first |
| `needs-you` | The agent asks you something |
| `responded` | You answered (add it when you reply) → the agent handles it first next run |
| `agent-working` | The agent is acting on your answer |
| `paused` | Keep the goal, but don't work on it |
| `reading` | Your own study item; the agent leaves it alone |

Next: [6. Create your research workspace](06-new-project.md)
