## Model Routing (Multi-Model Claude + Gemini)
- Both Gemini 4 and Claude 5.5 have 1M context—route by **strength**, not context window:
  - **Gemini (native `agy`):** Multi-file engineering, repo-wide searches, MCP/browser work, builds/tests, and visual verification (screenshots).
  - **Claude `fable` (auto-fallback `opus`):** High-ambiguity planning, open-ended product/creative direction, and major architecture trade-offs.
  - **Claude `opus` (`--edit` for builds, read-only for audits):** Creative/UI/copy builds, surgical refactors, hard debugging, and adversarial review of non-trivial Gemini diffs before finishing.
  - **Claude `sonnet`:** Fast source-grounded summaries, focused reviews, and quick copy tweaks.
- **Cross-model quality loop:** When Claude builds (`--edit`, no headless `Bash`, no concurrent Gemini edits), Gemini runs tests and visually verifies screenshots, sending defects back via `--resume` to polish. When Gemini builds something non-trivial, run a read-only Claude audit on the diff first.
- **Direct `/claude <task>`:** Pass straight through to `claude-ask` with `--add-dir` (and `--edit` only for build/edit tasks)—no Gemini pre-reading.
- **Attribution & waiting notice:** Right before calling `claude-ask`, output one plain line `Waiting for Claude to <short task>…` (no emoji) and pass `--task "<short task>"` so the bottom status bar displays the full line in orange while waiting. Wrap Claude's replies in a clean blockquote headed `> **Claude · <model>** *(effort · mode)*`.
