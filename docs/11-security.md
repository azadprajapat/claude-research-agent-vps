# 11. Security notes

The agent runs shell commands on your server without asking you. Keep the blast radius small:

- **Dedicated VPS.** Don't run it on a machine with personal data, other people's data, or production services you
  care about. Sharing it with your own other agents is fine.
- **Prefer a non-root user** (`agent`, see step 2). The scripts work either way.
- **Permission mode.** `run-agent.sh` starts sessions with `--permission-mode auto` plus an allow-list of commands
  (Python, curl, lake, read-only git…). Tighten the list if you like; never use a "skip all permissions" mode.
- **No git for the agent.** It cannot commit/push/reset; the script does that. Your history is safe.
- **Narrow credentials.** Deploy key = one repo. Fine-grained token = one repo, Issues only, with an expiry date.
  Both live only on the VPS, mode 600. The charter forbids printing or committing them.
- **Secrets never in the repo.** `.gitignore` excludes `logs/`, `.env`, `.claude/settings.local.json`. Don't paste
  passwords or API keys into chats or issues.
- **Prompt injection.** The agent reads web pages and PDFs. The charter says goals come only from your GitHub issues/INBOX,
  and the allow-list limits what a malicious page could make it do. Review `transcripts/` now and then.
- **Usage gate** keeps a runaway agent from eating your whole Claude quota.
- **SSH:** keys only, firewall with only port 22 open, fail2ban, unattended upgrades (step 2).
- **Your research repo stays private.** This template repo is public; your workspace is not.
