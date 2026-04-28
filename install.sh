#!/usr/bin/env bash
# One-shot installer for the LinkedIn Automation Claude Code skill.
# - Symlinks this directory into ~/.claude/skills/linkedin-automation
# - Registers the Rube MCP server (https://rube.app/mcp) at user scope
#
# Re-runnable: existing symlink / MCP entry are detected and left alone.

set -euo pipefail

SKILL_NAME="linkedin-automation"
SKILL_SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_DEST="$HOME/.claude/skills/$SKILL_NAME"
MCP_NAME="rube"
MCP_URL="https://rube.app/mcp"

bold()  { printf "\033[1m%s\033[0m\n" "$*"; }
ok()    { printf "  \033[32m✓\033[0m %s\n" "$*"; }
warn()  { printf "  \033[33m!\033[0m %s\n" "$*"; }
err()   { printf "  \033[31m✗\033[0m %s\n" "$*" >&2; }

bold "LinkedIn Automation — Claude Code skill installer"

# 1. Sanity check: claude CLI present
if ! command -v claude >/dev/null 2>&1; then
  err "'claude' CLI not found on PATH. Install Claude Code first: https://claude.com/claude-code"
  exit 1
fi
ok "Claude Code CLI detected"

# 2. Ensure skills dir exists
mkdir -p "$HOME/.claude/skills"

# 3. Symlink the skill
if [ -L "$SKILL_DEST" ]; then
  current_target="$(readlink "$SKILL_DEST")"
  if [ "$current_target" = "$SKILL_SRC" ]; then
    ok "Skill already linked at $SKILL_DEST"
  else
    warn "Skill symlink points elsewhere ($current_target). Updating to $SKILL_SRC"
    rm "$SKILL_DEST"
    ln -s "$SKILL_SRC" "$SKILL_DEST"
    ok "Skill linked: $SKILL_DEST -> $SKILL_SRC"
  fi
elif [ -e "$SKILL_DEST" ]; then
  err "$SKILL_DEST exists and is not a symlink. Move it aside and re-run."
  exit 1
else
  ln -s "$SKILL_SRC" "$SKILL_DEST"
  ok "Skill linked: $SKILL_DEST -> $SKILL_SRC"
fi

# 4. Register Rube MCP at user scope
if claude mcp list 2>/dev/null | grep -q "^${MCP_NAME}:"; then
  ok "Rube MCP server already registered"
else
  if claude mcp add --scope user --transport http "$MCP_NAME" "$MCP_URL" >/dev/null 2>&1; then
    ok "Rube MCP server added (user scope) -> $MCP_URL"
  else
    err "Failed to add Rube MCP. Run manually: claude mcp add --scope user --transport http $MCP_NAME $MCP_URL"
    exit 1
  fi
fi

echo
bold "Done."
cat <<EOF

Next steps:
  1. Open Claude Code in any project.
  2. Ask something like: "Post on LinkedIn: shipped a new feature today!"
  3. The first call will return a OAuth link — sign in to LinkedIn once
     and your connection becomes ACTIVE.

To uninstall:
  rm "$SKILL_DEST"
  claude mcp remove $MCP_NAME --scope user
EOF
