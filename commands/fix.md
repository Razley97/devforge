---
name: fix
description: "[devforge] Correccion sistematica de bugs: reproduce, root cause, fix, test, verify"
argument-hint: "<scope>"
allowed-tools: [Read, Write, Edit, Grep, Glob, Bash, Agent]
---
# /fix <issue> — Systematic Bug Fix

Fix a bug using structured methodology: reproduce → root cause → fix → test → verify.

## Workflow

### Phase 1: Reproduce (QA Agent)

1. Understand the reported bug (user description, error message, stacktrace)
2. Identify the affected code area (search codebase for relevant files)
3. Read the relevant code to understand the current behavior
4. Identify the expected behavior vs actual behavior
5. Formulate a hypothesis for the root cause

### Phase 2: Root Cause Analysis

1. Trace the code path from input to output
2. Identify WHERE the behavior diverges from expected
3. Identify WHY (not just WHAT) — the root cause, not the symptom
4. Determine if this is:
   - Logic error (wrong condition, wrong calculation)
   - Data error (missing validation, wrong type)
   - State error (race condition, stale state)
   - Integration error (API contract mismatch, wrong URL)
   - Configuration error (wrong env var, missing config)

### Phase 3: Fix (Frontend/Backend/Fullstack Agent)

1. Implement the **minimal fix** — change only what's necessary
2. Do NOT refactor surrounding code — that's a separate /refactor
3. Do NOT add new features — that's a separate /feature
4. Ensure the fix addresses the ROOT CAUSE, not just the symptom

### Phase 4: Test (QA Agent)

1. Write a regression test that:
   - Reproduces the bug (test FAILS without the fix)
   - Passes WITH the fix
   - Prevents this specific bug from recurring
2. Run the full test suite — verify no regressions

### Phase 5: FORGE Assessment (QA Agent)

Run FORGE with layers F + R only:
- **F (Functionality)**: Bug is fixed, regression test passes
- **R (Resilience)**: Fix doesn't introduce new vulnerabilities or fragile code

### Phase 6: Commit

```
fix(<scope>): <description of what was broken>

Root cause: <one sentence explaining why it broke>
Fix: <one sentence explaining the fix approach>
Regression test: <test name>
```

## Rules

1. ALWAYS identify root cause BEFORE fixing — don't just patch symptoms
2. ALWAYS write a regression test — bugs that recur are unacceptable
3. NEVER refactor during a bug fix — keep the diff minimal
4. NEVER add features during a bug fix — one concern per commit
5. Run full test suite after fix — verify zero regressions
6. If root cause is unclear, add logging/tracing first, then fix
7. If the bug reveals a design flaw, create a tech-debt item for future refactoring
