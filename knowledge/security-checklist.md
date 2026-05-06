# Security Checklist

OWASP Top 10 (2025) compliance checklist for web applications.

## A01: Broken Access Control

- [ ] Every endpoint requires authentication (unless explicitly public)
- [ ] Every resource access checks authorization (user can only access their data)
- [ ] Admin endpoints protected by role check middleware
- [ ] CORS configured with specific origins (never wildcard in production)
- [ ] JWT validated (not just decoded) on every request
- [ ] Tokens have expiration and are refreshed properly
- [ ] Logout invalidates server-side session/token

## A02: Cryptographic Failures

- [ ] Passwords hashed with bcrypt (cost >= 12) or argon2
- [ ] HTTPS enforced (HSTS header with min 1 year max-age)
- [ ] Sensitive data encrypted at rest when required
- [ ] No custom crypto implementations (use well-known libraries)
- [ ] Random values use crypto-secure generators
- [ ] API keys in headers, never in URLs

## A03: Injection

- [ ] SQL: Parameterized queries everywhere (no string concatenation)
- [ ] XSS: User content escaped before rendering
- [ ] XSS: No `dangerouslySetInnerHTML` / `v-html` with user input
- [ ] Command injection: No shell execution with user input
- [ ] Path traversal: File paths validated, `..` sequences blocked
- [ ] Template injection: No user input in server-side templates

## A04: Insecure Design

- [ ] Rate limiting on authentication endpoints
- [ ] Account lockout after repeated failures
- [ ] Business logic validated server-side (not client-only)
- [ ] Multi-step processes tracked server-side

## A05: Security Misconfiguration

- [ ] Debug mode disabled in production
- [ ] Stack traces not exposed to users
- [ ] Security headers configured (CSP, X-Content-Type-Options, etc.)
- [ ] Unnecessary endpoints/features disabled
- [ ] Default credentials changed

## A06: Vulnerable Components

- [ ] `npm audit` / `pip audit` shows no high/critical vulnerabilities
- [ ] Lock file committed and used in CI
- [ ] Dependencies reviewed before adding
- [ ] Unused dependencies removed

## A07: Authentication Failures

- [ ] Password minimum complexity enforced
- [ ] Generic error messages (don't reveal if email exists)
- [ ] Session invalidated on logout
- [ ] MFA available for sensitive operations
- [ ] Password reset tokens are single-use and time-limited

## A08: Software and Data Integrity

- [ ] CI/CD pipeline protected with branch rules
- [ ] `npm ci` (not `npm install`) in CI
- [ ] No `eval()` or `new Function()` with user input
- [ ] Webhook signatures verified
- [ ] Subresource integrity for CDN scripts

## A09: Logging and Monitoring

- [ ] Auth events logged (login, logout, failures)
- [ ] Authorization failures logged
- [ ] Sensitive data NOT in logs (passwords, tokens, PII)
- [ ] Request ID in all log entries
- [ ] Log injection prevented (sanitize user input in logs)

## A10: SSRF

- [ ] User-provided URLs validated against allowlist
- [ ] Internal network access blocked for user-initiated requests
- [ ] URL schemes restricted (http/https only)

## Security Headers

```
Content-Security-Policy: default-src 'self'; script-src 'self'
Strict-Transport-Security: max-age=31536000; includeSubDomains
X-Content-Type-Options: nosniff
X-Frame-Options: DENY
Referrer-Policy: strict-origin-when-cross-origin
Permissions-Policy: camera=(), microphone=(), geolocation=()
```
