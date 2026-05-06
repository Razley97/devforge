# DevForge Framework v1.0.0

Multi-agent web development system for Claude Code. Transforms your AI assistant into a structured engineering team with specialized agents, quality gates, and persistent knowledge.

## What DevForge Does

Instead of one-shot prompts, DevForge gives you:

- **8 specialized agents** that collaborate (architect designs, frontend/backend implement, QA validates)
- **12 slash commands** for structured workflows (`/feature`, `/fix`, `/review`, `/audit`, etc.)
- **FORGE quality gate** — 5-dimension code assessment that blocks bad code from merging
- **RADAR decision protocol** — structured decision-making with ADR documentation
- **Persistent memory** — your project learns from decisions, lessons, and patterns across sessions
- **Multi-stack support** — auto-detects and adapts to Next.js, Nuxt, SvelteKit, FastAPI, Go, .NET, and more

## Project Structure

```
your-project/
├── CLAUDE.md                  <- Auto-loaded by Claude Code (framework brain)
├── .claude/
│   ├── agents/                <- 8 specialized agents
│   ├── commands/              <- 12 slash commands
│   └── settings.json          <- Permissions and security
├── devforge/                  <- Framework core (versioned in git)
│   ├── knowledge/             <- 10 reference guides
│   ├── skills/                <- 12 skill protocols
│   ├── rules/                 <- 18 code guardrails
│   ├── templates/             <- 10 output templates
│   └── memory/                <- Persistent project knowledge
└── .devforge/                 <- Runtime state (gitignored)
```

## Installation

### Option 1: Install Script (Recommended)

```bash
# From your project root:
cd /path/to/your-project
bash /path/to/devforge/install.sh
```

The installer copies agents, commands, knowledge, skills, rules, templates, and memory structure into your project. It backs up any existing `CLAUDE.md` and configures `.gitignore`.

### Option 2: Global CLI

```bash
# Install once, use everywhere
bash /path/to/devforge/setup-global.sh

# Then from any project:
devforge init           # Install DevForge into current project
devforge update         # Update framework files (preserves memory)
devforge remove         # Remove DevForge from current project
devforge status         # Check installation status
```

### Option 3: Git Submodule

```bash
git submodule add https://github.com/Razley97/devforge.git devforge-src
bash devforge-src/install.sh
```

### Option 4: Manual

```bash
cp -r /path/to/devforge/.claude/ .claude/
cp /path/to/devforge/CLAUDE.md CLAUDE.md
mkdir -p devforge
cp -r /path/to/devforge/{knowledge,skills,rules,templates,memory} devforge/
mkdir -p .devforge/sessions .devforge/cache
echo -e ".devforge/\n.claude/settings.local.json" >> .gitignore
```

## Quick Start

```bash
claude                          # Start Claude Code
> /init                         # Auto-detect stack, create initial ADR
> /feature user-authentication  # Build a complete feature
> /quickstart                   # Interactive tutorial (first time)
```

## Commands

| Command | Description |
|---------|-------------|
| `/init` | Bootstrap DevForge — auto-detect stack, create ADR-001 |
| `/feature <name>` | Full feature workflow: design -> implement -> test -> FORGE gate |
| `/fix <issue>` | Systematic bug fix: reproduce -> root cause -> fix -> regression test |
| `/refactor <scope>` | Guided refactoring with behavior preservation |
| `/review <target>` | Multi-agent code review (architecture + security + quality) |
| `/test <scope>` | Generate and run tests (all, changed, file, function, coverage) |
| `/deploy <env>` | Deploy with pre-flight FORGE gate and post-deploy verification |
| `/audit <type>` | Audit: security, performance, a11y, architecture, or full |
| `/status` | Project health dashboard |
| `/doc <scope>` | Generate documentation (api, components, architecture, setup, changelog) |
| `/quickstart` | Interactive first-feature tutorial |
| `/health` | Framework health dashboard (integrity, memory, quality trends) |

## Agents

