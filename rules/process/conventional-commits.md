# Rule: Conventional Commits

## Statement
All commits must follow the Conventional Commits specification.

## Format
```
<type>(<scope>): <description>
```

## Types
feat, fix, refactor, test, docs, style, perf, ci, chore, revert

## Enforcement
- Git hooks: commitlint
- CI: commit message validation
- FORGE assessment: part of commit phase

## Rationale
Enables automatic changelog generation, semantic versioning, and clear git history.
