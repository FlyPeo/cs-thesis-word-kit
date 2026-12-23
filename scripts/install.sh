#!/usr/bin/env bash
set -euo pipefail

PLUGIN_NAME="cs-thesis-word-kit"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

usage() {
  cat <<'EOF'
Usage: ./scripts/install.sh [OPTIONS]

Install cs-thesis-word-kit into one or more AI coding agent environments:
  --antigravity        Install as a global Antigravity plugin (~/.gemini/config/plugins/cs-thesis-word-kit)
  --claude             Install skills into Claude Code global skills (~/.claude/skills/)
  --codex              Install skills into Codex global skills (~/.codex/skills/)
  --workspace <DIR>    Install as a project-local plugin (<DIR>/.agents/plugins/cs-thesis-word-kit)
  --all                Install to Antigravity + Claude Code + Codex globally
  --copy               Copy files instead of symlinking (useful on Windows/WSL or isolated snapshots)
  --uninstall          Remove global symlinks/copies installed by this script
  -h, --help           Show this help message

Examples:
  ./scripts/install.sh --all
  ./scripts/install.sh --antigravity
  ./scripts/install.sh --workspace /path/to/your/Paper
EOF
}

DO_AGY=0
DO_CLAUDE=0
DO_CODEX=0
DO_UNINSTALL=0
USE_COPY=0
WORKSPACE_DIR=""

if [ $# -eq 0 ]; then
  usage
  exit 1
fi

while [ $# -gt 0 ]; do
  case "$1" in
    --antigravity) DO_AGY=1 ;;
    --claude)      DO_CLAUDE=1 ;;
    --codex)       DO_CODEX=1 ;;
    --all)         DO_AGY=1; DO_CLAUDE=1; DO_CODEX=1 ;;
    --copy)        USE_COPY=1 ;;
    --uninstall)   DO_UNINSTALL=1 ;;
    --workspace)
      shift
      WORKSPACE_DIR="${1:-}"
      [ -n "$WORKSPACE_DIR" ] || { echo "Error: --workspace requires a directory path" >&2; exit 1; }
      ;;
    -h|--help)     usage; exit 0 ;;
    *)             echo "Unknown option: $1" >&2; usage; exit 1 ;;
  esac
  shift
done

link_or_copy() {
  local src="$1"
  local dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ -L "$dst" ] || [ -e "$dst" ]; then
    rm -rf "$dst"
  fi
  if [ "$USE_COPY" -eq 1 ]; then
    cp -R "$src" "$dst"
    echo "  [copied]  $dst"
  else
    ln -s "$src" "$dst"
    echo "  [linked]  $dst -> $src"
  fi
}

install_plugin_dir() {
  local target_plugins_dir="$1"
  local dst="${target_plugins_dir}/${PLUGIN_NAME}"
  echo "Installing full plugin bundle to: ${dst}"
  link_or_copy "$PLUGIN_ROOT" "$dst"
}

install_skills_flat() {
  local target_skills_dir="$1"
  echo "Installing bundled skills into: ${target_skills_dir}"
  mkdir -p "$target_skills_dir"
  for skill_dir in "${PLUGIN_ROOT}/skills"/*; do
    [ -d "$skill_dir" ] || continue
    local sname
    sname="$(basename "$skill_dir")"
    link_or_copy "$skill_dir" "${target_skills_dir}/${sname}"
  done
}

if [ "$DO_UNINSTALL" -eq 1 ]; then
  echo "Uninstalling ${PLUGIN_NAME} from global locations..."
  rm -rf "${HOME}/.gemini/config/plugins/${PLUGIN_NAME}"
  for skill_dir in "${PLUGIN_ROOT}/skills"/*; do
    [ -d "$skill_dir" ] || continue
    sname="$(basename "$skill_dir")"
    rm -rf "${HOME}/.claude/skills/${sname}" "${HOME}/.codex/skills/${sname}"
  done
  if [ -n "$WORKSPACE_DIR" ]; then
    rm -rf "${WORKSPACE_DIR}/.agents/plugins/${PLUGIN_NAME}"
  fi
  echo "Done."
  exit 0
fi

if [ "$DO_AGY" -eq 1 ]; then
  install_plugin_dir "${HOME}/.gemini/config/plugins"
fi

if [ "$DO_CLAUDE" -eq 1 ]; then
  install_skills_flat "${HOME}/.claude/skills"
  echo "  Tip: In Claude Code CLI you can also run:"
  echo "       /plugin marketplace add FlyPeo/${PLUGIN_NAME}"
  echo "       /plugin install ${PLUGIN_NAME}"
fi

if [ "$DO_CODEX" -eq 1 ]; then
  install_skills_flat "${HOME}/.codex/skills"
fi

if [ -n "$WORKSPACE_DIR" ]; then
  install_plugin_dir "${WORKSPACE_DIR}/.agents/plugins"
fi

echo ""
echo "Installation complete! Restart your agent session (or start a new chat) to discover all 8 skills."
