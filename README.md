# Lutoss Skills

Companion pack to the German course [KI verstehen und anwenden](https://lutoss.github.io/ki-verstehen-anwenden/): the author's own agent skills in the open [SKILL.md](https://agentskills.io) format, ready to install for Claude Code / Cowork and OpenAI Codex. State as of 2026-12-25: 7 skills in the Claude pack, 9 in the Codex pack. The skill texts are in English.

- **`claude/`** — 7 skills for Claude Code / Cowork
- **`codex/`** — 9 skills for OpenAI Codex (CLI, IDE extension, app)

## Skills

| Skill | claude | codex | Purpose |
|---|:-:|:-:|---|
| `verify-before-done` | ✓ | ✓ | No "done" report without fresh evidence from a check that could have failed — the single biggest quality lever for agent work. |
| `review-loop` | ✓ | ✓ | Iterative review loop with an external second opinion: the Claude pack asks the Codex CLI, the Codex pack asks Claude Code (inverted roles by design). |
| `implement-issues` | ✓ | ✓ | Works through ready issues in dependency waves, one worker per issue, with review handoff. |
| `loop-creator` | ✓ | ✓ | Designs new agent loops (steps, gates, output contract) from a goal description. |
| `project-review` | ✓ | ✓ | Two-axis review (project standards / original brief) for finished non-code deliverables — documents, presentations, spreadsheets, plans. |
| `improve-project-structure` | ✓ | ✓ | Scans a project folder for structural friction, presents reorganization proposals as a visual HTML report, and applies the chosen one. |
| `youtube-transcript` | ✓ | ✓ | Saves a YouTube video as a local transcript folder (metadata, description, chapters, top comments) plus optional contact-sheet frame cards with hybrid uniform + scene-change sampling, so an agent can "see" the video. |
| `agent-evals` | — | ✓ | Records verified native and external agent runs in a private SQLite store and recommends models by task after enough comparable evidence. |
| `ask-claude` | — | ✓ | Invokes a locally authenticated Claude Code CLI as a bounded read-only second-opinion agent and feeds the verified result into `agent-evals`. |

The Claude pack contains 7 skills. The Codex pack contains 9 skills.

## Repository structure

```text
skills/
├── claude/
│   ├── README.md
│   └── <skill>/SKILL.md
├── codex/
│   ├── README.md
│   └── <skill>/SKILL.md
├── install.sh
├── install.ps1
├── CHANGES.md
└── LICENSE
```

Skill directories live directly below their platform folder. There are no
author or origin grouping directories.

## Installation

Both installers take a platform (`claude` or `codex`) and an optional scope
(`global`, the default, or `project` with an optional target directory).
Trying the pack in one project first keeps your global setup untouched:

```sh
./install.sh claude project /path/to/repo
./install.sh codex project /path/to/repo
./install.sh claude            # global
./install.sh codex             # global
```

```powershell
.\install.ps1 claude project C:\path\to\repo
.\install.ps1 codex project C:\path\to\repo
.\install.ps1 claude           # global
.\install.ps1 codex            # global
```

A skill that already exists at the destination is **skipped**, so your own
version of a same-named skill stays as it is; the installer lists what it
skipped. Pass `--force` (`install.sh`) or `-Force` (`install.ps1`) to replace
existing skills with the pack versions. `-h` / `--help` (`-Help`) prints usage.
The installers only add or replace skills; they never remove one that a later
version of the pack no longer contains. A folder without a `SKILL.md` is not
treated as a skill.

### Manual install

Copy the skill folders from `<pack>/` into the destination so that it contains `skills/<skill-name>/SKILL.md` directly. Skip the loose `README.md`.

| Pack | Global | Project |
|---|---|---|
| claude | `~/.claude/skills/` | `<repo>/.claude/skills/` |
| codex | `$HOME/.agents/skills/` | `<repo>/.agents/skills/` |

## Companion: mattpocock/skills

Several skills hand off by name to skills from [mattpocock/skills](https://github.com/mattpocock/skills): `code-review`, `tdd`, `handoff`, `to-tickets`, `grilling`, `grill-with-docs`, `implement`, `diagnosing-bugs`, `codebase-design`, `improve-codebase-architecture` and `writing-for-agents`. This pack installs without them, but the steps that name such a skill expect it to be there: the routes in `review-loop` (`code-review`, `diagnosing-bugs`, `tdd`, `codebase-design`, `handoff`), the worker prompt of `implement-issues` (`tdd`) and the interview in `improve-project-structure` (`grilling`). Install mattpocock/skills separately alongside this pack for the full flow; without it, those steps have no skill to call and the agent has to do that work unaided.

## Why two packs?

The packs are deliberately maintained as two full copies rather than a single source with build tooling:

- **Different invocation mechanics.** Claude uses `/name` references and frontmatter keys like `disable-model-invocation`; Codex uses `$name` references and, for some skills, an `agents/openai.yaml` with display name and default prompt.
- **Inverted second opinions.** `review-loop` in the Claude pack consults the Codex CLI; in the Codex pack it consults Claude Code — including different protocols and scripts.
- **Pack-only skills.** `agent-evals` and `ask-claude` exist only on the Codex side.
- **No build step.** Each pack is directly copyable; the duplication cost (seven shared skills; apart from `review-loop`, most differences are platform-specific invocation instructions) is accepted in exchange for zero tooling.

## Tests

The bundled scripts come with tests; run them from the repository root:

```sh
node --test claude/implement-issues/scripts/issue-utils.test.mjs codex/implement-issues/scripts/issue-utils.test.mjs
python codex/agent-evals/scripts/test_agent_evals.py
```

## License

MIT — see [LICENSE](LICENSE).
