# Rule: No `any` Types in TypeScript

## Statement
The `any` type is prohibited in TypeScript code. Use `unknown` with type guards, proper generics, or specific types instead.

## Rationale
`any` disables TypeScript's type checking, defeating the purpose of using TypeScript. It creates silent runtime errors that could have been caught at compile time.

## Enforcement
- TSConfig: `"strict": true` (enables `noImplicitAny`)
- ESLint: `@typescript-eslint/no-explicit-any: "error"`
- FORGE assessment: R layer fails if `any` is found in new code

## Alternatives
```typescript
// Instead of `any`, use:
unknown       // When you truly don't know the type (validate before use)
never         // For impossible states
Record<string, unknown>  // For unknown object shapes
Generic <T>   // For reusable functions
```
