# Rule: No Wildcard CORS in Production

## Statement
CORS must never use `Access-Control-Allow-Origin: *` in production environments. Always specify explicit allowed origins.

## Rationale
Wildcard CORS allows any website to make authenticated requests to your API, enabling data theft via cross-origin attacks.

## Examples

Bad:
```typescript
app.use(cors({ origin: '*' }))
```

Good:
```typescript
app.use(cors({
  origin: process.env.ALLOWED_ORIGINS?.split(',') || ['https://myapp.com'],
  credentials: true,
}))
```

## Enforcement
- FORGE R-layer: FAIL if wildcard CORS detected in production config
- ESLint: custom rule or grep scan for `origin: '*'` or `'*'` in CORS config
- Security scan: pattern check for Access-Control-Allow-Origin with wildcard

## Alternatives
- Use environment-specific CORS config (wildcard OK in local dev only)
- Use a CORS allowlist loaded from env vars
