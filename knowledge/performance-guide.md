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

### Database
- Index columns used in WHERE, JOIN, ORDER BY
- NEVER SELECT * — specify needed columns
- ALWAYS paginate (default 20, max 100)
- Use connection pooling
- Monitor slow queries (> 100ms)
- Use `EXPLAIN ANALYZE` for suspicious queries

### Caching
- HTTP cache headers for static assets (1 year)
- Stale-while-revalidate for semi-static content
- Redis/in-memory for frequent DB queries
- Invalidate cache on write (not time-based for critical data)

### API
- Compress responses (gzip/brotli)
- Set appropriate `Cache-Control` headers
- Use pagination for all list endpoints
- Batch related queries (DataLoader pattern)
- Background jobs for operations > 5 seconds

## Measurement Tools

- **Lighthouse**: Overall web performance audit
- **Chrome DevTools Performance**: Runtime profiling
- **Bundle Analyzer**: Package size analysis
- **Database EXPLAIN**: Query execution plans
- **Load Testing**: k6, Artillery for API load testing
