# Rule: Validate All External Input

## Statement
Every piece of data entering the system from outside (user input, API responses, file uploads, URL parameters) must be validated with a schema before processing.

## Rationale
Unvalidated input is the root cause of injection attacks (SQL, XSS, command), data corruption, and application crashes.

## Enforcement
- FORGE assessment: R layer FAILS if controllers/handlers process unvalidated input
- Code review: security agent checks all input paths

## Implementation
```typescript
// Use schema validation at the boundary
const schema = z.object({
  name: z.string().min(1).max(200).trim(),
  email: z.string().email(),
});

// Validate before any processing
const result = schema.safeParse(req.body);
if (!result.success) return res.status(400).json({ error: result.error });
```
