#!/usr/bin/env bash
# lucid installer. Links the skills into every agent harness it finds.
#
#   curl -fsSL https://amit-mainemer.github.io/lucid/install.sh | bash
#   ./install.sh [all|claude|opencode|agents|cursor|gemini|copilot] [--project <dir>]
#
# "agents" is the shared ~/.agents/skills folder read by Codex, Cursor, Gemini CLI,
# GitHub Copilot, Amp and other harnesses that follow the Agent Skills standard.
set -euo pipefail

REPO="https://github.com/amit-mainemer/lucid.git"
LUCID_HOME="${LUCID_HOME:-$HOME/.lucid}"
TARGET="all"
PROJECT=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --project) PROJECT="$(cd "${2:?project dir required}" && pwd)"; shift 2 ;;
    -h|--help) sed -n '2,8p' "$0"; exit 0 ;;
    *) TARGET="$1"; shift ;;
  esac
done

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || echo "")"
if [[ -n "$script_dir" && -d "$script_dir/skills/debugger" ]]; then
  HUB="$script_dir"
else
  if [[ -d "$LUCID_HOME/.git" ]]; then
    echo "Updating lucid in $LUCID_HOME"
    git -C "$LUCID_HOME" pull --quiet --ff-only
  else
    echo "Cloning lucid into $LUCID_HOME"
    git clone --quiet --depth 1 "$REPO" "$LUCID_HOME"
  fi
  HUB="$LUCID_HOME"
fi

link_dir() {
  local src="$1" dest="$2"
  [[ -d "$src" ]] || return 0
  mkdir -p "$dest"
  for item in "$src"/*; do
    ln -sfn "$item" "$dest/$(basename "$item")"
  done
  echo "  $(ls "$src" | wc -l | tr -d ' ') linked into $dest"
}

base() { if [[ -n "$PROJECT" ]]; then echo "$PROJECT/$1"; else echo "$HOME/$2"; fi; }
present() { [[ -n "$PROJECT" || -d "$HOME/$1" ]]; }

install_claude() {
  echo "Claude Code"
  link_dir "$HUB/skills" "$(base .claude/skills .claude/skills)"
  link_dir "$HUB/agents" "$(base .claude/agents .claude/agents)"
}
install_opencode() {
  echo "OpenCode"
  link_dir "$HUB/skills" "$(base .opencode/skills .config/opencode/skills)"
  link_dir "$HUB/.opencode/agents" "$(base .opencode/agents .config/opencode/agents)"
  link_dir "$HUB/.opencode/commands" "$(base .opencode/commands .config/opencode/commands)"
}
install_agents() { echo "Shared .agents (Codex, Cursor, Gemini CLI, Copilot, Amp)"; link_dir "$HUB/skills" "$(base .agents/skills .agents/skills)"; }
install_cursor() { echo "Cursor"; link_dir "$HUB/skills" "$(base .cursor/skills .cursor/skills)"; }
install_gemini() { echo "Gemini CLI"; link_dir "$HUB/skills" "$(base .gemini/skills .gemini/skills)"; }
install_copilot() { echo "GitHub Copilot"; link_dir "$HUB/skills" "$(base .github/skills .copilot/skills)"; }

case "$TARGET" in
  all)
    present .claude && install_claude
    present .config/opencode && install_opencode
    install_agents
    present .cursor && install_cursor
    present .gemini && install_gemini
    present .copilot && install_copilot
    ;;
  claude|opencode|agents|cursor|gemini|copilot) "install_$TARGET" ;;
  *) echo "Unknown target: $TARGET"; sed -n '2,8p' "$0"; exit 1 ;;
esac

echo "Done. Restart your agent to load the skills."
