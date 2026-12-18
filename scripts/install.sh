#!/usr/bin/env bash
# Install the Arabic Content Master skill for OpenAI Codex or Claude Code
# (macOS and Linux; also works in Git Bash on Windows).
#
#   scripts/install.sh [--agent codex|claude] [--scope user|project]
#                      [--project-dir DIR] [--ref BRANCH_OR_TAG] [--force]
#
# Defaults: --agent codex --scope user.
#   codex  + user    -> ~/.agents/skills/arabic-content-master
#   codex  + project -> DIR/.agents/skills/arabic-content-master
#   claude + user    -> ~/.claude/skills/arabic-content-master
#   claude + project -> DIR/.claude/skills/arabic-content-master
#
# Run it from a clone of the repository, or pipe it from GitHub (it then
# clones the repository with git into a temporary folder). It never replaces
# an installed copy that differs from the new one unless you pass --force,
# and with --force it keeps the old folder as a timestamped backup.
set -euo pipefail

NAME="arabic-content-master"
REPO_URL="${ARABIC_CONTENT_MASTER_REPO:-https://github.com/mmouahidi/arabic-content-master.git}"  # override for forks
AGENT="codex" SCOPE="user" PROJECT_DIR="$PWD" REF="" FORCE=0

die() { echo "error: $*" >&2; exit 1; }
usage() { sed -n '2,17p' "${BASH_SOURCE[0]:-/dev/null}" 2>/dev/null | sed 's/^# \{0,1\}//'; exit "${1:-0}"; }

while [ $# -gt 0 ]; do
  case "$1" in
    --agent) AGENT="${2:-}"; shift 2 ;;
    --scope) SCOPE="${2:-}"; shift 2 ;;
    --project-dir) PROJECT_DIR="${2:-}"; shift 2 ;;
    --ref) REF="${2:-}"; shift 2 ;;
    --force) FORCE=1; shift ;;
    -h|--help) usage 0 ;;
    *) die "unknown option '$1' (see --help)" ;;
  esac
done

case "$AGENT" in codex) DOT=".agents" ;; claude) DOT=".claude" ;; *) die "--agent must be codex or claude" ;; esac
case "$SCOPE" in
  user) BASE="$HOME" ;;
  project) [ -d "$PROJECT_DIR" ] || die "project directory not found: $PROJECT_DIR"; BASE="$(cd "$PROJECT_DIR" && pwd)" ;;
  *) die "--scope must be user or project" ;;
esac
TARGET="$BASE/$DOT/skills/$NAME"

# Source: the canonical skill next to this script, or a fresh clone.
SRC=""
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "$(dirname "${BASH_SOURCE[0]}")/../skills/$NAME/SKILL.md" ] && [ -z "$REF" ]; then
  SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/../skills/$NAME" && pwd)"
else
  command -v git >/dev/null 2>&1 || die "git is not installed. Install git (https://git-scm.com/downloads), or download the repository ZIP from $REPO_URL and run scripts/install.sh from the extracted folder."
  TMP="$(mktemp -d)"
  trap 'rm -rf "$TMP"' EXIT
  echo "Downloading $REPO_URL ${REF:+(ref $REF)}..."
  git clone --quiet --depth 1 ${REF:+--branch "$REF"} "$REPO_URL" "$TMP/repo" || die "git clone failed; check the network connection and the --ref value"
  SRC="$TMP/repo/skills/$NAME"
fi
[ -f "$SRC/SKILL.md" ] || die "skill source not found at $SRC"

echo "Installing the $NAME skill (SKILL.md, references/, examples/) for $AGENT ($SCOPE scope)"
echo "  from: $SRC"
echo "  to:   $TARGET"

if [ -e "$TARGET" ] || [ -L "$TARGET" ]; then
  if [ ! -L "$TARGET" ] && diff -rq "$SRC" "$TARGET" >/dev/null 2>&1; then
    echo "Already installed and identical. Nothing to do."
    exit 0
  fi
  if [ "$FORCE" -ne 1 ]; then
    die "$TARGET already exists and differs from this version (local edits, an older version, or a link).
Nothing was changed. Re-run with --force to replace it; the current folder will be kept as a backup."
  fi
  BACKUP="$BASE/$DOT/skill-backups/$NAME-$(date +%Y%m%d%H%M%S)"
  mkdir -p "$(dirname "$BACKUP")" || die "cannot create $(dirname "$BACKUP")"
  mv "$TARGET" "$BACKUP" || die "could not move $TARGET to $BACKUP"
  echo "Backed up the existing install to $BACKUP"
fi

mkdir -p "$(dirname "$TARGET")" || die "cannot create $(dirname "$TARGET")"
cp -R "$SRC" "$TARGET" || die "copy to $TARGET failed"
echo "Done. Restart $AGENT if the skill does not appear. Invoke it with $([ "$AGENT" = codex ] && echo '$' || echo '/')$NAME."
