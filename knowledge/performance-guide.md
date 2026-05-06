# Performance Guide

Optimization strategies by area. Always measure before optimizing.

## Core Web Vitals Targets

| Metric | Good | Needs Improvement | Poor |
|--------|------|-------------------|------|
| LCP (Largest Contentful Paint) | < 2.5s | 2.5-4s | > 4s |
| INP (Interaction to Next Paint) | < 200ms | 200-500ms | > 500ms |
| CLS (Cumulative Layout Shift) | < 0.1 | 0.1-0.25 | > 0.25 |

## Frontend Performance

### Bundle Optimization
- Code split routes (dynamic imports)
- Tree-shake unused code (named exports, not default)
- Lazy load heavy components (modals, charts, editors)
- Compress with gzip/brotli
- Target: no single chunk > 100KB gzipped

### Image Optimization
- Use `next/image` or equivalent framework helper
- Serve WebP/AVIF formats
- Provide `srcset` for responsive images
- Lazy load below-fold images
- Set explicit `width` and `height` (prevent CLS)

### Font Optimization
- Use `font-display: swap`
- Preload critical fonts
- Subset to used characters
- Max 2-3 font files per page

### Rendering
- Server Components for static/data-fetching content
- Client Components only for interactivity
- Virtualize lists > 50 items
- Debounce search inputs (300ms)
- Throttle scroll/resize handlers (100ms)
- Use `requestAnimationFrame` for visual updates

## Backend Performance

### Database Query Optimization

```sql
-- EXPLAIN ANALYZE: Always use before optimizing
EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
SELECT u.id, u.name, COUNT(o.id) as order_count
FROM users u
LEFT JOIN orders o ON o.user_id = u.id
WHERE u.created_at > '2025-01-01'
GROUP BY u.id, u.name
ORDER BY order_count DESC
LIMIT 20;

-- Red flags in EXPLAIN output:
-- Seq Scan on large tables → needs index
-- Nested Loop with high row count → consider hash join
-- Sort with external merge → increase work_mem or add index
-- Rows estimated vs actual differ 10x+ → run ANALYZE
```

```typescript
// N+1 Detection Pattern — scan for loops with queries
// BAD: N+1 (1 query for users + N queries for posts)
const users = await db.user.findMany()
for (const user of users) {
  user.posts = await db.post.findMany({ where: { userId: user.id } })  // N+1!
}

// GOOD: Eager loading (2 queries total)
const users = await db.user.findMany({
  include: { posts: { select: { id: true, title: true }, take: 5 } },
})

// GOOD: DataLoader for GraphQL (batches into 1 query)
const postLoader = new DataLoader(async (userIds: string[]) => {
  const posts = await db.post.findMany({
    where: { userId: { in: userIds } },
  })
  return userIds.map(id => posts.filter(p => p.userId === id))
})
```

### Index Strategy

```sql
-- Index columns used in WHERE, JOIN, ORDER BY
CREATE INDEX idx_users_email ON users (email);
CREATE INDEX idx_orders_user_date ON orders (user_id, created_at DESC);

-- Partial indexes for common filters
CREATE INDEX idx_orders_active ON orders (status) WHERE status != 'cancelled';

-- Covering index (includes all selected columns, avoids table lookup)
CREATE INDEX idx_users_search ON users (name, email) INCLUDE (id, created_at);
```

### Caching Strategy (Redis)

