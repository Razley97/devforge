---
name: refactor-engine
description: Guided refactoring with behavior preservation and continuous verification
version: 1.0.0
---

# Refactor Engine

## When to Use

- As part of /refactor command
- When FORGE assessment identifies O (Organization) issues
- When tech-debt items need resolution
- When code smells are identified in review

## Refactoring Catalog

### Extract Function
**Smell**: Function > 50 lines, or a block of code doing a distinct sub-task
**Steps**:
1. Identify the block to extract
2. Identify variables used (parameters) and produced (return value)
3. Create new function with descriptive name
4. Replace original block with function call
5. Run tests

### Extract Module
**Smell**: File > 300 lines, or file handles multiple responsibilities
**Steps**:
1. Identify distinct responsibility to extract
2. Create new file with appropriate name
3. Move related functions/classes/types
4. Update imports in all consumers
5. Run tests

### Replace Conditional with Polymorphism
**Smell**: Switch/if-else chain that handles different types/modes
**Steps**:
1. Identify the type/mode that drives the conditional
2. Create interface for the common behavior
3. Create implementation per type
4. Replace conditional with strategy/factory pattern
5. Run tests

### Introduce Parameter Object
**Smell**: Function has > 3 parameters
**Steps**:
1. Identify related parameters
2. Create a typed object/interface for them
3. Update function signature
4. Update all call sites
5. Run tests

### Remove Duplication
**Smell**: Same logic appears in > 2 places
**Steps**:
1. Identify the duplicated code
2. Determine the minimal shared abstraction
3. Extract to shared utility/function
4. Replace all occurrences
5. Run tests

### Simplify Nested Conditionals (Guard Clauses)
**Smell**: Deep nesting (> 3 levels of if/else)
**Steps**:
1. Identify the deepest branch (happy path)
2. Invert conditions for early returns (error/edge cases first)
3. Flatten the nesting
4. Run tests

## Protocol

For every refactoring step:

```
1. READ: Understand the current code completely
2. PLAN: Define the exact change (what moves where)
3. VERIFY (pre): Run tests — all must pass
4. CHANGE: Make ONE structural change
5. VERIFY (post): Run tests — all must still pass
6. COMMIT: If step is complete, document it
7. REPEAT: Next step only when current is green
```

**Critical Rule**: If tests fail after a change, UNDO and investigate. Never proceed with failing tests during refactoring.

## Output

After refactoring:

```markdown
## Refactoring Complete

### Changes Made
| Step | Action | From | To | Tests |
|------|--------|------|----|-------|
| 1 | Extract function | utils.ts:45-92 | validateInput.ts | PASS |
| 2 | Replace duplication | users.ts, orders.ts | shared/validation.ts | PASS |

### Metrics
- Functions > 50 lines: 3 → 0
- Code duplication: 2 instances → 0
- Files > 300 lines: 1 → 0

### FORGE Assessment (O + R + G)
- O: PASS (structure improved)
- R: PASS (no fragility introduced)
- G: PASS (tests maintained)
```
