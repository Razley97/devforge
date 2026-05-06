# RADAR Decision Template

```markdown
---
type: radar-decision
date: YYYY-MM-DD
topic: <decision-topic>
agents: [architect]
decision: <chosen-option>
adr: ADR-<number> (if created)
---

# RADAR: <Decision Topic>

## R — Read (Context)
- **Current state**: ...
- **Requirement**: ...
- **Constraints**: ...
- **Related decisions**: ...

## A — Analyze (Alternatives)

### Option A: <name>
- Pros: ...
- Cons: ...
- Risk: Low | Medium | High
- Effort: XS | S | M | L | XL
- Reversibility: Easy | Moderate | Hard

### Option B: <name>
- Pros: ...
- Cons: ...
- Risk: Low | Medium | High
- Effort: XS | S | M | L | XL
- Reversibility: Easy | Moderate | Hard

## D — Decide
**Chosen**: Option <X> — <name>
**Reason**: <one sentence>
**Trade-offs accepted**: ...

## A — Act (Implementation Plan)
1. ...
2. ...
3. ...

## R — Report
**Documented in**: devforge/memory/decisions/ADR-<number>-<slug>.md
**Impact**: ...
**Next steps**: ...
```
