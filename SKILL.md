---
name: claude
description: >-
  Orchestrate Anthropic Claude (`fable`, `opus`, `sonnet`) via `claude-ask`
  alongside native Gemini in `agy` for a multi-model workflow that outperforms
  either tool alone. Use automatically for ambiguous planning, creative/UI/copy
  builds, adversarial diff reviews, and subtle debugging, or whenever the user
  invokes `/claude <task>`.
---

# Multi-Model Claude Consultant & Builder (`claude-ask`)

Combine Gemini 4 (fast parallel tools, native multimodal vision, MCP/Paper/browser control, full-app multi-file execution) with Anthropic Claude (`fable`, `opus`, `sonnet`) so the finished product beats single-model Claude Code.

## Verified Model Matrix (Both Families Have 1M Context)

Pick the model based on **cognitive role**, not context size:

- **`--model fable --effort high` (auto-falls back to `opus` if spend-limited):**
  - High-ambiguity master-planning, vague or open-ended product/creative direction, major architectural decisions, and deep ruthless critique where specs are unstructured.
- **`--model opus --effort high` (`claude-opus-5-5`):**
  - Creative/UI/editorial builds (`--edit`), sharp human copywriting, surgical low-drift refactors, hard multi-file debugging, and adversarial code/design review of Gemini's diffs.
- **`--model sonnet --effort medium` (`claude-sonnet-5-5`, or `low` for quick nudges):**
  - Fast source-grounded summaries, targeted reviews, and small copy or code tweaks.
- **Native Gemini 4 Neon / Carbon (stay in `agy`):**
  - Multi-file engineering, repo-wide searches, MCP/Paper/browser automation, builds/tests/CI, and **native multimodal visual inspection** (screenshots across desktop & mobile).

## Multi-Model Quality Loops (How We Beat Claude Code Alone)

1. **Ambiguous or Creative Build Loop (Plan → Build → Visual Verify → Polish):**
   - Frame fuzzy creative/architectural direction with `fable` (auto-fallback `opus`).
   - Run `claude-ask --edit --model opus --effort high` so Claude itself writes the taste-sensitive code/copy (never edit those files concurrently in Gemini).
   - **Gemini verifies:** Run typecheck/lint/tests, capture desktop + mobile screenshots via browser/DevTools, inspect them visually, and send any concrete defects back to Claude (`--resume`) for a targeted fix pass.
2. **Engineering Build + Adversarial Audit Loop:**
   - Gemini builds multi-file features, integrations, and tool-heavy work natively.
   - Before declaring a non-trivial change done, run a read-only `claude-ask --model opus --effort medium` (or `fable` on major architecture) audit on `git diff` to catch edge cases, regressions, half-migrated names, and AI-slop tells—then apply valid fixes in `agy`.
3. **Direct `/claude <task>` (Pass-Through):**
   - Do **not** pre-read files or summarise the repo in Gemini first.
   - Pass `--add-dir <path>` when a directory is named, plus `--edit` only if the user asks to create/modify files.
   - Skip the usual `Check before posting/using` boilerplate unless there is a real blocker or error.

## Usage

```bash
~/.gemini/skills/claude/scripts/claude-ask \
  --model opus --effort high \
  [--edit] [--mcp] \
  --task "<short plain-English task>" \
  --add-dir /path/to/repo <<'EOF'
<task or prompt>
EOF
```

- **Waiting notice:** Right before calling `claude-ask` (and if it runs in the background), always output one crisp line in chat: `Waiting for Claude to <short task>…` (no emoji) and pass `--task "<short task>"` so the bottom status bar renders the full `Waiting for Claude to <short task>…` text in Anthropic orange (`#D77757`).

- **Sessions:** Scoped per working directory—a new chat in the same folder keeps Claude's context, while any different folder starts a fresh session. Pass `--new` to reset within the same folder.
- **Safety:** Default is read-only (`plan`, `Read,Glob,Grep`). `--edit` enables `acceptEdits` (`Read,Glob,Grep,Edit,Write`, no headless `Bash`—Gemini runs all shell commands, builds, and tests). `--mcp` enables Claude's configured MCP servers (e.g. Paper, Mobbin, Shaders) plus `Skill`/`ToolSearch`.
- **Errors:** If `claude-ask` exits non-zero, surface the error verbatim.

## Clean Attribution

`agy` renders chat replies as Markdown (not raw ANSI), so individual chat lines cannot be tinted orange—only `statusline.sh` renders true Anthropic orange (`#D77757`) for the full `Waiting for Claude to <task>…` text while waiting. Inside chat replies, present Claude's output as a clean blockquote with no emoji:

```markdown
> **Claude · opus-5.5** *(high · edit)*
>
> <Claude's response>
```