```typescript
import Redis from 'ioredis'

const redis = new Redis(process.env.REDIS_URL)

// Cache-aside pattern
async function getUserById(id: string): Promise<User> {
  const cacheKey = `user:${id}`

  // 1. Check cache
  const cached = await redis.get(cacheKey)
  if (cached) return JSON.parse(cached)

  // 2. Fetch from DB
  const user = await db.user.findUnique({ where: { id } })
  if (!user) throw new NotFoundError('User', id)

  // 3. Write to cache (TTL: 5 minutes)
  await redis.set(cacheKey, JSON.stringify(user), 'EX', 300)
  return user
}

// Cache invalidation on write
async function updateUser(id: string, data: UpdateUserInput): Promise<User> {
  const user = await db.user.update({ where: { id }, data })
  await redis.del(`user:${id}`)  // Invalidate immediately
  return user
}

// Stale-while-revalidate for expensive queries
async function getLeaderboard(): Promise<LeaderboardEntry[]> {
  const cacheKey = 'leaderboard:global'
  const cached = await redis.get(cacheKey)

  if (cached) {
    // Return stale data immediately, refresh in background
    const data = JSON.parse(cached)
    const ttl = await redis.ttl(cacheKey)
    if (ttl < 60) {  // Less than 1 min left — refresh in background
      refreshLeaderboard().catch(console.error)
    }
    return data
  }

  return refreshLeaderboard()
}

async function refreshLeaderboard() {
  const data = await db.$queryRaw`...expensive query...`
  await redis.set('leaderboard:global', JSON.stringify(data), 'EX', 300)
  return data
}
```

### HTTP Cache Headers

```typescript
// Static assets — cache forever (use content hash in filename)
app.use('/assets', express.static('public', {
  maxAge: '1y',
  immutable: true,
}))

// API responses — short cache with revalidation
app.get('/api/v1/products', (req, res) => {
  res.set({
    'Cache-Control': 'public, max-age=60, stale-while-revalidate=300',
    'ETag': generateETag(data),
  })
  res.json({ data })
})

// Private user data — no shared cache
app.get('/api/v1/me', authenticate, (req, res) => {
  res.set('Cache-Control', 'private, no-cache')
  res.json({ data: req.user })
})
```

### API Performance

- Compress responses (gzip/brotli)
- Use pagination for all list endpoints (default 20, max 100)
- Batch related queries (DataLoader pattern for GraphQL)
- Background jobs for operations > 5 seconds
- Connection pooling (pool size = (CPU cores * 2) + disk spindles)

## Bundle Analysis

```bash
# Next.js — built-in bundle analysis
ANALYZE=true npm run build

# Vite — bundle visualizer
npx vite-bundle-visualizer

# Check package size before adding
npx bundlephobia react-datepicker
# or use https://bundlephobia.com

# Webpack bundle analyzer
npx webpack-bundle-analyzer stats.json
```

```typescript
// Dynamic imports for heavy dependencies
// BAD: Imported on every page load
import { Chart } from 'chart.js'

// GOOD: Lazy loaded only when needed
const ChartComponent = lazy(() => import('./ChartComponent'))

// GOOD: Dynamic import with explicit chunk name (Webpack)
const pdf = await import(/* webpackChunkName: "pdf" */ 'pdfjs-dist')

// Route-level code splitting (Next.js automatic, React Router manual)
const AdminPanel = lazy(() => import('./pages/AdminPanel'))
```

## Measurement Tools

| Tool | Purpose | When to Use |
|------|---------|-------------|
| **Lighthouse CLI** | Overall web performance audit | Pre-deploy, CI pipeline |
| **Chrome DevTools Performance** | Runtime profiling, flame chart | Debugging slow interactions |
| **Bundle Analyzer** | Package size analysis, duplicates | After adding dependencies |
| **EXPLAIN ANALYZE** | Database query execution plans | Slow queries (>100ms) |
| **k6 / Artillery** | API load testing | Pre-deploy for high-traffic endpoints |
| **React DevTools Profiler** | Component render analysis | Debugging re-render issues |
| **Web Vitals** | Real User Monitoring (RUM) | Production monitoring |

```bash
# Lighthouse CI (run in CI pipeline)
npx lighthouse https://myapp.com \
  --output=json --output-path=./lighthouse-report.json \
  --budget-path=./budget.json

# k6 load test
k6 run --vus 50 --duration 30s load-test.js
```
