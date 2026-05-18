---
name: init
description: "[devforge] Inicializar DevForge en el proyecto actual"
argument-hint: "<scope>"
allowed-tools: [Read, Write, Edit, Grep, Glob, Bash, Agent]
---
# /init — Bootstrap DevForge in Project

Initialize DevForge framework in the current project.

## Workflow

### Phase 1: Stack Detection (Architect Agent)

Analyze the project to determine:

1. **Language**: TypeScript, JavaScript, Python, Go, C#, Rust
2. **Framework**: Next.js, Nuxt, SvelteKit, Astro, Express, FastAPI, Django, Gin, .NET
3. **Database**: PostgreSQL, MySQL, SQLite, MongoDB, Redis
4. **ORM**: Prisma, Drizzle, TypeORM, SQLAlchemy, GORM
5. **Testing**: Jest, Vitest, Playwright, Cypress, pytest, Go test
6. **Styling**: Tailwind, CSS Modules, Styled Components, vanilla CSS
7. **Package Manager**: npm, pnpm, bun, yarn, pip, go modules
8. **Linter/Formatter**: ESLint, Prettier, Black, gofmt, Ruff

Detection sources:
- `package.json` / `pyproject.toml` / `go.mod` / `*.csproj`
- `tsconfig.json` / `vite.config.*` / `next.config.*`
- Existing code patterns and file structure

### Phase 2: Initialize Memory

Create:
```
devforge/memory/
├── capabilities/
│   └── stack.md          # Auto-populated with detected stack
├── decisions/            # Empty, ready for ADRs
├── lessons/
│   ├── technical/
│   ├── process/
│   └── performance/
├── patterns/             # Empty, populated as patterns are adopted
└── tech-debt/            # Empty, populated as debt is identified
```

### Phase 3: Initial Assessment

Run a quick audit to establish baseline:

1. Count source files, test files, coverage
2. Identify existing patterns (folder structure, naming conventions)
3. Note any obvious issues (no tests, no linting, missing types)
4. Create ADR-001 documenting the detected stack and initial conventions

### Phase 4: Report

```markdown
## DevForge Initialized

### Stack Detected
- Language: TypeScript 5.x
- Framework: Next.js 14 (App Router)
- Database: PostgreSQL via Prisma
- Testing: Vitest + Testing Library + Playwright
- Styling: Tailwind CSS
- Package Manager: pnpm

### Project Health Baseline
- Source files: 47
- Test files: 12 (25% file coverage)
- Type coverage: strict mode enabled
- Linting: ESLint configured

### Initial Observations
1. Good: TypeScript strict mode, consistent naming
2. Concern: Low test coverage (25% of files have tests)
3. Concern: No integration tests for API routes

### Memory Initialized
- devforge/memory/capabilities/stack.md ✓
- devforge/memory/decisions/ADR-001-initial-stack.md ✓

### Next Steps
- Run /test coverage for detailed coverage report
- Run /audit architecture for structural analysis
- Use /feature to start building with full workflow
```

## If Project is New (Empty)

1. Ask user what stack they want (interactive discovery)
2. Recommend based on project requirements
3. Apply RADAR protocol for significant choices
4. Generate scaffold using scaffold skill
5. Initialize git, linting, testing, CI/CD basics
