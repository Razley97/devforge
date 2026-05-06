---
name: forge-assessment
description: Code quality gate protocol. Evaluates code changes across 5 dimensions before merge/deploy.
version: 1.0.0
---

# FORGE Assessment — Code Quality Gate

## When to Use

- Before merging a feature branch to develop/main
- Before deploying to any environment
- As part of /feature, /fix, /refactor workflows
- When explicitly invoked via /review or /audit
- When conductor requests quality validation

## What FORGE Evaluates

```
F — Functionality   Does the code work? Are acceptance criteria met?
O — Organization    Is the code clean, structured, and maintainable?
R — Resilience      Is the code robust against errors, edge cases, and attacks?
G — Growth-ready    Can the code evolve without breaking? Are tests adequate?
E — Efficiency      Is the code performant? No wasteful patterns?
```

## Layer Activation Matrix

Not all layers apply to all changes. Activate based on change type:

| Change Type    | F | O | R | G | E | Notes |
|----------------|---|---|---|---|---|-------|
| New feature    | X | X | X | X | X | Full assessment |
| Bug fix        | X |   | X |   |   | Focus on correctness + resilience |
| Refactoring    |   | X | X | X |   | Behavior must be preserved |
| Performance    |   |   |   |   | X | Only efficiency matters |
| Security fix   | X |   | X |   |   | Must work + be resilient |
| UI component   | X | X | X |   | X | Functionality + org + resilience (a11y) + efficiency |
| Dependencies   |   |   | X | X |   | Resilience (vuln) + growth (compat) |
| Documentation  |   | X |   |   |   | Only organization (accuracy) |

## Assessment Procedure

### Input Required

1. **Files changed** — List of created/modified files (or git diff)
2. **Change type** — feature | fix | refactor | perf | security | ui | deps
3. **Feature Spec** — If available, for validating acceptance criteria
4. **Test results** — Output of test run (passing/failing/coverage)

### Step 1: Read All Changed Files

Read every file in the diff completely. Understand what changed and why.

### Step 2: Evaluate Each Active Layer

For each active layer, check every item. Score as:
- **PASS** — All checks satisfied
- **WARN** — Minor issues that don't block but should be noted
- **FAIL** — Critical issues that must be fixed before proceeding

### Step 3: Produce Verdict

- **FORGED** — All active layers PASS → Ready for merge/deploy
- **TEMPERED** — No FAILs, but 1+ WARNs → Proceed with documented observations
- **RAW** — Any FAIL → BLOCKED. Must fix before proceeding.

## Detailed Checks Per Layer

### F — Functionality

```markdown
#### Acceptance Criteria
- [ ] All acceptance criteria from Feature Spec have corresponding tests
- [ ] All tests pass
- [ ] Happy path works end-to-end (manually verified or E2E test)

#### Correctness
- [ ] Business logic matches requirements (not just "doesn't crash")
- [ ] Return values and side effects are correct
- [ ] State transitions are valid (no impossible states)

#### Regression
- [ ] Existing tests still pass (no regressions)
- [ ] Related features still work (smoke check)

#### Edge Cases
- [ ] Empty inputs handled
- [ ] Boundary values handled (0, 1, max, min)
- [ ] Null/undefined cases handled
- [ ] Concurrent access considered (if applicable)

**FAIL conditions**: Test failures, missing acceptance criteria tests, incorrect logic
**WARN conditions**: Missing edge case tests, untested error paths
```

### O — Organization

```markdown
#### Structure
- [ ] Files in correct directories per project convention
- [ ] New modules follow existing naming patterns
- [ ] Exports are clean (named, not default; index.ts barrels)

#### Naming
- [ ] Variables/functions have descriptive names (not `x`, `temp`, `data`)
- [ ] Consistent casing (camelCase/snake_case matches project style)
- [ ] Boolean variables prefixed with is/has/should/can
- [ ] Functions describe action (getUser, createOrder, validateInput)

#### Size
- [ ] Functions <= 50 lines (if exceeded, extract sub-functions)
- [ ] Files <= 300 lines (if exceeded, split into modules)
- [ ] Components <= 200 lines including JSX (if exceeded, extract sub-components)

#### Principles
- [ ] Single Responsibility: each module has one reason to change
- [ ] No code duplication (logic repeated > 2 times should be extracted)
- [ ] No dead code (unused imports, unreachable code, commented-out code)
- [ ] No circular dependencies

#### Readability
- [ ] Code is self-documenting (comments explain WHY, not WHAT)
- [ ] Complex logic has explanatory comments
- [ ] Magic numbers/strings extracted to named constants

**FAIL conditions**: Circular dependencies, files > 500 lines, functions > 100 lines
**WARN conditions**: Minor naming issues, missing extraction opportunity, mild duplication
```

### R — Resilience