| Agent | Role | Model | When Used |
|-------|------|-------|-----------|
| `conductor` | Orchestrates multi-agent workflows | Opus | Features touching >8 files or new patterns |
| `architect` | System design, ADRs, RADAR decisions | Opus | Every `/feature` (designs approach first) |
| `frontend` | UI, components, RSC, a11y, animations | Sonnet | UI-only changes |
| `backend` | APIs, GraphQL, DB, Redis, webhooks | Sonnet | API/DB-only changes |
| `fullstack` | Quick end-to-end (<=8 files) | Sonnet | Simple cross-layer features |
| `qa` | Testing (JS/Python/Go), FORGE gate | Sonnet | Every `/feature` (validates with tests) |
| `devops` | CI/CD, Docker, deploy, monitoring | Sonnet | Infrastructure changes |
| `security` | OWASP, vulnerability scanning, threats | Opus | Auth, payments, PII changes |

### Rule of 3 Agents

Every `/feature` involves at minimum: **architect** (design) + **implementer** (code) + **qa** (validate). No exceptions.

## Protocols

### FORGE — Code Quality Gate

5-dimension assessment mandatory before merge/deploy:

```
F — Functionality    Does it work? All acceptance criteria met?
O — Organization     Clean structure? SRP? Naming? No duplication?
R — Resilience       Error handling? Input validation? Security? Accessibility?
G — Growth-ready     Tests (>=80%)? Interfaces? Extensible? Backward compatible?
E — Efficiency       No N+1? Pagination? Lazy loading? No memory leaks?
```

| Verdict | Meaning | Action |
|---------|---------|--------|
| **FORGED** | All layers PASS | Ready for merge/deploy |
| **TEMPERED** | Only WARNINGs | Proceed with documented observations |
| **RAW** | Any FAIL | BLOCKED — fix before proceeding |

### RADAR — Structured Decisions

Used before stack selection, library choice, architectural changes, DB schema changes:

```
R — Read       Gather context from memory, code, docs
A — Analyze    Generate 2-3 alternatives with pros/cons/risk/effort
D — Decide     Choose with explicit justification
A — Act        Implement incrementally with verification
R — Report     Document as ADR, update memory
```

## Knowledge Base

10 reference guides that agents consult during work:

| Guide | Content |
|-------|---------|
| `stack-catalog` | Next.js 15, Nuxt 3, SvelteKit, Astro, Remix, Express, FastAPI, Go, .NET |
| `patterns-catalog` | 20+ patterns with implementations (Circuit Breaker, Retry, WebSocket, etc.) |
| `auth-patterns` | JWT, OAuth 2.0, sessions, API keys, MFA, CSRF with full code examples |
| `api-design-guide` | REST conventions, pagination, rate limiting, webhooks, idempotency |
| `performance-guide` | EXPLAIN ANALYZE, Redis caching, bundle analysis, Lighthouse CI |
| `error-handling-observability` | Error hierarchies (Node/Python/Go/.NET), structured logging, tracing |
| `testing-playbook` | Testing pyramid, strategies per level, coverage targets |
| `security-checklist` | OWASP Top 10 complete checklist |
| `git-conventions` | Conventional commits, branching strategy, PR templates |
| `a11y-standards` | WCAG 2.2 AA checklist with ARIA patterns |

## Skills

12 skill protocols that define how agents execute specific tasks:

| Skill | Purpose |
|-------|---------|
| `forge-assessment` | FORGE quality gate (5 dimensions, 35+ checks, accessibility, observability) |
| `radar-protocol` | Structured decision-making for architectural choices |
| `component-gen` | UI component generation with accessibility built-in |
| `api-gen` | API endpoint scaffolding (schema, service, routes, tests) |
| `test-gen` | Multi-stack test generation (Jest/Vitest, pytest, Go table-driven, xUnit) |
| `db-gen` | Database model, migration, and seed generation |
| `scaffold` | Full project and module scaffolding for all supported stacks |
| `perf-audit` | Performance audit (bundle, N+1 detection, EXPLAIN ANALYZE, Lighthouse) |
| `security-scan` | Security scanning (executable regex, OWASP mapping, remediation workflow) |
| `doc-gen` | Documentation generation (API, components, architecture, setup, changelog) |
| `refactor-engine` | Guided refactoring with incremental verification |
| `session-management` | Workflow state persistence and resume between sessions |

## Rules

18 code guardrails enforced by agents:

