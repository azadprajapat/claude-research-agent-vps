#!/usr/bin/env python3
"""Convert a `claude -p --output-format stream-json --verbose` log into a readable Markdown transcript.

Usage: transcript.py <run.jsonl> <out.md> [--live]
Shows the agent's reasoning (thinking), its messages, every tool call, and truncated tool results.
"""
import json
import sys
from datetime import datetime

MAX_RESULT = 1500
MAX_INPUT = 1200


def clip(text, n):
    text = text if isinstance(text, str) else json.dumps(text, ensure_ascii=False)
    return text if len(text) <= n else text[:n] + f"\n… [{len(text) - n} more characters]"


def tool_input_summary(name, inp):
    if name in ("Read", "Write", "Edit") and "file_path" in inp:
        extra = ""
        if name == "Write":
            extra = f" ({len(inp.get('content', ''))} chars)"
        return f"`{inp['file_path']}`{extra}"
    if name == "Bash":
        return f"\n```bash\n{clip(inp.get('command', ''), MAX_INPUT)}\n```"
    if name in ("WebFetch",):
        return f"<{inp.get('url', '')}>"
    if name == "WebSearch":
        return f"“{inp.get('query', '')}”"
    if name in ("Grep", "Glob"):
        return f"`{inp.get('pattern', '')}`" + (f" in `{inp['path']}`" if inp.get("path") else "")
    if name == "Skill":
        return f"**{inp.get('skill', '')}**"
    return f"\n```json\n{clip(json.dumps(inp, ensure_ascii=False, indent=1), MAX_INPUT)}\n```"


def result_text(content):
    if isinstance(content, list):
        parts = []
        for c in content:
            if isinstance(c, dict) and c.get("type") == "text":
                parts.append(c.get("text", ""))
            elif isinstance(c, dict):
                parts.append(f"[{c.get('type', 'item')}]")
        return "\n".join(parts)
    return content if isinstance(content, str) else json.dumps(content, ensure_ascii=False)


def main(src, dst, live=False):
    out = []
    step = 0
    final = None
    with open(src, encoding="utf-8", errors="replace") as f:
        for line in f:
            line = line.strip()
            if not line.startswith("{"):
                continue
            try:
                ev = json.loads(line)
            except json.JSONDecodeError:
                continue
            t = ev.get("type")
            if t == "system" and ev.get("subtype") == "init":
                out.append(f"_Model: {ev.get('model', '?')} · cwd: `{ev.get('cwd', '')}`_\n")
            elif t == "assistant":
                for block in ev.get("message", {}).get("content", []):
                    bt = block.get("type")
                    if bt == "thinking" and block.get("thinking", "").strip():
                        out.append("<details><summary>💭 reasoning</summary>\n\n"
                                   + block["thinking"].strip() + "\n\n</details>\n")
                    elif bt == "text" and block.get("text", "").strip():
                        out.append("🗣 " + block["text"].strip() + "\n")
                    elif bt == "tool_use":
                        step += 1
                        name = block.get("name", "?")
                        out.append(f"**{step}. 🔧 {name}** {tool_input_summary(name, block.get('input', {}))}\n")
            elif t == "user":
                for block in ev.get("message", {}).get("content", []):
                    if isinstance(block, dict) and block.get("type") == "tool_result":
                        txt = result_text(block.get("content", "")).strip()
                        if txt:
                            flag = "❌ error" if block.get("is_error") else "result"
                            out.append(f"<details><summary>{flag}</summary>\n\n```\n"
                                       + clip(txt, MAX_RESULT).replace("```", "ˋˋˋ") + "\n```\n</details>\n")
            elif t == "result":
                final = ev

    head = [f"# Transcript — {src.split('/')[-1].replace('.jsonl', '')}\n"]
    if live:
        head.append(f"**🟢 Still running** — snapshot {datetime.now():%Y-%m-%d %H:%M}, {step} tool calls so far.\n")
    if final:
        mins = (final.get("duration_ms") or 0) / 60000
        head.append(f"**Finished:** {final.get('subtype', '')} · {final.get('num_turns', '?')} turns · "
                    f"{mins:.0f} min · {step} tool calls\n")
    with open(dst, "w", encoding="utf-8") as f:
        f.write("\n".join(head) + "\n---\n\n" + "\n".join(out))
        if final and final.get("result"):
            f.write("\n---\n\n## Final message\n\n" + str(final["result"]).strip() + "\n")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2], "--live" in sys.argv)
