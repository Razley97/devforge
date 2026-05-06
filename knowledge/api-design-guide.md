# API Design Guide

## REST API Naming Conventions

### URL Structure
```
GET    /api/v1/users              — List users (paginated)
POST   /api/v1/users              — Create user
GET    /api/v1/users/:id          — Get user by ID
PUT    /api/v1/users/:id          — Full update user
PATCH  /api/v1/users/:id          — Partial update user
DELETE /api/v1/users/:id          — Delete user

GET    /api/v1/users/:id/orders   — List user's orders (nested)
POST   /api/v1/users/:id/orders   — Create order for user

POST   /api/v1/orders/:id/cancel  — Action (verb as last segment)
POST   /api/v1/auth/login         — Non-CRUD actions
POST   /api/v1/reports/generate   — Async operations
```

### Rules
1. **Plural nouns** for resources: `/users` not `/user`
2. **Lowercase with hyphens**: `/api/v1/order-items` not `/orderItems`
3. **Max 2 levels of nesting**: `/users/:id/orders` — never `/users/:id/orders/:orderId/items/:itemId`
4. **No verbs in URLs** except for actions: use HTTP methods instead
5. **Version in URL**: `/api/v1/` — not in headers (easier to test)

## Response Format

### Success (single item)
```json
{
  "data": {
    "id": "usr_123",
    "email": "user@example.com",
    "name": "John Doe",
    "createdAt": "2025-01-15T10:30:00Z"
  }
}
```

### Success (list with pagination)
```json
{
  "data": [
    { "id": "usr_123", "name": "John" },
    { "id": "usr_456", "name": "Jane" }
  ],
  "meta": {
    "page": 1,
    "limit": 20,
    "total": 45,
    "totalPages": 3
  }
}
```

### Success (cursor-based)
```json
{
  "data": [...],
  "meta": {
    "hasMore": true,
    "nextCursor": "eyJpZCI6MTAwfQ=="
  }
}
```

### Error
```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Email is required",
    "details": [
      { "field": "email", "message": "Required field" },
      { "field": "password", "message": "Must be at least 8 characters" }
    ]
  }
}
```

## Pagination

### Offset-Based (Simple)

```
GET /api/v1/users?page=2&limit=20&sort=createdAt&order=desc
```

Best for: small datasets (<100K rows), UIs with page numbers.

### Cursor-Based (Scalable)

```
GET /api/v1/events?limit=20&cursor=eyJjcmVhdGVkQXQiOiIyMDI1LTAxLTE1In0=
```

Best for: large datasets, infinite scroll, real-time feeds.

### Implementation Comparison

```typescript
// Offset — simple but slow for large offsets
const items = await db.item.findMany({
  skip: (page - 1) * limit,
  take: limit,
  orderBy: { createdAt: 'desc' },
})

// Cursor — consistent performance at any position
const items = await db.item.findMany({
  take: limit + 1,
  ...(cursor && { cursor: { id: decodeCursor(cursor) }, skip: 1 }),
  orderBy: { createdAt: 'desc' },
})
const hasMore = items.length > limit
if (hasMore) items.pop()
```

## Filtering and Sorting

```
GET /api/v1/products?category=electronics&minPrice=100&maxPrice=500&sort=-createdAt,name
```

### Implementation Pattern

```typescript
function buildFilters(query: Record<string, string>) {
  const where: Record<string, unknown> = {}

  if (query.category) where.category = query.category
  if (query.minPrice) where.price = { ...where.price, gte: parseFloat(query.minPrice) }
  if (query.maxPrice) where.price = { ...where.price, lte: parseFloat(query.maxPrice) }
  if (query.search) where.name = { contains: query.search, mode: 'insensitive' }
  if (query.status) where.status = { in: query.status.split(',') }

  return where
}

function buildSort(sort?: string) {
  if (!sort) return [{ createdAt: 'desc' }]

  return sort.split(',').map((field) => {
    const desc = field.startsWith('-')
    return { [field.replace('-', '')]: desc ? 'desc' : 'asc' }
  })
}
```

## API Versioning

### Strategy Comparison

| Strategy | Example | Pros | Cons |
|----------|---------|------|------|
| URL path | `/api/v1/users` | Simple, visible, cacheable | URL changes on version bump |
| Query param | `/api/users?version=1` | Easy to default | Easy to forget |
| Header | `Accept: application/vnd.api.v1+json` | Clean URLs | Hard to test, invisible |

**Recommendation**: URL path versioning (`/api/v1/`). It's the most visible, easiest to route, and simplest to test.

### When to Bump Version
- Removing a field from response → **breaking** → new version
- Renaming a field → **breaking** → new version
- Changing field type → **breaking** → new version
- Adding a required field to request → **breaking** → new version
- Adding optional field to request → **not breaking**
- Adding field to response → **not breaking**

### Deprecation Process
1. Add `Deprecation` header to old version responses
2. Document migration guide
3. Set sunset date (minimum 6 months for public APIs)
4. Monitor old version usage
5. Remove after sunset date

## Rate Limiting

