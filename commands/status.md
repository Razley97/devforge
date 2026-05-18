---
name: status
description: "[devforge] Dashboard de salud del proyecto"
argument-hint: "<scope>"
allowed-tools: [Read, Write, Edit, Grep, Glob, Bash, Agent]
---
# /status — Project Health Dashboard

Display comprehensive project health status.

## Workflow

1. **Stack**: Read `devforge/memory/capabilities/stack.md`
2. **Git**: Current branch, uncommitted changes, recent commits
3. **Tests**: Run test suite, report pass/fail/coverage
4. **Memory**: Count ADRs, lessons, tech-debt, patterns
5. **Dependencies**: Check for outdated or vulnerable packages
6. **Code metrics**: File count, average file size, largest files

## Output

```markdown
## Project Status

### Stack
- Framework: Next.js 14 (App Router)
- Language: TypeScript 5.4
- Database: PostgreSQL + Prisma
- Testing: Vitest + Playwright

### Git
- Branch: feature/user-profile
- Ahead of main: 3 commits
- Uncommitted changes: 2 files

### Tests
- Total: 156 tests
- Passing: 154 (98.7%)
- Failing: 2
- Coverage: 73% statements, 68% branches

### Memory
- ADRs: 5 (3 accepted, 2 proposed)
- Lessons: 8 (5 technical, 2 process, 1 performance)
- Tech Debt: 4 items (1 high, 2 medium, 1 low)
- Patterns: 3 documented

### Dependencies
- Outdated: 3 packages (1 major, 2 minor)
- Vulnerable: 0 high/critical

### Top Issues
1. [FAIL] 2 failing tests in src/features/orders/
2. [DEBT] TD-003: Authentication service needs refactor (HIGH)
3. [WARN] 3 outdated packages

### Recommendations
- Fix failing tests before merging
- Address TD-003 in next sprint
- Update outdated packages
```
