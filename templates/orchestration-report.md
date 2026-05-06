---
type: orchestration
date: YYYY-MM-DD
agents: [list of agents invoked]
command: /feature | /fix | /refactor | /review | /deploy
status: completed | blocked | partial
forge-verdict: FORGED | TEMPERED | RAW
---

# Orchestration: <Task Title>

## Request
[Original user request, 1-2 sentences]

## Agent Sequence

| Step | Agent | Task | Status | Key Output |
|------|-------|------|--------|------------|
| 1 | architect | Design approach | done | ADR-XXX, Feature Spec |
| 2 | frontend | Implement UI | done | 3 components, 2 hooks |
| 3 | backend | Implement API | done | 2 endpoints, 1 migration |
| 4 | qa | Tests + FORGE | done | 12 tests, TEMPERED |

## Summary
[1-2 paragraph consolidated summary of what was accomplished]

## FORGE Verdict: FORGED | TEMPERED | RAW

| Layer | Status | Notes |
|-------|--------|-------|
| F — Functionality | PASS/WARN/FAIL | |
| O — Organization | PASS/WARN/FAIL | |
| R — Resilience | PASS/WARN/FAIL | |
| G — Growth-ready | PASS/WARN/FAIL | |
| E — Efficiency | PASS/WARN/FAIL | |

## Files Changed

### Created
- `path/to/file.ts` — Description

### Modified
- `path/to/file.ts` — Description

## Artifacts Persisted
- ADR: `devforge/memory/decisions/ADR-XXX-slug.md`
- Lesson: `devforge/memory/lessons/technical/slug.md`
- Tech Debt: `devforge/memory/tech-debt/TD-XXX-slug.md`

## Next Steps
- [ ] Action item 1
- [ ] Action item 2

## Session
- Session ID: `YYYY-MM-DD-<id>`
- Duration: X phases, Y agent invocations
