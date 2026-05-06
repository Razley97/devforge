# Rule: Security Headers Required

## Statement
All web applications must set security headers. Minimum required headers:
- `Content-Security-Policy` (CSP)
- `Strict-Transport-Security` (HSTS)
- `X-Content-Type-Options: nosniff`
- `X-Frame-Options: DENY` (or CSP frame-ancestors)
- `Referrer-Policy: strict-origin-when-cross-origin`

## Rationale
Security headers are a low-effort, high-impact defense layer. CSP prevents XSS, HSTS prevents downgrade attacks, X-Frame-Options prevents clickjacking.

## Examples

```typescript
// Express with helmet
import helmet from 'helmet'
app.use(helmet({
  contentSecurityPolicy: {
    directives: {
      defaultSrc: ["'self'"],
      scriptSrc: ["'self'"],
      styleSrc: ["'self'", "'unsafe-inline'"],
      imgSrc: ["'self'", "data:", "https:"],
    },
  },
  hsts: { maxAge: 31536000, includeSubDomains: true },
}))
```

```python
# FastAPI
from starlette.middleware import Middleware
from starlette.middleware.httpsredirect import HTTPSRedirectMiddleware

@app.middleware("http")
async def add_security_headers(request, call_next):
    response = await call_next(request)
    response.headers["X-Content-Type-Options"] = "nosniff"
    response.headers["X-Frame-Options"] = "DENY"
    response.headers["Referrer-Policy"] = "strict-origin-when-cross-origin"
    return response
```

## Enforcement
- FORGE R-layer: WARN if security headers middleware not detected
- Security audit: verify headers with curl or browser dev tools
- CI: automated header check in integration tests
