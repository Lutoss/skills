# Changes

What changed for people who install the packs, newest first. The current
contents are listed in [README.md](README.md).

## 2026-12-25 — Cleanup as a companion pack

- **`agent-orchestration` removed from both packs.** It relied on specific
  model defaults and a local scoreboard and did not travel well. A copy you
  already installed stays where it is: the installers never remove skills.
  The last version is in the Git history (commit `55709d1`).
- **Installers** (`install.sh`, `install.ps1`): a folder without a `SKILL.md`
  is no longer installed as a skill. This matters after an update that
  removes a skill and leaves an untracked file behind in its folder.
- **`implement-issues`, `loop-creator`:** refer to `to-tickets`, the successor
  of `to-issues` in mattpocock/skills, and `loop-creator` to
  `writing-for-agents` (formerly `writing-great-skills`). `implement-issues`
  now documents the issue format its scripts read; the current `to-tickets`
  local template uses a different shape and has to be rewritten into it.
- **`ask-claude`, `agent-evals`** (Codex pack): the cold-start default for a
  Claude second opinion is the `fable` model alias instead of `opus`. If your
  Claude Code version does not know that alias, pass `--model opus`.
  `agent-evals` documents how to register a run without hooks.
- **README:** states what the pack is and its current state; the structure
  tree uses the repository name; counts are 7 (Claude) and 9 (Codex). The
  README no longer says every skill works without mattpocock/skills: it
  names the steps that expect a skill from that pack.
- **CHANGES.md:** rewritten in English and reduced to user-facing changes.

## 2026-12-08 — Fixes from a repository review

- **Installers no longer overwrite without asking** (`install.sh`,
  `install.ps1`): a same-named skill at the destination is skipped and listed
  in the summary; it is replaced only with `--force` / `-Force`. A file or
  link with a skill's name is skipped as well. New: `-h` / `--help`, an error
  on too many arguments (`install.sh`), and `install.sh` is executable.
  Before, the default global install replaced same-named skills silently.
- **`implement-issues`** (`scripts/issue-utils.mjs`, both packs): an issue
  with `Implementation: needs-info` no longer enters the work wave; priority
  keywords match only at the start of a word ("requirements" is not `ui`).
  Regression test: `scripts/issue-utils.test.mjs` (`node --test`).
- **`youtube-transcript`** (`scripts/yt_transcript.py`,
  `scripts/yt_frames.py`): no longer installs yt-dlp and Pillow with
  `--break-system-packages`; if pip fails, the script points to `pipx` or a
  virtual environment.
- **`review-loop`** (Codex pack): `invoke-claude-review.ps1` stops with a
  clear message under Windows PowerShell 5.1 (it needs `pwsh`); the
  instructions call `pwsh -File`.

## Earlier

- **2026-07-27:** `youtube-transcript` added to both packs.
- **2026-07-18:** the packs contain only the author's own skills; the bundled
  copy of mattpocock/skills was removed (install it separately, see README)
  and skill folders moved directly below `claude/` and `codex/`.
- **2026-07-10:** `agent-evals` and `ask-claude` added to the Codex pack.
- **2026-07-03:** initial release.
