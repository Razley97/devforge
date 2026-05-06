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

Execute these regex patterns against the codebase (excluding `node_modules/`, `.git/`, `*.lock`):

```
# API Keys
/(sk|pk)[-_](live|test|prod)[-_][a-zA-Z0-9]{20,}/

# Generic secrets in assignments
/(password|passwd|secret|api_key|apikey|api_secret|auth_token)\s*[:=]\s*['"][^'"]{8,}['"]/i

# AWS credentials
/AKIA[0-9A-Z]{16}/
/aws_secret_access_key\s*[:=]\s*['"][^'"]+['"]/i

# Connection strings with credentials
/(postgres|mysql|mongodb|redis):\/\/[^:]+:[^@]+@/

# Private keys
/-----BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY-----/

# JWT tokens (hardcoded)
/eyJ[A-Za-z0-9_-]{10,}\.eyJ[A-Za-z0-9_-]{10,}\./

# Generic high-entropy strings (potential tokens)
/['"][a-zA-Z0-9+/]{40,}['"]/
```

**Pass/Fail**: Any match in non-test, non-example files → FAIL (Critical)
**Exclusions**: `*.test.*`, `*.spec.*`, `*.example`, `.env.example`, `*.md`

### 3. Code Pattern Scanning

Execute these regex patterns for vulnerability detection:

```
# A03: Injection — eval/Function with variables
/eval\s*\([^)]*\$|eval\s*\([^)]*\+/
/new\s+Function\s*\([^)]*\$|new\s+Function\s*\([^)]*\+/

# A03: SQL Injection — string concatenation in queries
/query\s*\(\s*['"`].*\$\{|query\s*\(\s*['"`].*\+\s*\w/
/execute\s*\(\s*f['"]|execute\s*\(\s*['"].*%s/

# A03: XSS — dangerous HTML insertion
/dangerouslySetInnerHTML\s*=\s*\{.*\}/
/v-html\s*=\s*['"](?!.*sanitize)/
/\.innerHTML\s*=(?!.*DOMPurify)/

# A07: CORS misconfiguration
/origin:\s*['"]?\*['"]?|Access-Control-Allow-Origin.*\*/
/credentials:\s*true.*origin:\s*true/

# A02: Missing auth on routes
/router\.(get|post|put|patch|delete)\s*\([^)]*(?!auth|protect|guard|require)/

# A04: Insecure deserialization
/JSON\.parse\s*\(\s*(?:req\.|request\.)/

# A08: Insecure randomness for security
/Math\.random\(\)/
```

**Severity mapping**:
| Pattern | OWASP | Severity |
|---------|-------|----------|
| eval/Function | A03 Injection | Critical |
| SQL concatenation | A03 Injection | Critical |
| innerHTML without sanitize | A03 XSS | High |
| Wildcard CORS | A07 | High |
| Missing auth on routes | A02 | High |
| Math.random for security | A08 | Medium |

### 4. Configuration Scanning

```
# Debug mode in production configs
/debug\s*[:=]\s*true|DEBUG\s*=\s*(1|true|yes)/

# Weak JWT configuration
/expiresIn:\s*['"]?\d{2,}d|algorithm.*HS256.*secret.{0,20}$/

# Missing security headers (check for absence)
# Verify presence of: helmet(), CSP, HSTS, X-Frame-Options

# Missing rate limiting
# Verify presence of: rateLimit, throttle, RateLimiter on auth endpoints
```

### 5. Remediation Workflow

When vulnerabilities are found:

```
1. CRITICAL → Block merge, fix immediately
   - Secret in code → rotate secret, add to .gitignore, use env vars
   - SQL injection → convert to parameterized query
   - eval() with user input → remove eval, use safe alternative

2. HIGH → Fix before deploy
   - XSS → add DOMPurify, remove v-html/innerHTML
   - Missing auth → add middleware
   - CORS wildcard → restrict to specific origins

3. MEDIUM → Fix within sprint
   - Math.random → use crypto.randomUUID()
   - Missing rate limiting → add rate limiter

4. LOW → Track in tech debt
   - Informational findings → document
```

## Output

```markdown
# Security Scan Report

## Summary
- Critical: X | High: X | Medium: X | Low: X
- Verdict: PASS (0 critical, 0 high) | WARN (0 critical, <=2 high) | FAIL (any critical or >2 high)

## Dependency Vulnerabilities
| Package | Severity | CVE | Fix Available | Action |
|---------|----------|-----|---------------|--------|

## Secret Detection
| File:Line | Pattern Matched | Confidence | Remediation |
|-----------|----------------|------------|-------------|

## Code Vulnerabilities
| File:Line | Category (OWASP) | Severity | Pattern | Fix |
|-----------|-------------------|----------|---------|-----|

## Configuration Issues
| File | Issue | Severity | Fix |
|------|-------|----------|-----|

## Remediation Plan
1. [CRITICAL] ... — Owner: ... — Deadline: immediate
2. [HIGH] ... — Owner: ... — Deadline: before deploy
3. [MEDIUM] ... — Owner: ... — Deadline: this sprint
```
