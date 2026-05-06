---
name: session-management
description: Internal skill for persisting workflow state across sessions
version: 1.0.0
---

# Session Management (Internal)

This skill is used internally by other skills and the conductor to persist workflow state.

## State Location

`.devforge/` directory (gitignored, local only):
```
.devforge/
├── registry.md          # Active/recent workflows
├── sessions/            # Session logs
│   └── YYYY-MM-DD-<id>.md
└── cache/               # Temporary analysis cache
```

## Registry Format

```markdown
# DevForge Active Workflows

## Active
| ID | Type | Feature | Status | Started | Last Updated |
|----|------|---------|--------|---------|--------------|
| wf-001 | /feature | user-profile | Phase 3: Implementation | 2026-05-06 | 2026-05-06 |

## Recently Completed
| ID | Type | Feature | Completed | Verdict |
|----|------|---------|-----------|---------|
| wf-000 | /fix | auth-loop | 2026-05-05 | FORGED |
```

## Session Log Format

```markdown
---
id: wf-001
type: /feature
feature: user-profile
started: 2026-05-06T10:00:00Z
---

## Phase 1: Discovery
- Status: completed
- Acceptance criteria: 5 scenarios defined

## Phase 2: Design
- Status: completed
- ADR created: ADR-005
- Feature Spec: approved

## Phase 3: Implementation
- Status: in-progress
- Files created: 3/7
- Last file: src/features/users/service.ts

## Resume Instructions
Continue from Phase 3, step 4: Create API route handler.
Next file: src/features/users/routes.ts
Context: Feature Spec at devforge/memory/decisions/feature-spec-user-profile.md
```

## Usage

- **On session start**: Check registry for active workflows, offer to resume
- **During workflow**: Update registry and session log at each phase transition
- **On completion**: Move from Active to Recently Completed, record FORGE verdict
- **On resume**: Read session log, continue from last recorded state
