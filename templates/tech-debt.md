# Tech Debt Template

```markdown
---
type: tech-debt
id: TD-<number>
date: YYYY-MM-DD
severity: low | medium | high | critical
effort: XS | S | M | L | XL
area: frontend | backend | infra | testing | architecture
status: open | in-progress | resolved
---

# TD-<number>: <Title>

## Description
<What the debt is and where it exists>

## Impact
<What happens if we don't address it>

## Root Cause
<How this debt was introduced>

## Proposed Fix
<How to resolve it>

## Affected Files
- `src/...`
- `src/...`

## Estimated Effort
<XS: < 1h | S: 1-4h | M: 4-8h | L: 1-3 days | XL: > 3 days>

## Dependencies
<Does this block or depend on other work?>
```
