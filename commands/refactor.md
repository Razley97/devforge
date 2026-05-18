---
name: refactor
description: "[devforge] Refactoring guiado sin cambiar comportamiento"
argument-hint: "<scope>"
allowed-tools: [Read, Write, Edit, Grep, Glob, Bash, Agent]
---
# /refactor <scope> — Guided Refactoring

Improve code structure without changing behavior: analyze → plan → execute → verify.

## Workflow

### Phase 1: Analysis (Architect Agent)

1. Read the target code and its dependencies
2. Identify code smells:
   - Long functions (> 50 lines)
   - Large files (> 300 lines)
   - Code duplication (> 2 occurrences)
   - Deep nesting (> 3 levels)
   - God objects (class/module doing too many things)
   - Feature envy (function using more of another module's data)
   - Shotgun surgery (one change requires editing many files)
   - Primitive obsession (using primitives instead of domain types)
   - Long parameter lists (> 3 parameters)
3. Prioritize: which smells cause the most pain?
4. Choose refactoring strategy

### Phase 2: Plan (Architect Agent)

Create a step-by-step refactoring plan where each step:
- Makes ONE structural change
- Preserves ALL existing behavior
- Is independently verifiable (tests pass after each step)

```markdown
## Refactoring Plan

### Step 1: Extract <function> from <file>
- From: src/services/userService.ts (lines 45-92)
- To: src/services/validation/validateUserInput.ts
- Verify: run tests

### Step 2: Replace inline validation with extracted function
- Files: src/services/userService.ts, src/services/orderService.ts
- Verify: run tests

### Step 3: Add type for validation result
- Create: src/types/ValidationResult.ts
- Update: validateUserInput, validateOrderInput
- Verify: run tests + type check
```

### Phase 3: Execute (Frontend/Backend/Fullstack Agent)

For each step in the plan:
1. Make the structural change
2. Run tests — they MUST pass
3. If tests fail, undo the step and investigate
4. Move to next step only when current step is green

### Phase 4: Verify (QA Agent)

1. Run full test suite — zero regressions
2. Run FORGE assessment (layers O + R + G):
   - **O (Organization)**: Structure improved? Smells reduced?
   - **R (Resilience)**: No new fragility introduced?
   - **G (Growth-ready)**: Code is easier to extend now?
3. Compare before/after metrics (lines per function, cyclomatic complexity, duplication)

### Phase 5: Commit

```
refactor(<scope>): <what was restructured>

Changes:
- Extracted <X> from <Y>
- Reduced <metric> from <before> to <after>
- No behavior change

FORGE: O=PASS, R=PASS, G=PASS
```

## Common Refactoring Patterns

| Smell | Refactoring | Steps |
|-------|-------------|-------|
| Long function | Extract Function | Identify cohesive block → extract → name clearly → pass params |
| Large file | Extract Module | Identify responsibility → move to new file → update imports |
| Duplication | Extract + Share | Identify common logic → extract to shared util → replace usages |
| Deep nesting | Early Return | Convert nested ifs to guard clauses with early returns |
| God object | Split by Responsibility | Identify distinct concerns → split into focused classes/modules |
| Primitive obsession | Introduce Domain Type | Create value object/type → replace primitives → add validation |
| Long param list | Introduce Parameter Object | Group related params into config/options object |

## Rules

1. **NEVER change behavior during refactoring** — if you find a bug, create a /fix
2. **ALWAYS verify between steps** — run tests after each structural change
3. **ALWAYS plan before executing** — know all steps upfront
4. **ALWAYS keep each step small** — easier to verify and revert if needed
5. Tests must pass before AND after every step
6. If you can't refactor without changing tests, the tests are testing implementation — note this
7. If a step breaks tests unexpectedly, STOP and analyze — don't force it
