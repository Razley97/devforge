---
name: radar-protocol
description: Structured decision-making protocol for technical decisions
version: 1.0.0
---

# RADAR Protocol — Structured Decision Making

## When to Use

RADAR is **mandatory** before:
- Selecting a new library or framework
- Changing database schema significantly
- Introducing a new architectural pattern
- Choosing between 2+ implementation approaches
- Making a decision that constrains future development
- Changing technology stack or upgrading major versions
- Deciding on hosting/deployment strategy

RADAR is **optional but recommended** for:
- Choosing between UI patterns (controlled vs uncontrolled, client vs server)
- Selecting test strategy for a specific feature
- Deciding on caching approach
- API design choices (REST vs GraphQL, pagination style)

## The 5 Phases

### R — READ (Gather Context)

Before analyzing options, gather all relevant context:

```
1. Read devforge/memory/decisions/ — What has been decided before?
2. Read devforge/memory/patterns/ — What patterns are already adopted?
3. Read devforge/memory/lessons/ — What have we learned from past decisions?
4. Read devforge/memory/capabilities/stack.md — What's our current stack?
5. Read the existing codebase — What constraints exist?
6. Read documentation/specs — What are the requirements?
```

**Output**: A structured context summary:
```markdown
### Context
- **Current state**: [What exists today]
- **Requirement**: [What needs to change and why]
- **Constraints**: [Budget, timeline, team skills, existing stack]
- **Related decisions**: [ADR-xxx, ADR-yyy]
- **Lessons learned**: [Relevant lessons from memory/lessons/]
```

### A — ANALYZE (Generate Alternatives)

Generate **2-3 alternatives** (never just 1, never more than 4):

For each alternative, evaluate:

```markdown
### Option A: <Name>

**Description**: [How it works in 2-3 sentences]

**Pros**:
- [Concrete benefit with evidence]
- [Concrete benefit with evidence]

**Cons**:
- [Concrete drawback with evidence]
- [Concrete drawback with evidence]

**Risk**: Low | Medium | High
- [What could go wrong]
- [Mitigation available?]

**Effort**: XS | S | M | L | XL
- [Rough estimate of implementation effort]

**Reversibility**: Easy | Moderate | Hard
- [How easy is it to undo this decision?]

**Fit with existing stack**: Good | Acceptable | Poor
- [How well does it integrate with what we already have?]
```

**Anti-patterns to avoid**:
- Only considering 1 option (not a decision, it's a justification)
- Comparing a great option with obviously bad ones (straw man)
- Ignoring the "do nothing" option when it's viable
- Not considering maintenance burden and team familiarity

### D — DECIDE (Choose with Justification)

State the decision clearly:

```markdown
### Decision

**Chosen**: Option B — <Name>

**Primary reason**: [One sentence — the decisive factor]

**Trade-offs accepted**:
- [We accept that X will be harder because Y is more important]
- [We accept the risk of Z because mitigation M is available]

**Rejected alternatives**:
- Option A rejected because: [specific reason]
- Option C rejected because: [specific reason]
```

**Decision principles** (when alternatives are close):
1. **Prefer reversibility** — Choose the option easiest to change later
2. **Prefer simplicity** — Choose the option with less code/configuration
3. **Prefer familiarity** — Choose what the team knows (unless compelling reason)
4. **Prefer boring technology** — Proven beats cutting-edge for production
5. **Prefer less dependencies** — Each dependency is a liability
6. **Prefer convention** — Follow framework conventions over custom solutions

### A — ACT (Implement Incrementally)

Plan the implementation:

```markdown
### Implementation Plan

1. [First step — smallest verifiable change]
2. [Second step — builds on first]
3. [Third step — and so on]

**Verification between steps**:
- After step 1: [what to check]
- After step 2: [what to check]
- After step 3: [what to check]
```

Key ACT principles:
- Implement incrementally (each step is verifiable)
- Run tests between steps (catch issues early)
- If a step reveals the decision was wrong, STOP and re-evaluate
- Don't over-commit — build the minimum viable implementation first

### R — REPORT (Document and Communicate)

Document the decision:

```markdown
### Report

**Decision documented in**: devforge/memory/decisions/ADR-XXX-<slug>.md
**Patterns updated**: [if applicable]
**Lessons noted**: [if applicable]

**Impact on existing code**: [List of files/modules affected]

**Next steps**:
- [ ] [Action item 1]
- [ ] [Action item 2]

**Review criteria** (how we'll know this was right):
- [Metric or signal to watch]
- [Timeline for evaluation]
```

## Output Template

When RADAR is applied, produce this complete record:

```markdown
---
type: radar-decision
date: YYYY-MM-DD
topic: <decision-topic>
agents: [architect]
decision: <chosen-option-name>
adr: ADR-XXX (if created)
---

# RADAR: <Decision Topic>

## R — Context
[Structured context summary]

## A — Alternatives

### Option A: <Name>
[Pros, Cons, Risk, Effort, Reversibility]

### Option B: <Name>
[Pros, Cons, Risk, Effort, Reversibility]

### Option C: <Name> (if applicable)
[Pros, Cons, Risk, Effort, Reversibility]

## D — Decision
[Chosen option + justification + trade-offs]

## A — Implementation Plan
[Ordered steps with verification]

## R — Report
[Documentation + next steps + review criteria]
```

## Quick RADAR (for minor decisions)

For smaller decisions that don't warrant a full ADR but benefit from structured thinking:

```markdown
**RADAR Quick**: <topic>
- Options: A (<name>) vs B (<name>)
- Chosen: B — because [one sentence reason]
- Trade-off: [what we give up]
- Reversible: yes/no
```

Quick RADAR is appropriate for:
- Choosing between two UI component libraries for a single use
- Selecting pagination style (offset vs cursor)
- Choosing between inline styles and CSS module for one component
- Deciding on test structure (describe nesting vs flat)

Full RADAR is required for:
- Anything that creates a new ADR
- Anything that changes the stack
- Anything that affects > 3 files
- Anything that other developers will need to follow
