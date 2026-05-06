# Rule: Pagination Required for List Endpoints

## Statement
Every API endpoint that returns a list of items must implement pagination. Default page size: 20. Maximum page size: 100. Unbounded list queries are forbidden.

## Rationale
Unbounded queries are the most common cause of performance degradation. A table with 10 rows today will have 10,000 tomorrow. Pagination prevents memory exhaustion, slow responses, and database overload.

## Examples

Bad:
```typescript
// Returns ALL users — will eventually crash
app.get('/api/users', async (req, res) => {
  const users = await db.user.findMany()
  res.json(users)
})
```

Good (Offset-based):
```typescript
app.get('/api/users', async (req, res) => {
  const page = Math.max(1, parseInt(req.query.page as string) || 1)
  const limit = Math.min(100, Math.max(1, parseInt(req.query.limit as string) || 20))
  const offset = (page - 1) * limit

  const [users, total] = await Promise.all([
    db.user.findMany({ skip: offset, take: limit, orderBy: { createdAt: 'desc' } }),
    db.user.count(),
  ])

  res.json({
    data: users,
    meta: { page, limit, total, totalPages: Math.ceil(total / limit) },
  })
})
```

Good (Cursor-based — for large datasets):
```typescript
app.get('/api/events', async (req, res) => {
  const limit = Math.min(100, parseInt(req.query.limit as string) || 20)
  const cursor = req.query.cursor as string | undefined

  const events = await db.event.findMany({
    take: limit + 1,
    ...(cursor && { cursor: { id: cursor }, skip: 1 }),
    orderBy: { createdAt: 'desc' },
  })

  const hasMore = events.length > limit
  if (hasMore) events.pop()

  res.json({
    data: events,
    meta: { hasMore, nextCursor: hasMore ? events[events.length - 1].id : null },
  })
})
```

## When to Use Each

| Strategy | Best For | Avoid When |
|----------|----------|------------|
| Offset-based | Small datasets (<100K), UI with page numbers | Large datasets (slow COUNT), real-time data |
| Cursor-based | Large datasets, infinite scroll, real-time feeds | Need "jump to page 50", need total count cheaply |

## Enforcement
- FORGE E-layer: FAIL if list endpoint lacks pagination
- Backend agent: must add pagination to every findMany/find/list query
- Code review: reject PRs with unbounded list queries
