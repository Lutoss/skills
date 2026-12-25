# Codex Skill Pack

9 skills for OpenAI Codex (CLI, IDE extension, app).

**Installation:** Copy the skill folders **flat** into `$HOME/.agents/skills/` (global) or `<repo>/.agents/skills/` (project-level). Or use `../install.sh codex` / `..\install.ps1 codex`. Invoke via `$skill-name`, `/skills`, or implicitly via the skill description. Codex picks up changes automatically; otherwise restart Codex.

**Skills:** `agent-evals`, `ask-claude`, `implement-issues`, `improve-project-structure`, `loop-creator`, `project-review`, `review-loop`, `verify-before-done`, `youtube-transcript`.

**Pack-specific notes:**

- Skill cross-references use `$name` syntax; `agent-evals`, `ask-claude` and `review-loop` carry an `agents/openai.yaml` with display name and default prompt.
- `review-loop` gets its second opinion from **Claude Code** (`claude -p --model opus --effort max`, see `review-loop/references/claude-protocol.md` and `scripts/invoke-claude-review.ps1`).
- `agent-evals` and `ask-claude` exist only in this pack: `ask-claude` wraps the Claude CLI from the Codex side, `agent-evals` keeps the local evaluation store that `ask-claude` writes to.
- `youtube-transcript` needs Python 3 plus `ffmpeg` on PATH for the optional frame cards; `yt-dlp` and Pillow are auto-installed by the bundled scripts. Run its scripts with network approval — the sandbox blocks network by default.
- Several steps hand off by name to skills from [mattpocock/skills](https://github.com/mattpocock/skills) (`$code-review`, `$tdd`, `$handoff`, ...) and expect them to be installed — install that pack separately for the full flow (details in the root README).
