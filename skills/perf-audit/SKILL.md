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

Scan code for:
- N+1 patterns (loop with query inside)
- Missing pagination on list queries
- SELECT * usage
- Missing indexes (cross-reference with schema)
- Unoptimized joins

### 3. Runtime Performance

Check for:
- Unnecessary re-renders (React DevTools Profiler)
- Memory leaks (uncleared listeners, timers, subscriptions)
- Blocking operations in request handlers
- Missing caching for repeated operations
- Missing debounce/throttle on frequent events

### 4. Asset Optimization

Check for:
- Unoptimized images (no next/image, no lazy loading)
- Missing font optimization (no font-display: swap, no preload)
- Missing code splitting (large pages not lazy-loaded)
- Third-party scripts blocking render

## Output

```markdown
# Performance Audit Report

## Bundle
- Total size: XXX KB gzipped
- Largest dependencies: [list]
- Recommendations: [list]

## Database
- N+1 patterns found: X
- Missing pagination: X endpoints
- Missing indexes: X columns
- Recommendations: [list]

## Runtime
- Memory leak risks: X
- Missing optimizations: X
- Recommendations: [list]

## Assets
- Unoptimized images: X
- Font issues: X
- Recommendations: [list]

## Priority Actions
1. [Critical] ...
2. [High] ...
3. [Medium] ...
```
