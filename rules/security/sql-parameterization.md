# Rule: SQL Parameterization Required

## Statement
All SQL queries must use parameterized queries or ORM methods. String concatenation or template literals with user input in SQL are strictly forbidden.

## Rationale
SQL injection remains in the OWASP Top 10 (A03). Parameterized queries are the only reliable defense. ORMs handle this automatically but raw queries need explicit parameterization.

## Examples

Bad:
```typescript
const user = await db.query(`SELECT * FROM users WHERE id = ${userId}`)
const user = await db.query(`SELECT * FROM users WHERE name = '${name}'`)
const user = await db.query("SELECT * FROM users WHERE id = " + id)
```

Good:
```typescript
// Parameterized query
const user = await db.query('SELECT * FROM users WHERE id = $1', [userId])

// ORM (always safe)
const user = await prisma.user.findUnique({ where: { id: userId } })

// Tagged template (Drizzle, Kysely)
const user = await sql`SELECT * FROM users WHERE id = ${userId}`
```

## Enforcement
- FORGE R-layer: FAIL if string concatenation detected in SQL context
- Security scan: grep for patterns like `query(\`...${` or `query("..." +`
- ESLint: no-sql-injection plugin or custom rule

## Scope
Applies to: raw SQL, query builders with raw mode, stored procedure calls, any direct database interaction outside ORM abstraction.
