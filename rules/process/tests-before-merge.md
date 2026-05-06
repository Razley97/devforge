# Rule: Tests Must Pass Before Merge

## Statement
No code may be merged to main or develop branches without all tests passing. New code must have adequate test coverage.

## Coverage Targets

| Code Type | Minimum Coverage | Target Coverage |
|-----------|-----------------|-----------------|
| Business logic (services, utils) | 80% | 90%+ |
| API handlers/controllers | 70% | 85%+ |
| UI components | 60% | 80%+ |
| Infrastructure/config | 40% | 60%+ |
| Generated code | N/A | N/A |

## Enforcement
- CI pipeline: test job must pass before merge is allowed
- FORGE assessment: G layer checks coverage thresholds per code type
- Branch protection rules: require status checks to pass
- Coverage delta: new code must not decrease overall coverage by > 2%
- QA agent: validates test quality (not just quantity) — behavior-based, not implementation-based

## Blocking Criteria
- Any test failure → BLOCKED (no exceptions)
- Coverage below minimum for code type → BLOCKED
- Missing tests for new public API → BLOCKED
- Missing regression test for bug fix → BLOCKED

## Escalation Process

### Flaky Tests
1. Quarantine the flaky test (mark as `.skip` with `// FLAKY:` comment and tech-debt entry)
2. Create tech-debt item in `devforge/memory/tech-debt/` with severity HIGH
3. Fix within 1 sprint — quarantined tests count against coverage
4. Never delete a flaky test without understanding why it flakes

### Emergency/Hotfix
For production-critical hotfixes only:
1. Minimum: the fix itself must have a passing regression test
2. Full coverage threshold can be temporarily waived
3. Must create follow-up tech-debt entry with timeline for full test coverage
4. Hotfix branch must be backmerged to develop with full tests within 48h

### Who Blocks
- CI pipeline blocks automatically on test failure
- QA agent blocks on FORGE G-layer FAIL
- Any team member can request additional tests before merge approval