### Code Quality (6)
- `max-function-length` — Functions under 50 lines
- `no-any-types` — No `any` in TypeScript
- `dependency-direction` — Clean dependency flow
- `no-console-log` — Structured loggers only (no console.log/print)
- `error-boundary-required` — Error boundaries on all pages/routes
- `pagination-required` — All list endpoints must paginate

### Security (8)
- `authentication-required` — Auth middleware on all non-public endpoints
- `input-validation` — Validate at boundaries with schemas
- `no-eval` — No eval/new Function with dynamic input
- `no-secrets-in-code` — Environment variables only
- `sql-parameterization` — Parameterized queries always
- `no-wildcard-cors` — Restrict CORS to specific origins
- `rate-limiting-auth` — Rate limiting on auth endpoints
- `secure-headers` — CSP, HSTS, X-Frame-Options, etc.
- `no-pii-in-logs` — PII redaction in structured logs
- `dependency-audit-required` — CI dependency scanning

### Process (2)
- `conventional-commits` — Conventional commit messages
- `tests-before-merge` — Tests required with coverage targets

## Supported Stacks

Auto-detected from project files (`package.json`, `pyproject.toml`, `go.mod`, etc.):

| Category | Stacks |
|----------|--------|
| **Frontend** | React, Next.js 15 (App Router + RSC), Vue, Nuxt 3, Svelte, SvelteKit, Astro, Angular |
| **Fullstack** | Next.js, Nuxt 3, SvelteKit, Remix / React Router v7 |
| **Backend** | Express, Fastify, NestJS, FastAPI, Django, Flask, Go/Gin, .NET Minimal API |
| **Database** | PostgreSQL, MySQL, SQLite, MongoDB |
| **ORM** | Prisma, Drizzle, TypeORM, SQLAlchemy, GORM, EF Core |

## Memory System

DevForge persists knowledge across sessions in `devforge/memory/`:

```
memory/
├── decisions/        <- Architecture Decision Records (ADR-001-xxx.md)
├── lessons/          <- Learned lessons by category
│   ├── technical/
│   ├── process/
│   └── performance/
├── patterns/         <- Adopted patterns in this project
├── tech-debt/        <- Technical debt registry with severity
└── capabilities/     <- stack.md (detected project stack)
```

Every memory file has YAML frontmatter with `type`, `date`, `agents`, `status`, and `tags`.

## Typical Workflow

```
1. /init              <- Detect stack, configure project
2. /feature login     <- Architect designs, fullstack implements, QA tests
   ├── Architect: asks questions, writes Feature Spec
   ├── Implementer: codes following spec (DB -> API -> UI)
   ├── QA: generates tests, runs FORGE assessment
   └── Result: FORGED -> commit, TEMPERED -> note, RAW -> fix
3. /review            <- Multi-agent review before PR
4. /deploy staging    <- Pre-flight FORGE + deploy + post-deploy checks
```

## Updating

```bash
# Via global CLI
devforge update

# Manual (preserves memory/)
cp -r /path/to/devforge-new/knowledge devforge/knowledge
cp -r /path/to/devforge-new/skills devforge/skills
cp -r /path/to/devforge-new/templates devforge/templates
cp -r /path/to/devforge-new/rules devforge/rules
cp -r /path/to/devforge-new/.claude/agents .claude/agents
cp -r /path/to/devforge-new/.claude/commands .claude/commands
cp /path/to/devforge-new/CLAUDE.md CLAUDE.md
```

Your `devforge/memory/` is never overwritten — that's your project's institutional knowledge.

## Customization

| What | How |
|------|-----|
| Add project rules | Create files in `devforge/rules/<category>/your-rule.md` |
| Customize agents | Edit `.claude/agents/<agent>.md` |
| Add slash commands | Create `.claude/commands/<command>.md` |
| Adjust permissions | Edit `.claude/settings.json` |
| Local overrides | Create `.claude/settings.local.json` (gitignored) |
| Add knowledge | Create files in `devforge/knowledge/your-guide.md` |

## Framework Validation

```bash
# Run self-validation (98 checks)
bash scripts/validate-framework.sh

# Check framework health from Claude Code
> /health
```

## License

MIT
