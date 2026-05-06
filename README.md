# DevForge Framework v1.0.0

Multi-agent web development system for Claude Code. Transforms your AI assistant into a structured engineering team with specialized agents, quality gates, and persistent knowledge.

## How It Works

DevForge installs into your project root and Claude Code auto-loads it on every session:

```
your-project/
├── CLAUDE.md                  ← Auto-loaded by Claude Code (framework instructions)
├── .claude/
│   ├── agents/                ← 8 specialized agents
│   ├── commands/              ← 10 slash commands (/feature, /fix, etc.)
│   └── settings.json          ← Permissions
├── devforge/                  ← Framework core (versioned in git)
│   ├── knowledge/             ← Reference guides (stacks, patterns, security)
│   ├── skills/                ← Skill protocols (component-gen, api-gen, etc.)
│   ├── rules/                 ← Code guardrails
│   ├── templates/             ← Output templates (ADR, feature-spec, etc.)
│   └── memory/                ← Persistent project knowledge (ADRs, lessons, debt)
└── .devforge/                 ← Runtime state (gitignored)
```

## Installation

### Option 1: Install Script (Recommended)

```bash
# From your project root:
cd /path/to/your-project

# Run the installer (copy install.sh from the devforge distribution first)
bash /path/to/devforge/install.sh
```

The installer:
1. Copies `.claude/` (agents, commands, settings) to your project
2. Copies `CLAUDE.md` to your project root (backs up existing one)
3. Copies `devforge/` (knowledge, skills, rules, templates, memory)
4. Creates `.devforge/` runtime directory
5. Updates `.gitignore`

### Option 2: Manual Installation

```bash
cd /path/to/your-project

# 1. Copy Claude Code config
cp -r /path/to/devforge/.claude/ .claude/

# 2. Copy master instructions
cp /path/to/devforge/CLAUDE.md CLAUDE.md

# 3. Copy framework core
mkdir -p devforge
cp -r /path/to/devforge/knowledge devforge/
cp -r /path/to/devforge/skills devforge/
cp -r /path/to/devforge/rules devforge/
cp -r /path/to/devforge/templates devforge/
cp -r /path/to/devforge/memory devforge/

# 4. Create runtime directory
mkdir -p .devforge/sessions .devforge/cache

# 5. Update .gitignore
echo ".devforge/" >> .gitignore
echo ".claude/settings.local.json" >> .gitignore
```

### Option 3: Git Submodule

```bash
cd /path/to/your-project

# Add as submodule
git submodule add https://github.com/your-org/devforge.git devforge-src

# Run installer from submodule
bash devforge-src/install.sh
```

## Post-Installation

```bash
# Start Claude Code
claude

# Initialize DevForge (auto-detects your stack)
> /init

# Start building
> /feature user-authentication
```

## Commands

| Command | Description |
|---------|-------------|
| `/init` | Bootstrap DevForge in current project (auto-detect stack) |
| `/feature <name>` | Build a complete feature: design → implement → test → quality gate |
| `/fix <issue>` | Systematic bug fix: reproduce → root cause → fix → regression test |
| `/refactor <scope>` | Guided refactoring with behavior preservation and continuous verification |
| `/review <target>` | Multi-agent code review (architecture + security + quality) |
| `/test <scope>` | Generate and run tests (all, changed, file, function, coverage) |
| `/deploy <env>` | Deploy with pre-flight quality gate and post-deploy verification |
| `/audit <type>` | Audit: security, performance, a11y, architecture, or full |
| `/status` | Project health dashboard (tests, coverage, debt, dependencies) |
| `/doc <scope>` | Generate documentation (api, components, architecture, setup, changelog) |

## Agents

| Agent | Role | Model |
|-------|------|-------|
| `@conductor` | Orchestrates multi-agent workflows | Opus |
| `@architect` | System design, ADRs, patterns, RADAR decisions | Opus |
| `@frontend` | UI, components, a11y, animations, responsive | Sonnet |
| `@backend` | APIs, business logic, DB, auth, integrations | Sonnet |
| `@fullstack` | Quick end-to-end for simple features (<=5 files) | Sonnet |
| `@qa` | Testing, coverage, FORGE quality gate | Sonnet |
| `@devops` | CI/CD, Docker, deploy, monitoring | Sonnet |
| `@security` | OWASP, vulnerability scanning, threat modeling | Opus |

## Protocols

### FORGE — Code Quality Gate
```
F — Functionality    Does it work? Acceptance criteria met?
O — Organization     Clean structure? SRP? Naming? No duplication?
R — Resilience       Error handling? Input validation? No secrets? No injection?
G — Growth-ready     Tests? Interfaces? Extensible? Backward compatible?
E — Efficiency       No N+1? Pagination? Lazy loading? No memory leaks?
```

**Verdicts**: FORGED (all pass) → TEMPERED (warnings only) → RAW (any fail = blocked)

### RADAR — Structured Decisions
```
R — Read       Gather context from memory, code, docs
A — Analyze    Generate 2-3 alternatives with pros/cons/risk
D — Decide     Choose with explicit justification
A — Act        Implement incrementally with verification
R — Report     Document as ADR, update memory
```

## Supported Stacks

Auto-detected from project files:

- **Frontend**: React/Next.js, Vue/Nuxt, Svelte/SvelteKit, Astro, Angular
- **Backend**: Express, Fastify, NestJS, FastAPI, Django, Flask, Go/Gin, .NET
- **Fullstack**: Next.js (App Router), Nuxt 3, SvelteKit, Remix
- **Database**: PostgreSQL, MySQL, SQLite, MongoDB
- **ORM**: Prisma, Drizzle, TypeORM, SQLAlchemy, GORM, EF Core

## Updating

To update framework files without losing project memory:

```bash
# Only overwrite framework files (not memory or rules)
cp -r /path/to/devforge-new/knowledge devforge/knowledge
cp -r /path/to/devforge-new/skills devforge/skills
cp -r /path/to/devforge-new/templates devforge/templates
cp -r /path/to/devforge-new/.claude/agents .claude/agents
cp -r /path/to/devforge-new/.claude/commands .claude/commands
cp /path/to/devforge-new/CLAUDE.md CLAUDE.md
```

Your `devforge/memory/` is preserved — that's your project's institutional knowledge.

## Customization

- **Add project-specific rules**: Create files in `devforge/rules/<category>/`
- **Customize agents**: Edit `.claude/agents/<agent>.md`
- **Add slash commands**: Create files in `.claude/commands/<command>.md`
- **Adjust permissions**: Edit `.claude/settings.json`
- **Local overrides**: Create `.claude/settings.local.json` (gitignored)
