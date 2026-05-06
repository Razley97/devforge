# Feature Spec Template

```markdown
---
type: feature-spec
date: YYYY-MM-DD
feature: <feature-name>
agents: [architect]
status: draft | approved
---

# Feature Spec: <Feature Name>

## Summary
<What the feature does, who uses it, why it's needed>

## Acceptance Criteria

```gherkin
Feature: <feature-name>

  Scenario: <happy-path>
    Given <precondition>
    When <action>
    Then <expected-result>

  Scenario: <edge-case>
    Given <precondition>
    When <action>
    Then <expected-result>

  Scenario: <error-case>
    Given <precondition>
    When <action>
    Then <expected-result>
```

## Architecture

### Data Model
<New/modified models with fields and types>

### API Contract
<New/modified endpoints with request/response schemas>

### UI Components
<New/modified components with state management approach>

## Implementation Plan

| Order | File | Action | Agent | Description |
|-------|------|--------|-------|-------------|
| 1 | ... | create | backend | ... |
| 2 | ... | modify | backend | ... |
| 3 | ... | create | frontend | ... |
| 4 | ... | create | qa | ... |

## Design Decisions
<Reference any ADRs created during RADAR>

## Risks
<What could go wrong and mitigation>

## Out of Scope
<What this feature does NOT include>
```
