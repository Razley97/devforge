# Rule: Authentication Required on Protected Endpoints

## Statement
Every API endpoint that accesses user data or performs mutations must have explicit authentication middleware. Public endpoints must be explicitly marked as such.

## Rationale
Missing auth middleware is the #1 cause of broken access control (OWASP A01). Defaulting to "authenticated" prevents accidental exposure.

## Examples

Bad:
```typescript
router.get('/api/users/:id', getUserHandler)
```

Good:
```typescript
router.get('/api/users/:id', requireAuth, getUserHandler)
// OR explicitly public:
router.get('/api/health', /* public */ healthHandler)
```

## Enforcement
- FORGE R-layer: FAIL if new endpoint lacks auth middleware and is not marked public
- Code review: every route file must import and use auth middleware
- Architecture rule: prefer auth-by-default middleware with explicit opt-out for public routes

## Patterns
- Express/Fastify: `requireAuth` middleware on router or route level
- Next.js: `middleware.ts` with matcher config
- FastAPI: `Depends(get_current_user)` on route or router
- NestJS: `@UseGuards(AuthGuard)` on controller or method
