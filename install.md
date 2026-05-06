# DevForge Installation Guide

## How Claude Code Plugins Work

Claude Code loads configuration from these locations at your **project root**:

```
your-project/                  ← Project root
├── CLAUDE.md                  ← Auto-loaded instructions (MUST be at root)
├── .claude/
│   ├── agents/                ← Agent definitions
│   ├── commands/              ← Slash commands (/feature, /fix, etc.)
│   ├── settings.json          ← Permissions and env vars
│   └── settings.local.json    ← Local overrides (gitignored)
├── .devforge/                 ← Runtime state (gitignored)
└── devforge/                  ← Framework knowledge, skills, memory (versioned)
```

Claude Code **only** looks for `.claude/` and `CLAUDE.md` at the project root. The `devforge/` subdirectory holds knowledge, skills, memory, rules, and templates that agents reference.

---

## Installation Methods

### Method 1: Shell Script (Recommended)

Copy and run this in your project root:

```bash
# Option A: Clone from git (when published)
# git clone https://github.com/your-org/devforge.git /tmp/devforge-install
# bash /tmp/devforge-install/install.sh

# Option B: From local copy
bash /path/to/devforge/install.sh
```

### Method 2: Manual Installation

From your project root:

```bash
# 1. Copy the .claude directory (agents, commands, settings)
cp -r /path/to/devforge/.claude .claude/

# 2. Copy the devforge framework directory
cp -r /path/to/devforge/devforge-core devforge/
# (or if framework IS the source: copy knowledge/, skills/, rules/, templates/, memory/)
mkdir -p devforge
cp -r /path/to/devforge/knowledge devforge/
cp -r /path/to/devforge/skills devforge/
cp -r /path/to/devforge/rules devforge/
cp -r /path/to/devforge/templates devforge/
cp -r /path/to/devforge/memory devforge/

# 3. Copy CLAUDE.md to project root
cp /path/to/devforge/CLAUDE.md CLAUDE.md

# 4. Add runtime directory to .gitignore
echo ".devforge/" >> .gitignore

# 5. Copy hooks (optional — for session-start banner)
mkdir -p hooks
cp /path/to/devforge/hooks/session-start hooks/session-start
chmod +x hooks/session-start
```

### Method 3: npm package (for Node.js projects)

```bash
# When published to npm:
npx devforge-init

# This runs the install script automatically
```

---

## Post-Installation

After installing, start a Claude Code session in your project:

```bash
claude
```

Then run:
```
/init
```

This will:
1. Auto-detect your stack (Next.js, FastAPI, Go, etc.)
2. Initialize `devforge/memory/capabilities/stack.md`
3. Create ADR-001 with your initial stack decisions
4. Report project health baseline

---

## File Ownership

| Path | Versioned in Git? | Who writes? |
|------|-------------------|-------------|
| `.claude/agents/*.md` | Yes | You (customize agents) |
| `.claude/commands/*.md` | Yes | You (customize commands) |
| `.claude/settings.json` | Yes | You (permissions) |
| `.claude/settings.local.json` | No (.gitignore) | You (local overrides) |
| `CLAUDE.md` | Yes | You + DevForge |
| `devforge/knowledge/` | Yes | Framework (reference, rarely changes) |
| `devforge/skills/` | Yes | Framework (skill protocols) |
| `devforge/rules/` | Yes | You (project-specific rules) |
| `devforge/templates/` | Yes | Framework (output templates) |
| `devforge/memory/` | Yes | Agents (ADRs, lessons, patterns, tech-debt) |
| `.devforge/` | No (.gitignore) | Agents (session state, cache) |

---

## Updating DevForge

To update the framework without losing your memory and customizations:

```bash
# Only update framework files (knowledge, skills, templates)
# DO NOT overwrite: memory/, rules/ (may have project customizations), .claude/ (may be customized)

cp -r /path/to/devforge-new/knowledge devforge/knowledge
cp -r /path/to/devforge-new/skills devforge/skills
cp -r /path/to/devforge-new/templates devforge/templates
```

Your `devforge/memory/` is preserved — that's your project's institutional knowledge.

---

## Uninstalling

```bash
rm -rf .claude/agents .claude/commands .claude/settings.json
rm -rf devforge/
rm -rf .devforge/
rm CLAUDE.md  # or restore your original CLAUDE.md
```
