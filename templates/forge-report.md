# FORGE Report Template

```markdown
---
type: forge-assessment
date: YYYY-MM-DD
change-type: feature | fix | refactor | perf | security
agents: [qa]
scope: [files assessed]
---

# FORGE Assessment: <Change Description>

## F — Functionality: PASS | WARN | FAIL
- [ ] Acceptance criteria tested
- [ ] Happy path works
- [ ] Edge cases handled
- [ ] No regressions
**Notes**: ...

## O — Organization: PASS | WARN | FAIL
- [ ] Files in correct directories
- [ ] Naming consistent
- [ ] Functions <= 50 lines
- [ ] No code duplication
- [ ] No circular dependencies
**Notes**: ...

## R — Resilience: PASS | WARN | FAIL
- [ ] Inputs validated
- [ ] Errors handled meaningfully
- [ ] No secrets in code
- [ ] No injection risks
- [ ] Types correct (no `any`)
**Notes**: ...

## G — Growth-ready: PASS | WARN | FAIL
- [ ] Coverage >= 80% for new code
- [ ] Tests are behavior-based
- [ ] Interfaces at boundaries
- [ ] Config externalized
**Notes**: ...

## E — Efficiency: PASS | WARN | FAIL
- [ ] No N+1 queries
- [ ] Lists paginated
- [ ] Heavy components lazy-loaded
- [ ] No memory leaks
**Notes**: ...

---

## Verdict: FORGED | TEMPERED | RAW

### Summary
<1-2 sentences>

### Action Items
| # | Severity | Layer | File:Line | Issue | Fix |
|---|----------|-------|-----------|-------|-----|
| 1 | ... | ... | ... | ... | ... |
```
