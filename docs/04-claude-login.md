# 4. Log in to Claude on the VPS

The agent uses **your Claude subscription** (Pro or Max), the same account as the Claude app on your phone. That is
also what makes Remote Control work.

```bash
claude
```

1. Pick a theme, then choose **"Claude account with subscription"** (not an API key — Remote Control and the usage gate
   need the subscription login).
2. The VPS has no browser, so Claude prints a **login URL**. Open it on your laptop/phone, log in, approve, and paste the
   code it shows back into the terminal.
3. Type `/status` to check the account, then `/exit`.

The login is stored in `~/.claude/.credentials.json` and refreshes itself. **Never commit or share that file.**

## Quick test

```bash
mkdir -p ~/work/test && cd ~/work/test
claude -p "Say hello and print the output of: python3 --version"
```

## Test the usage gate

```bash
claude-usage-gate test; echo "exit=$?"
```

`ok: five_hour=..% seven_day=..% (limit 60%)` and `exit=0` means it works. Runs are skipped while either window is above
60 %, so you keep quota for yourself. Change the limit per project in `run-agent.sh`
(`CLAUDE_USAGE_MAX=80 /usr/local/bin/claude-usage-gate ...`). If it reports `usage unknown`, see
[troubleshooting](10-troubleshooting.md).

## Model

The template uses `claude-opus-5-5` (best for research reasoning). On a Pro plan you may prefer `claude-sonnet-5-5` and a
longer interval (every 4–6 h); set it when `new-project.sh` asks, or later in `run-agent.sh` (`--model`).

Next: [5. GitHub repo and tokens](05-github.md)
