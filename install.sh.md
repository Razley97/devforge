# Install Script

Save this as `install.sh` at the root of the devforge distribution and run with `bash install.sh` from your target project root.

```bash
#!/bin/bash
set -e

# ============================================================
# DevForge Framework Installer v1.0.0
# Multi-Agent Web Development System for Claude Code
# ============================================================

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Determine script location (where devforge source lives)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Target is current working directory
TARGET_DIR="$(pwd)"

echo ""
echo -e "${BLUE}============================================================${NC}"
echo -e "${BLUE}  DevForge Framework v1.0.0 — Installer${NC}"
echo -e "${BLUE}  Multi-Agent Web Development System for Claude Code${NC}"
echo -e "${BLUE}============================================================${NC}"
echo ""
echo -e "  Source:  ${SCRIPT_DIR}"
echo -e "  Target:  ${TARGET_DIR}"
echo ""

# Safety check: don't install into the devforge source directory itself
if [ "$SCRIPT_DIR" = "$TARGET_DIR" ]; then
  echo -e "${RED}ERROR: Cannot install DevForge into its own source directory.${NC}"
  echo "Run this script from your project root:"
  echo "  cd /path/to/your-project && bash /path/to/devforge/install.sh"
  exit 1
fi

# Check if already installed
if [ -d "$TARGET_DIR/devforge/skills" ] && [ -f "$TARGET_DIR/CLAUDE.md" ]; then
  echo -e "${YELLOW}DevForge appears to be already installed in this project.${NC}"
  read -p "Reinstall? This will overwrite framework files but preserve memory/. (y/N) " -n 1 -r
  echo
  if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Installation cancelled."
    exit 0
  fi
fi

echo -e "${GREEN}Installing DevForge...${NC}"
echo ""

# ============================================================
# Step 1: Copy .claude/ directory (agents, commands, settings)
# ============================================================
echo -e "  [1/6] Setting up .claude/ (agents, commands, settings)..."

mkdir -p "$TARGET_DIR/.claude/agents"
mkdir -p "$TARGET_DIR/.claude/commands"

# Copy agents
cp "$SCRIPT_DIR/.claude/agents/"*.md "$TARGET_DIR/.claude/agents/"

# Copy commands
cp "$SCRIPT_DIR/.claude/commands/"*.md "$TARGET_DIR/.claude/commands/"

# Copy settings (don't overwrite if exists — user may have customized)
if [ ! -f "$TARGET_DIR/.claude/settings.json" ]; then
  cp "$SCRIPT_DIR/.claude/settings.json" "$TARGET_DIR/.claude/settings.json"
  echo "    Created .claude/settings.json"
else
  echo "    .claude/settings.json already exists — skipped (preserving your customizations)"
fi

echo -e "    ${GREEN}✓${NC} 8 agents, 10 commands installed"

# ============================================================
# Step 2: Copy CLAUDE.md to project root
# ============================================================
echo -e "  [2/6] Setting up CLAUDE.md..."

if [ -f "$TARGET_DIR/CLAUDE.md" ]; then
  # Backup existing CLAUDE.md
  cp "$TARGET_DIR/CLAUDE.md" "$TARGET_DIR/CLAUDE.md.backup"
  echo "    Existing CLAUDE.md backed up to CLAUDE.md.backup"
fi

cp "$SCRIPT_DIR/CLAUDE.md" "$TARGET_DIR/CLAUDE.md"
echo -e "    ${GREEN}✓${NC} CLAUDE.md installed at project root"

# ============================================================
# Step 3: Copy devforge/ framework directory
# ============================================================
echo -e "  [3/6] Setting up devforge/ (knowledge, skills, rules, templates)..."

mkdir -p "$TARGET_DIR/devforge"

# Always overwrite these (framework files, not user data)
cp -r "$SCRIPT_DIR/knowledge" "$TARGET_DIR/devforge/"
cp -r "$SCRIPT_DIR/skills" "$TARGET_DIR/devforge/"
cp -r "$SCRIPT_DIR/templates" "$TARGET_DIR/devforge/"

# Rules: copy only if not present (user may have customized)
if [ ! -d "$TARGET_DIR/devforge/rules" ]; then
  cp -r "$SCRIPT_DIR/rules" "$TARGET_DIR/devforge/"
  echo "    Created devforge/rules/"
else
  echo "    devforge/rules/ already exists — skipped (preserving your customizations)"
fi

echo -e "    ${GREEN}✓${NC} knowledge (7), skills (11), templates (6), rules (8)"

# ============================================================
# Step 4: Initialize memory structure (don't overwrite existing)
# ============================================================
echo -e "  [4/6] Initializing devforge/memory/..."

mkdir -p "$TARGET_DIR/devforge/memory/decisions"
mkdir -p "$TARGET_DIR/devforge/memory/lessons/technical"
mkdir -p "$TARGET_DIR/devforge/memory/lessons/process"
mkdir -p "$TARGET_DIR/devforge/memory/lessons/performance"
mkdir -p "$TARGET_DIR/devforge/memory/patterns"
mkdir -p "$TARGET_DIR/devforge/memory/tech-debt"
mkdir -p "$TARGET_DIR/devforge/memory/capabilities"

echo -e "    ${GREEN}✓${NC} Memory structure initialized (preserves existing content)"

# ============================================================
# Step 5: Set up .devforge/ (runtime, gitignored)
# ============================================================
echo -e "  [5/6] Setting up .devforge/ (runtime state)..."

mkdir -p "$TARGET_DIR/.devforge/sessions"
mkdir -p "$TARGET_DIR/.devforge/cache"

echo -e "    ${GREEN}✓${NC} Runtime directory created"

# ============================================================
# Step 6: Update .gitignore
# ============================================================
echo -e "  [6/6] Updating .gitignore..."

GITIGNORE="$TARGET_DIR/.gitignore"

add_to_gitignore() {
  local pattern="$1"
  if [ -f "$GITIGNORE" ]; then
    if ! grep -qxF "$pattern" "$GITIGNORE"; then
      echo "$pattern" >> "$GITIGNORE"
      echo "    Added '$pattern' to .gitignore"
    fi
  else
    echo "$pattern" > "$GITIGNORE"
    echo "    Created .gitignore with '$pattern'"
  fi
}

add_to_gitignore ".devforge/"
add_to_gitignore ".claude/settings.local.json"

echo -e "    ${GREEN}✓${NC} .gitignore updated"

# ============================================================
# Done!
# ============================================================
echo ""
echo -e "${GREEN}============================================================${NC}"
echo -e "${GREEN}  DevForge installed successfully!${NC}"
echo -e "${GREEN}============================================================${NC}"
echo ""
echo "  Installed to: $TARGET_DIR"
echo ""
echo "  Files created:"
echo "    .claude/agents/       — 8 specialized agents"
echo "    .claude/commands/     — 10 slash commands"
echo "    .claude/settings.json — Permissions"
echo "    CLAUDE.md             — Master instructions"
echo "    devforge/knowledge/   — 7 reference guides"
echo "    devforge/skills/      — 11 skill protocols"
echo "    devforge/rules/       — 8 guardrails"
echo "    devforge/templates/   — 6 output templates"
echo "    devforge/memory/      — Persistent knowledge (empty)"
echo "    .devforge/            — Runtime state (gitignored)"
echo ""
echo -e "  ${BLUE}Next steps:${NC}"
echo "    1. Open a Claude Code session:  claude"
echo "    2. Run:  /init"
echo "    3. Start building:  /feature my-first-feature"
echo ""
echo -e "  ${YELLOW}Note:${NC} If you had an existing CLAUDE.md, it was backed up"
echo "  to CLAUDE.md.backup. You can merge its content into the new one."
echo ""
```
