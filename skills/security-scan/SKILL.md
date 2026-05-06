---
name: security-scan
description: Automated security scanning for vulnerabilities, secrets, and OWASP compliance
version: 1.0.0
---

# Security Scan

## When to Use

- As part of /audit security
- Before deploying to production
- When adding authentication/authorization code
- When integrating external services
- As part of /review (security layer)

## Scan Types

### 1. Dependency Audit
```bash
npm audit --production     # Node.js
pip audit                  # Python
govulncheck ./...          # Go
dotnet list package --vulnerable  # .NET
```

### 2. Secret Scanning
Search codebase for patterns:
- API keys (sk-, pk-, api_key, apiKey)
- Passwords (password, passwd, secret)
- Tokens (token, bearer, jwt)
- Connection strings (postgres://, mysql://, mongodb://)
- AWS credentials (AKIA, aws_secret)
- Private keys (BEGIN RSA PRIVATE KEY, BEGIN OPENSSH PRIVATE KEY)

### 3. Code Pattern Scanning
- `eval()`, `new Function()` with variable input
- SQL string concatenation
- `innerHTML`, `v-html` with user data
- Missing input validation on endpoints
- Missing authentication middleware
- Overly permissive CORS

### 4. Configuration Scanning
- Debug mode in production configs
- Missing security headers
- Wildcard CORS origins
- Weak JWT secrets (< 256 bits)
- Missing rate limiting

## Output

```markdown
# Security Scan Report

## Summary
- Critical: X | High: X | Medium: X | Low: X

## Dependency Vulnerabilities
| Package | Severity | CVE | Fix |
|---------|----------|-----|-----|

## Secret Detection
| File:Line | Pattern | Action |
|-----------|---------|--------|

## Code Vulnerabilities
| File:Line | Category (OWASP) | Severity | Fix |
|-----------|-------------------|----------|-----|

## Configuration Issues
| File | Issue | Fix |
|------|-------|-----|

## Recommended Actions
1. [CRITICAL] ...
2. [HIGH] ...
```