```markdown
#### Input Validation
- [ ] All external inputs validated (user input, API responses, file data)
- [ ] Validation uses schema library (Zod, Pydantic) not manual checks
- [ ] Validation happens at system boundary (controller/handler level)

#### Error Handling
- [ ] Errors have meaningful messages (not generic "Something went wrong")
- [ ] Async operations have error handling (try/catch, .catch(), error boundaries)
- [ ] Errors don't expose internal details to users
- [ ] Failed operations have recovery path (retry, fallback, user action)

#### Security Basics
- [ ] No hardcoded secrets, API keys, or credentials
- [ ] No eval(), new Function(), or dynamic code execution with user input
- [ ] No SQL string concatenation (use parameterized queries)
- [ ] No innerHTML/v-html with user-provided content
- [ ] TypeScript: no `any` types (use `unknown` + type guard)

#### Robustness
- [ ] Null/undefined checks where data might be missing
- [ ] Timeouts on external calls (HTTP, DB)
- [ ] Resource cleanup (event listeners, subscriptions, connections)

#### Accessibility (UI changes only)
- [ ] Interactive elements are keyboard accessible (Tab, Enter, Space, Escape)
- [ ] Images have alt text (descriptive for informative, empty for decorative)
- [ ] Form inputs have associated labels (for/id or wrapping label)
- [ ] Color contrast meets WCAG AA (4.5:1 normal text, 3:1 large text)
- [ ] Dynamic content uses aria-live regions for screen reader announcements
- [ ] Focus management: modals trap focus, dialogs return focus on close
- [ ] Touch targets >= 44x44px

#### Observability
- [ ] Error paths emit structured log entries (not just console.log)
- [ ] Business-critical operations have info-level logging
- [ ] Correlation ID (request ID) propagated in service calls
- [ ] No PII or secrets in log output

**FAIL conditions**: Missing input validation on user data, hardcoded secrets, SQL injection, XSS, missing keyboard accessibility on interactive elements
**WARN conditions**: Generic error messages, missing timeout configuration, missing alt text, missing aria-live on dynamic content, missing structured logging
```

### G — Growth-ready

```markdown
#### Test Coverage
- [ ] New code has >= 80% line coverage
- [ ] Critical paths have 100% coverage
- [ ] Tests are behavior-based (not implementation-based)
- [ ] Tests are maintainable (clear names, no brittle selectors)

#### Extensibility
- [ ] Interfaces/types defined for module boundaries
- [ ] Configuration externalized (env vars, config files, not hardcoded)
- [ ] New patterns documented (if introducing a new approach)

#### Compatibility
- [ ] Backward compatible with existing consumers (or migration provided)
- [ ] API changes versioned (if applicable)
- [ ] Database migrations are forward-compatible

**FAIL conditions**: No tests for new code, coverage < 50%, breaking change without migration
**WARN conditions**: Coverage 50-80%, missing interface at module boundary, undocumented pattern
```

### E — Efficiency

```markdown
#### Database
- [ ] No N+1 queries (use eager loading, joins, or batch queries)
- [ ] List queries paginated (default 20, max 100)
- [ ] Indexes exist for filtered/sorted columns
- [ ] No SELECT * (select only needed columns)

#### Frontend
- [ ] Heavy components lazy-loaded (dynamic imports)
- [ ] Images optimized (next/image, lazy loading, srcset)
- [ ] Lists virtualized if > 50 items
- [ ] No unnecessary re-renders (React.memo only where measured)
- [ ] Bundle impact: new dependency justified if > 10KB gzipped

#### Backend
- [ ] Caching used for expensive/repeated operations
- [ ] Background jobs for operations > 5s
- [ ] Connection pooling configured
- [ ] No blocking operations in request handlers

#### General
- [ ] No memory leaks (listeners removed, subscriptions cancelled)
- [ ] No synchronous operations that should be async
- [ ] Debounce/throttle on frequent events (search, scroll, resize)

**FAIL conditions**: N+1 queries, unbounded list queries, memory leaks
**WARN conditions**: Missing lazy loading opportunity, missing cache for repeated query, unoptimized images
```

## Output Template

```markdown
---
type: forge-assessment
date: YYYY-MM-DD
change-type: feature | fix | refactor | perf | security
agents: [qa]
scope: [list of files assessed]
---

# FORGE Assessment: <Change Description>

## Layers Evaluated

### F — Functionality: PASS | WARN | FAIL
[Details and checklist results]

### O — Organization: PASS | WARN | FAIL
[Details and checklist results]

### R — Resilience: PASS | WARN | FAIL
[Details and checklist results]

### G — Growth-ready: PASS | WARN | FAIL
[Details and checklist results]

### E — Efficiency: PASS | WARN | FAIL
[Details and checklist results]

---

## Verdict: FORGED | TEMPERED | RAW

### Summary
[1-2 sentences overall assessment]

### Action Items
| # | Severity | Layer | File:Line | Issue | Fix |
|---|----------|-------|-----------|-------|-----|
| 1 | FAIL | R | src/api/users.ts:42 | SQL injection | Use parameterized query |
| 2 | WARN | O | src/utils/helpers.ts:15 | Function 68 lines | Extract sub-function |
| 3 | WARN | E | src/features/list.tsx:30 | 200 items not virtualized | Add virtual scroll |

### Test Results
- Tests: X passing, Y failing
- Coverage: Z% (delta: +/-N%)
```

## Integration with Commands

- `/feature` → Full FORGE (all 5 layers) before commit
- `/fix` → FORGE F+R before commit
- `/refactor` → FORGE O+R+G before commit
- `/review` → Full FORGE as part of review report
- `/deploy` → FORGE as pre-flight check
- `/audit` → FORGE + extended checks (security scan, perf audit)
