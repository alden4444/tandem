# Tandem

A personal skill for the Antigravity CLI (`agy`) that lets Gemini hand work to Claude Code without leaving the same TUI. It runs your local `claude -p` CLI, so it uses the Claude seat or plan you already have. There's no API key and no MCP server.

Gemini still does multi-file engineering, searches, browser and MCP work, builds, and tests. Claude is called for planning, taste-sensitive code and copy, hard debugging, and reviewing Gemini's diffs.

## What's included

```
SKILL.md                      skill definition and routing guidance agy loads
scripts/claude-ask            Python wrapper around `claude -p`
install.sh                    symlinks the skill and adds the routing rule
snippets/gemini-routing.md    routing rules appended to ~/.gemini/GEMINI.md
snippets/statusline-claude.sh optional statusline segment
```

## Requirements

- `agy` with skills support
- Claude Code installed and logged in (`claude -p` works from your shell)
- Python 3.10+
- `jq`, only if you use the statusline snippet

## Setup

```bash
git clone https://github.com/alden4444/tandem.git ~/tandem
cd ~/tandem && ./install.sh
```

`install.sh` symlinks `~/.gemini/skills/claude` to the cloned repo (so `git pull` keeps it up to date) and appends `snippets/gemini-routing.md` to `~/.gemini/GEMINI.md` if it isn't already there.

The statusline step is optional. Copy the body of `snippets/statusline-claude.sh` into `~/.gemini/antigravity-cli/statusline.sh` and add `$seg_claude` and `$seg_claude_ctx` wherever you build your status line. While a call is running and for 120 seconds after it finishes, they show a small orange `claude <model>` segment and a compact bar of Claude's context-window usage (`✳ ━───────── 8%`). The bar shows real context usage reported by `claude -p`. It is not your account's 5-hour or weekly quota, because Claude Code doesn't expose that locally.

On Hyprland, `claude-ask` also tints the active window border Anthropic orange while `claude -p` runs and puts the original colour back afterwards. This also happens on errors, Ctrl+C, and SIGTERM.

## How it routes

| Route | Used for |
| --- | --- |
| `fable` | Vague or open-ended planning, product and creative direction, major architecture decisions. If the call fails on a spend, rate, or usage limit (or the model isn't available), it retries once with `opus`. |
| `opus` | UI, copy, and editorial builds (with `--edit`), careful refactors, hard debugging, and read-only review of Gemini's diffs before a change is called done. |
| `sonnet` | Quick summaries, focused reviews, small tweaks. |
| Gemini (native) | Multi-file engineering, repo-wide search, MCP and browser automation, builds, tests, and checking screenshots. |

The usual loop: Claude writes the taste-sensitive part, Gemini runs the checks and takes screenshots, and any defects go back to Claude with the same session. When Gemini builds something non-trivial, it asks Claude for a read-only review of the diff first.

You can also call it directly with `/claude <task>`. That passes the task straight to `claude-ask` without Gemini reading files first.

## claude-ask

```bash
~/.gemini/skills/claude/scripts/claude-ask --model opus --effort high --add-dir ~/src/project <<'EOF'
Review the current git diff for regressions.
EOF
```

| Flag | Meaning |
| --- | --- |
| `--model <name>` | Any Claude alias (`fable`, `opus`, `sonnet`, or future families) or full model ID. Default `opus`. |
| `--fallback <name>` | Fallback model on spend, rate, or availability errors. Defaults to `opus` for non-`opus`/`sonnet` models. |
| `--effort <level>` | Reasoning effort (`low`, `medium`, `high`, `xhigh`, `max`). Default `high`. |
| `--edit` | Let Claude create and modify files. |
| `--add-dir <path>` | Give Claude access to another directory. Can be repeated. |
| `--new` | Start a fresh session instead of resuming. |
| `--resume <id>` | Resume a specific session ID. |

The prompt can be given as an argument or on stdin. Sessions are saved per working directory under `~/.cache/agy-claude/` and resumed automatically, so use `--new` when you switch to an unrelated topic. Output is Claude's reply followed by a one-line footer with the model, effort, mode, duration, and whether the session was new or resumed.

### Safety

- By default Claude runs read-only: plan mode, with only `Read`, `Glob`, and `Grep`.
- `--edit` switches to `acceptEdits` and adds `Edit` and `Write`. It still leaves out `Bash`, so Claude never runs shell commands headlessly. Gemini runs builds and tests in `agy`, where you can see them.
- MCP servers are not loaded for these calls (`--strict-mcp-config`).
- Don't let Gemini edit the same files while Claude is running with `--edit`.

## Caveats

- No live token streaming inside `agy`. The wrapper waits for `claude -p` to finish and then prints the whole reply. The statusline segment is the only sign that a call is still running.
- Automatic routing is rule-based. It comes from the instructions in `GEMINI.md` and `SKILL.md`, so Gemini will sometimes pick the wrong model or skip Claude when it should have used it. Name the model or use `/claude` when it matters.
- Calling `claude -p` headlessly from another tool uses your Claude plan's usage. Check that your organisation's policy allows this kind of use before you rely on it.
