---
name: feature
description: "[devforge] Construir feature completa con workflow multi-agente"
argument-hint: "<scope>"
allowed-tools: [Read, Write, Edit, Grep, Glob, Bash, Agent]
---
# /feature <name> — Build Complete Feature

Build a complete feature with multi-agent workflow: design → implement → test → quality gate.

## Workflow

### Phase 1: Discovery (Architect Agent)

Ask the user structured questions to understand the feature:

**Round 1 — What and Why**:
- What does this feature do? (user-facing behavior description)
- Who uses it? (user roles, personas)
- What triggers it? (user action, schedule, event, API call)
- What's the expected output/result?

**Round 2 — Technical Context**:
- Does similar functionality already exist in the codebase?
- What data does this need? (existing models? new models? external data?)
- External integrations needed? (third-party APIs, auth providers, file storage)
- Performance requirements? (realtime, batch, cached, heavy computation)

**Round 3 — Auto-generate Acceptance Criteria**:
Based on answers, generate Gherkin acceptance criteria:
```gherkin
Feature: <feature-name>
  Scenario: <happy-path>
    Given <precondition>
    When <action>
    Then <expected-result>
```
Ask user to confirm or adjust.

### Phase 2: Design (Architect Agent)

1. Check `devforge/memory/decisions/` for relevant ADRs
2. Check `devforge/memory/patterns/` for adopted patterns
3. Apply RADAR protocol if feature requires a significant decision
4. Produce **Feature Spec** with:
   - Architecture: pattern, data model, API contract, components
   - Implementation Plan: ordered list of files to create/modify with agent assignment
   - Risks and mitigations

### Phase 3: Implementation (Frontend/Backend/Fullstack Agent)

Based on the Implementation Plan:

1. Determine agent: If touches <= 5 files across layers → fullstack. Otherwise → frontend + backend separately.
2. Implement in dependency order: DB migration → Models → Services → API → UI
3. Follow Feature Spec contracts exactly
4. Follow project conventions (detected from existing code)

### Phase 4: Testing (QA Agent)

1. Generate tests from acceptance criteria (Gherkin → test cases)
2. Generate unit tests for new functions/components
3. Generate integration tests for new API endpoints
4. Run all tests and report results

### Phase 5: Quality Gate (QA Agent)

1. Run FORGE assessment on all changed files
2. Report verdict: FORGED | TEMPERED | RAW
3. If RAW: list action items and iterate (go back to Phase 3 for fixes)
4. If TEMPERED: list warnings, proceed with documentation
5. If FORGED: proceed to commit

### Phase 6: Commit (Conductor)

1. Generate conventional commit message:
   ```
   feat(<scope>): <description>

   - <key change 1>
   - <key change 2>

   Acceptance criteria: <number> scenarios covered
   FORGE: <verdict>
   ```
2. Persist any ADRs created during design
3. Update `devforge/memory/patterns/` if new pattern introduced
4. Report final summary to user

## Rules

1. **Rule of 3 Agents**: Every /feature MUST involve architect + implementer + qa
2. **Feature Spec is mandatory**: No implementation without a spec from architect
3. **FORGE is mandatory**: No commit without quality assessment
4. **Memory-first**: Always check decisions/patterns/lessons before designing
5. If feature turns out more complex than expected, tell the user and suggest splitting into smaller features
