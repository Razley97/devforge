---
name: perf-audit
description: Performance audit covering bundle size, query efficiency, Core Web Vitals, and runtime performance
version: 1.0.0
---

# Performance Audit

## When to Use

- Before deploying to production
- When users report slowness
- As part of /audit performance
- After adding significant new functionality
- When bundle size increases significantly

## Audit Areas

### 1. Bundle Analysis (Frontend)

Check:
- Total bundle size (gzipped)
- Individual chunk sizes
- Largest dependencies
- Duplicate packages
- Tree-shaking effectiveness

Commands:
```bash
# Next.js
npx @next/bundle-analyzer
# Vite
npx vite-bundle-visualizer
# General
npx bundlephobia <package-name>   # Check package size before adding
```

Thresholds:
- Total JS: < 200KB gzipped (warn), < 500KB (fail)
- Single chunk: < 100KB gzipped
- Individual dependency: > 50KB gzipped requires justification

### 2. Database Query Analysis

**N+1 Detection Pattern** — scan for these code patterns:
```
# Loop with query inside (N+1)
for .* in .*:
  .*\.(find|get|query|select|fetch)\(

# JavaScript/TypeScript
for\s*\(.*of.*\)\s*\{[^}]*await\s+\w+\.(find|get|query)

# Python
for\s+\w+\s+in\s+\w+:.*\n\s+.*\.(get|filter|query|execute)

# Go
for.*range.*{.*\n.*\.Query\(|\.Find\(
```

**EXPLAIN ANALYZE** — run on suspicious queries:
```sql
EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
<suspicious query here>;

-- Red flags to check:
-- Seq Scan on tables > 10K rows → add index
-- Nested Loop with actual rows >> estimated → stale statistics
-- Sort with external disk merge → increase work_mem or add index
-- Hash Join with large build side → ensure smaller table is build input
```

Scan code for:
- N+1 patterns (loop with query inside) — use regex patterns above
- Missing pagination on list queries (endpoint returns all rows)
- SELECT * usage (`findMany()` without `select:`)
- Missing indexes (cross-reference WHERE/JOIN columns with schema/migrations)
- Unoptimized joins (joining large tables without proper indexes)

### 3. Runtime Performance

Check for:
- Unnecessary re-renders (React DevTools Profiler)
- Memory leaks (uncleared listeners, timers, subscriptions)
- Blocking operations in request handlers (sync fs, CPU-heavy computation)
- Missing caching for repeated operations
- Missing debounce/throttle on frequent events

```typescript
// Memory leak detection patterns
// BAD: Event listener without cleanup
useEffect(() => {
  window.addEventListener('resize', handler)
  // Missing cleanup!
}, [])

// GOOD: Cleanup on unmount
useEffect(() => {
  window.addEventListener('resize', handler)
  return () => window.removeEventListener('resize', handler)
}, [])

// BAD: setInterval without clearInterval
useEffect(() => {
  setInterval(poll, 5000) // Leaks!
}, [])
```

### 4. Asset Optimization

Check for:
- Unoptimized images (no next/image, no lazy loading, no srcset)
- Missing font optimization (no font-display: swap, no preload, no subsetting)
- Missing code splitting (large pages not lazy-loaded, no dynamic imports)
- Third-party scripts blocking render (no async/defer)

### 5. Lighthouse Audit (Automated)

```bash
# Run Lighthouse CI in headless mode
npx lighthouse <url> \
  --output=json \
  --output-path=./perf-report.json \
  --chrome-flags="--headless --no-sandbox" \
  --only-categories=performance

# Key metrics to extract:
# - First Contentful Paint (FCP)
# - Largest Contentful Paint (LCP)
# - Total Blocking Time (TBT)
# - Cumulative Layout Shift (CLS)
# - Speed Index
```

**Pass/Fail Thresholds**:
| Metric | Pass | Warn | Fail |
|--------|------|------|------|
| Performance Score | >= 90 | 50-89 | < 50 |
| LCP | < 2.5s | 2.5-4s | > 4s |
| TBT | < 200ms | 200-600ms | > 600ms |
| CLS | < 0.1 | 0.1-0.25 | > 0.25 |

## Output

```markdown
# Performance Audit Report

## Bundle
- Total size: XXX KB gzipped (PASS/WARN/FAIL)
- Largest dependencies: [list with sizes]
- Duplicate packages: [list]
- Tree-shaking issues: [list]

## Database
- N+1 patterns found: X [file:line for each]
- Missing pagination: X endpoints [file:line for each]
- Missing indexes: X columns
- EXPLAIN ANALYZE results: [for flagged queries]

## Runtime
- Memory leak risks: X [file:line for each]
- Missing optimizations: X
- Blocking operations: X [file:line for each]

## Assets
- Unoptimized images: X
- Font issues: X
- Missing code splitting: X

## Lighthouse Score
- Performance: XX/100
- LCP: X.Xs | TBT: Xms | CLS: X.XX

## Priority Actions
1. [Critical] N+1 query in UserService.getAll() → use eager loading (file:line)
2. [High] Bundle size 450KB → lazy-load chart library (file:line)
3. [Medium] Missing debounce on search input (file:line)
```
