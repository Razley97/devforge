---
name: deploy
description: "[devforge] Deploy a ambiente con quality gates y verificacion"
argument-hint: "<scope>"
allowed-tools: [Read, Write, Edit, Grep, Glob, Bash, Agent]
---
# /deploy <env> — Deploy to Environment

Deploy with quality gates and verification.

## Environments

- `staging` — Pre-production environment for testing
- `production` — Live environment (requires explicit user confirmation)

## Workflow

### Phase 1: Pre-flight (QA Agent)

1. Run full test suite — all tests must pass
2. Run FORGE assessment on current branch
3. If FORGE is RAW: BLOCK deployment, list issues to fix
4. Check for uncommitted changes — warn if present
5. Check branch: staging deploys from develop, production from main

### Phase 2: Build (DevOps Agent)

1. Run production build command
2. Verify build succeeds without errors
3. Check bundle size (if frontend) — warn if significantly larger
4. Run build-time security checks (npm audit --production)

### Phase 3: Deploy (DevOps Agent)

For staging:
1. Deploy automatically
2. Run smoke tests

For production:
1. **Ask user for explicit confirmation** — never auto-deploy to production
2. Deploy with rollback plan ready
3. Run health checks

### Phase 4: Post-Deploy Verification (QA Agent)

1. Health check — verify the deployment is responding
2. Smoke tests — verify critical paths work
3. Report deployment status

## Output

```markdown
## Deployment: <env>

### Pre-flight
- Tests: 142 passing, 0 failing ✓
- FORGE: TEMPERED (1 warning: missing lazy load on images) ✓
- Branch: develop (correct for staging) ✓

### Build
- Build time: 32s ✓
- Bundle size: 245KB gzipped (no significant change) ✓
- Dependencies: 0 high/critical vulnerabilities ✓

### Deploy
- Environment: staging
- Status: SUCCESS
- URL: https://staging.example.com

### Post-Deploy
- Health check: 200 OK ✓
- Critical paths: all responsive ✓

### Next Steps
- Manual QA on staging environment
- When ready: /deploy production
```
