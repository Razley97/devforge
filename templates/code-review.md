# Code Review Template

```markdown
---
type: code-review
date: YYYY-MM-DD
scope: <branch or file>
agents: [architect, security, qa]
verdict: approved | approved-with-conditions | changes-requested | blocked
---

# Code Review: <Scope>

## Summary
<Overall assessment in 2-3 sentences>

## Findings

### Critical (Must Fix)
| # | Category | File:Line | Issue | Recommendation |
|---|----------|-----------|-------|----------------|

### Warnings (Should Fix)
| # | Category | File:Line | Issue | Recommendation |
|---|----------|-----------|-------|----------------|

### Suggestions (Nice to Have)
| # | Category | File:Line | Suggestion |
|---|----------|-----------|------------|

## Architecture Assessment
<Pattern compliance, structural concerns>

## Security Assessment
<Vulnerability summary>

## Test Coverage
<Coverage for changed files>

## Verdict
<approved | approved-with-conditions | changes-requested | blocked>
```
