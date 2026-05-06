# Rule: Error Boundaries Required for Pages and Routes

## Statement
Every page, route, or major feature boundary in a React/Next.js/Vue/Svelte application must have an error boundary. Unhandled errors must not crash the entire application.

## Rationale
Without error boundaries, a single component error crashes the entire React tree. Users see a white screen with no recovery path. Error boundaries isolate failures and provide fallback UI.

## Examples

### Next.js App Router
```typescript
// app/dashboard/error.tsx — automatic error boundary
'use client'

export default function Error({ error, reset }: { error: Error; reset: () => void }) {
  return (
    <div role="alert">
      <h2>Something went wrong</h2>
      <p>{error.message}</p>
      <button onClick={reset}>Try again</button>
    </div>
  )
}
```

### React (Class-based)
```typescript
class ErrorBoundary extends React.Component<Props, State> {
  state = { hasError: false }

  static getDerivedStateFromError() {
    return { hasError: true }
  }

  componentDidCatch(error: Error, info: React.ErrorInfo) {
    logger.error({ error: error.message, componentStack: info.componentStack })
  }

  render() {
    if (this.state.hasError) return this.props.fallback
    return this.props.children
  }
}
```

### Vue
```vue
<!-- ErrorBoundary.vue -->
<script setup>
import { onErrorCaptured, ref } from 'vue'
const error = ref(null)
onErrorCaptured((err) => { error.value = err; return false })
</script>
<template>
  <div v-if="error" role="alert">Something went wrong: {{ error.message }}</div>
  <slot v-else />
</template>
```

## Enforcement
- FORGE R-layer: WARN if new page/route lacks error boundary
- Code review: every route-level component should have error handling
- Next.js: verify `error.tsx` exists for each route group
