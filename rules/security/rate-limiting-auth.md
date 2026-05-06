# Rule: Rate Limiting on Authentication Endpoints

## Statement
All authentication endpoints (login, register, password reset, OTP verification) must have rate limiting. Recommended: max 5 attempts per IP per minute for login, max 3 per hour for password reset.

## Rationale
Without rate limiting, attackers can brute-force credentials, enumerate users, and abuse password reset flows. Rate limiting is the primary defense against credential stuffing attacks.

## Examples

Bad:
```typescript
router.post('/api/auth/login', loginHandler)
```

Good:
```typescript
const authLimiter = rateLimit({
  windowMs: 60 * 1000,
  max: 5,
  standardHeaders: true,
  legacyHeaders: false,
})
router.post('/api/auth/login', authLimiter, loginHandler)
```

## Enforcement
- FORGE R-layer: FAIL if auth endpoint has no rate limiter
- Security scan: check route definitions for auth paths without limiter middleware
- Deploy checklist: verify rate limiting is active in production

## Alternatives
- Application-level: express-rate-limit, fastapi-limiter, tollbooth (Go)
- Infrastructure-level: nginx rate limiting, API Gateway throttling, Cloudflare Rate Limiting
- Both layers recommended for defense-in-depth