### Response Headers
```
X-RateLimit-Limit: 100
X-RateLimit-Remaining: 95
X-RateLimit-Reset: 1672531200
Retry-After: 60
```

### Recommended Limits

| Endpoint Type | Limit | Window |
|--------------|-------|--------|
| Auth (login, register) | 5 | 1 minute |
| Password reset | 3 | 1 hour |
| General API (authenticated) | 100 | 1 minute |
| General API (anonymous) | 20 | 1 minute |
| File upload | 10 | 1 hour |
| Webhook delivery | 1000 | 1 minute |

## Idempotency

For non-GET operations that shouldn't be duplicated:

```typescript
// Client sends idempotency key
POST /api/v1/payments
Idempotency-Key: 550e8400-e29b-41d4-a716-446655440000

// Server middleware
async function idempotencyMiddleware(req, res, next) {
  const key = req.headers['idempotency-key']
  if (!key) return next()

  const cached = await redis.get(`idempotency:${key}`)
  if (cached) {
    const { statusCode, body } = JSON.parse(cached)
    return res.status(statusCode).json(body)
  }

  // Monkey-patch res.json to cache response
  const originalJson = res.json.bind(res)
  res.json = (body) => {
    redis.set(`idempotency:${key}`, JSON.stringify({
      statusCode: res.statusCode, body
    }), 'EX', 86400) // 24h TTL
    return originalJson(body)
  }
  next()
}
```

## Webhook Design

### Sending Webhooks

```typescript
async function sendWebhook(url: string, event: string, payload: unknown) {
  const timestamp = Date.now().toString()
  const body = JSON.stringify({ event, data: payload, timestamp })
  const signature = crypto
    .createHmac('sha256', WEBHOOK_SECRET)
    .update(`${timestamp}.${body}`)
    .digest('hex')

  const response = await fetch(url, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'X-Webhook-Signature': `sha256=${signature}`,
      'X-Webhook-Timestamp': timestamp,
    },
    body,
    signal: AbortSignal.timeout(10000), // 10s timeout
  })

  if (!response.ok) {
    // Queue for retry with exponential backoff
    await retryQueue.add('webhook-retry', { url, event, payload, attempt: 1 })
  }
}
```

### Receiving Webhooks

```typescript
function verifyWebhookSignature(req: Request): boolean {
  const signature = req.headers['x-webhook-signature'] as string
  const timestamp = req.headers['x-webhook-timestamp'] as string

  // Prevent replay attacks (reject if > 5 min old)
  if (Math.abs(Date.now() - parseInt(timestamp)) > 300000) return false

  const expected = crypto
    .createHmac('sha256', WEBHOOK_SECRET)
    .update(`${timestamp}.${JSON.stringify(req.body)}`)
    .digest('hex')

  return crypto.timingSafeEqual(Buffer.from(signature.replace('sha256=', '')), Buffer.from(expected))
}
```

## File Upload Pattern

```typescript
import multer from 'multer'
import { S3Client, PutObjectCommand } from '@aws-sdk/client-s3'
import { getSignedUrl } from '@aws-sdk/s3-request-presigner'

// Option 1: Presigned URL (recommended for large files)
app.post('/api/v1/uploads/presign', requireAuth, async (req, res) => {
  const { filename, contentType } = req.body
  const key = `uploads/${req.user.id}/${crypto.randomUUID()}-${filename}`

  const command = new PutObjectCommand({
    Bucket: process.env.S3_BUCKET,
    Key: key,
    ContentType: contentType,
    ContentLength: req.body.size, // enforce max size
  })

  const url = await getSignedUrl(s3Client, command, { expiresIn: 300 })
  res.json({ data: { uploadUrl: url, key } })
})

// Option 2: Direct upload (small files only, <10MB)
const upload = multer({
  limits: { fileSize: 10 * 1024 * 1024 },
  fileFilter: (req, file, cb) => {
    const allowed = ['image/jpeg', 'image/png', 'image/webp', 'application/pdf']
    cb(null, allowed.includes(file.mimetype))
  },
})

app.post('/api/v1/avatars', requireAuth, upload.single('avatar'), async (req, res) => {
  // Process and upload to S3
})
```

## HTTP Status Code Reference

| Code | Meaning | When to Use |
|------|---------|-------------|
| 200 | OK | Successful GET, PUT, PATCH, DELETE |
| 201 | Created | Successful POST that creates a resource |
| 204 | No Content | Successful DELETE with no response body |
| 400 | Bad Request | Invalid input, malformed JSON |
| 401 | Unauthorized | Missing or invalid authentication |
| 403 | Forbidden | Authenticated but insufficient permissions |
| 404 | Not Found | Resource doesn't exist |
| 409 | Conflict | Duplicate resource, version conflict |
| 422 | Unprocessable Entity | Valid JSON but business rule violation |
| 429 | Too Many Requests | Rate limit exceeded |
| 500 | Internal Server Error | Unexpected server failure |
| 502 | Bad Gateway | External service failure |
| 503 | Service Unavailable | Server overloaded or in maintenance |
