# Rule: No Secrets in Code

## Statement
API keys, passwords, tokens, connection strings, and any credentials must NEVER appear in source code. Use environment variables exclusively.

## Rationale
Secrets in code get committed to git history, which is nearly impossible to fully purge. Even in private repos, this is a security risk.

## Enforcement
- FORGE assessment: R layer automatically FAILS if patterns detected
- Pre-commit hook: scan for common secret patterns
- CI: secret scanning (GitHub Secret Scanning, gitleaks, trufflehog)

## Patterns to Detect
```
API_KEY = "sk-..."
password = "..."
token = "eyJ..."
DATABASE_URL = "postgres://user:pass@..."
AWS_SECRET_ACCESS_KEY = "..."
```

## Correct Approach
```typescript
// Read from environment
const apiKey = process.env.STRIPE_API_KEY;
if (!apiKey) throw new Error('STRIPE_API_KEY not configured');
```
