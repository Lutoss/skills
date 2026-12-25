#!/usr/bin/env bash
# Install a skill pack (claude or codex) globally or into a project.
set -eu

usage() {
  cat <<'EOF'
Usage: install.sh <pack> [scope] [target-dir] [--force]

  pack        claude | codex
  scope       global (default) | project
  target-dir  project scope only: target directory (default: current dir)
  --force     replace skills that already exist at the destination
              (default: skip them and keep your version)

Destinations:
  claude global    $HOME/.claude/skills
  claude project   <target-dir>/.claude/skills
  codex  global    $HOME/.agents/skills
  codex  project   <target-dir>/.agents/skills

Examples:
  ./install.sh claude project /path/to/repo
  ./install.sh claude
  ./install.sh codex --force
EOF
}

FORCE=0
P1=""; P2=""; P3=""
COUNT=0
for arg in "$@"; do
  case "$arg" in
    -h|--help) usage; exit 0 ;;
    --force) FORCE=1 ;;
    *)
      COUNT=$((COUNT + 1))
      case "$COUNT" in
        1) P1="$arg" ;;
        2) P2="$arg" ;;
        3) P3="$arg" ;;
        *) echo "Error: too many arguments." >&2; usage >&2; exit 1 ;;
      esac
      ;;
  esac
done

REPO_DIR=$(cd "$(dirname "$0")" && pwd)
PACK="$P1"
SCOPE="${P2:-global}"
TARGET="${P3:-.}"

case "$PACK" in
  claude) SUBDIR=".claude/skills" ;;
  codex)  SUBDIR=".agents/skills" ;;
  *)
    echo "Error: pack must be 'claude' or 'codex'." >&2
    echo "" >&2
    usage >&2
    exit 1
    ;;
esac

case "$SCOPE" in
  global)
    DEST="$HOME/$SUBDIR"
    ;;
  project)
    if [ ! -d "$TARGET" ]; then
      echo "Error: target directory '$TARGET' does not exist." >&2
      exit 1
    fi
    DEST="$(cd "$TARGET" && pwd)/$SUBDIR"
    ;;
  *)
    echo "Error: scope must be 'global' or 'project'." >&2
    echo "" >&2
    usage >&2
    exit 1
    ;;
esac

mkdir -p "$DEST"

installed=0
replaced=0
names=""
skipped=""

PACK_DIR="$REPO_DIR/$PACK"
for skill in "$PACK_DIR"/*; do
  [ -d "$skill" ] || continue   # skip loose files (README, ...)
  [ -f "$skill/SKILL.md" ] || continue   # not a skill (e.g. a leftover folder)
  name=$(basename "$skill")
  if [ -e "$DEST/$name" ] || [ -L "$DEST/$name" ]; then   # folder, file or link
    if [ "$FORCE" -ne 1 ]; then
      echo "Skipping existing skill: $name"
      skipped="$skipped $name"
      continue
    fi
    echo "Replacing existing skill: $name"
    rm -rf "$DEST/${name:?}"
    replaced=$((replaced + 1))
  fi
  cp -R "$skill" "$DEST/"
  names="$names $name"
  installed=$((installed + 1))
done

nskipped=$(echo $skipped | wc -w | tr -d ' ')
echo ""
echo "Installed $installed skill(s) to $DEST ($replaced replaced, $nskipped skipped):"
for n in $names; do
  echo "  - $n"
done
if [ -n "$skipped" ]; then
  echo ""
  echo "Skipped because they already exist (your versions were kept):$skipped"
  echo "Run again with --force to replace them with the pack versions."
fi
echo ""
echo "Optional companion: the skills reference mattpocock/skills (code-review, tdd, handoff, ...)."
echo "Install them separately from https://github.com/mattpocock/skills for the full flow."
