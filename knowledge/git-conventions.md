# Git Conventions

Standard git workflow for DevForge projects.

## Conventional Commits

```
<type>(<scope>): <description>

[optional body]

[optional footer]
```

### Types

| Type | When |
|------|------|
| `feat` | New feature for the user |
| `fix` | Bug fix |
| `refactor` | Code change that doesn't fix a bug or add a feature |
| `test` | Adding or updating tests |
| `docs` | Documentation changes |
| `style` | Formatting, missing semicolons (no code change) |
| `perf` | Performance improvement |
| `ci` | CI/CD configuration changes |
| `chore` | Maintenance tasks (deps update, tooling) |
| `revert` | Revert a previous commit |

### Scope
The module or feature affected: `auth`, `users`, `orders`, `ui`, `api`, `db`

### Examples
```
feat(users): add user profile page with edit functionality
fix(auth): prevent token refresh loop on expired sessions
refactor(orders): extract validation logic to OrderValidator
test(users): add integration tests for PUT /api/v1/users/:id
perf(search): add database index on products.name column
ci: add Playwright E2E tests to CI pipeline
chore(deps): update next.js to 14.2.0
```

### Breaking Changes
```
feat(api)!: change pagination response format

BREAKING CHANGE: The `pagination` field in list responses is now `meta` with
different field names. See migration guide in docs/migration-v2.md.
```

## Branch Strategy

### GitFlow (for projects with releases)
```
main                           ← Production code, tagged releases
  └── develop                  ← Integration branch
       ├── feature/user-profile  ← New features
       ├── feature/order-history
       ├── fix/auth-token-loop   ← Bug fixes
       └── release/1.2.0        ← Release preparation
            └── hotfix/1.2.1    ← Production hotfixes
```

### Trunk-Based (for continuous deployment)
```
main                           ← Production code
  ├── feature/user-profile     ← Short-lived feature branches (< 2 days)
  ├── fix/auth-token-loop
  └── (no develop, no release branches)
```

### Branch Naming
```
feature/<short-description>    ← New features
fix/<short-description>        ← Bug fixes
refactor/<short-description>   ← Refactoring
chore/<short-description>      ← Maintenance
hotfix/<short-description>     ← Production emergency fixes
```

## PR Template

```markdown
## Description
[What this PR does and why]

## Type
- [ ] Feature
- [ ] Bug fix
- [ ] Refactoring
- [ ] Performance
- [ ] Documentation

## Changes
- [Key change 1]
- [Key change 2]

## Testing
- [ ] Unit tests added/updated
- [ ] Integration tests added/updated
- [ ] Manual testing performed

## FORGE Assessment
- Verdict: FORGED | TEMPERED | RAW
- Warnings (if TEMPERED): [list]

## Screenshots (if UI change)
[Before / After]
```

## Rules

1. NEVER force push to `main` or `develop`
2. NEVER commit secrets (API keys, passwords, tokens)
3. ALWAYS use conventional commits
4. ALWAYS squash merge feature branches (clean history)
5. ALWAYS delete branch after merge
6. Feature branches should live < 1 week (break into smaller PRs if needed)
