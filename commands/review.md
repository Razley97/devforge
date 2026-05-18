---
name: review
description: "[devforge] Code review multi-agente: arquitectura, seguridad, calidad"
argument-hint: "<scope>"
allowed-tools: [Read, Write, Edit, Grep, Glob, Bash, Agent]
---
# /review <branch|file|scope> — Multi-Agent Code Review

Comprehensive code review with architecture, security, and quality perspectives.

## Workflow

### Phase 1: Gather Diff

1. If branch: `git diff main...<branch>` to get all changes
2. If file: read the file and understand context
3. If scope: find all relevant files

### Phase 2: Parallel Reviews

Launch 3 review agents simultaneously:

**Architect Review**:
- Pattern consistency — do changes follow adopted patterns?
- Dependency direction — do imports go the right way?
- Separation of concerns — is logic in the right layer?
- Naming and structure — do names communicate intent?
- ADR compliance — do changes honor existing decisions?
- Complexity — is the approach appropriate for the problem?

**Security Review**:
- Input validation — is all external input validated?
- Authentication — are protected endpoints properly guarded?
- Authorization — can users only access their own data?
- Injection — SQL, XSS, command injection risks?
- Secrets — any hardcoded credentials or keys?
- Dependencies — any known vulnerable packages?

**Quality Review**:
- Test coverage — are changes adequately tested?
- Error handling — are failure paths covered?
- Edge cases — are boundary conditions handled?
- Performance — any obvious N+1, unbounded queries, memory leaks?
- Type safety — any `any` types or unsafe assertions?
- Dead code — any unreachable or unused code?

### Phase 3: Synthesize Report

Combine all findings into a unified review:

```markdown
---
type: code-review
date: YYYY-MM-DD
scope: <branch|file|description>
agents: [architect, security, qa]
---

# Code Review: <Scope>

## Summary
[1-2 paragraphs: overall assessment, main concerns, strengths]

## Findings

### Critical (Must Fix Before Merge)
| # | Category | File:Line | Issue | Recommendation |
|---|----------|-----------|-------|----------------|
| 1 | Security | src/api/users.ts:42 | SQL injection | Parameterize query |

### Warnings (Should Fix, Can Track as Tech Debt)
| # | Category | File:Line | Issue | Recommendation |
|---|----------|-----------|-------|----------------|
| 1 | Quality | src/utils/format.ts:15 | Missing null check | Add guard clause |

### Suggestions (Nice to Have)
| # | Category | File:Line | Suggestion |
|---|----------|-----------|------------|
| 1 | Architecture | src/services/user.ts | Extract validation to separate function |

## Test Coverage Assessment
[Coverage for changed files, missing test scenarios]

## Architecture Assessment
[Pattern compliance, structural concerns]

## Security Assessment
[Vulnerability summary, OWASP categories checked]

## Verdict
- [ ] Approved — ready for merge
- [ ] Approved with conditions — fix critical items, merge
- [ ] Changes requested — fix criticals and warnings, re-review
- [ ] Blocked — fundamental issues require redesign
```

## Severity Definitions

| Severity | Definition | Action |
|----------|-----------|--------|
| **Critical** | Security vulnerability, data loss risk, broken functionality | Must fix before merge |
| **Warning** | Code quality issue, missing tests, poor error handling | Should fix, can create tech-debt |
| **Suggestion** | Style improvement, minor optimization, better naming | Nice to have, don't block |

## Rules

1. ALWAYS read ALL changed files — not just the ones that look interesting
2. ALWAYS check for security issues — even in "simple" changes
3. ALWAYS check test coverage of changed code
4. NEVER approve code with known security vulnerabilities (Critical)
5. Provide specific file:line references for every finding
6. Provide concrete fix recommendations — not just "this is wrong"
7. Acknowledge what's done well — reviews should be balanced
