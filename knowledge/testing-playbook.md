# Testing Playbook

Strategic guide for what to test, how to test, and at what level.

## Testing Pyramid

```
        /  E2E  \         5-10 tests: Critical user journeys
       /----------\
      / Integration \      20-30% of tests: API, DB, component with data
     /----------------\
    /    Unit Tests     \   60-70% of tests: Functions, hooks, components
   /--------------------\
```

## What to Test at Each Level

### Unit Tests
**Target**: Pure functions, utility functions, hooks/composables, reducers, validators
**Speed**: < 10ms per test
**Mocking**: Mock external dependencies, keep business logic real
**Coverage goal**: 80%+ for business logic modules

Test:
- Input/output mapping (given X, returns Y)
- Edge cases (null, empty, boundary values, large inputs)
- Error conditions (invalid input, missing data)
- State transitions (reducer actions, hook state changes)

Don't test:
- Simple getters/setters with no logic
- Framework behavior (React rendering, Express routing)
- Third-party library internals

### Integration Tests
**Target**: API endpoints, database queries, component + API interaction
**Speed**: 50-500ms per test
**Mocking**: Mock external services, use real DB (test instance)
**Coverage goal**: All API endpoints, all critical queries

Test:
- Request → Response cycle (correct status, body, headers)
- Validation rejection (malformed input returns 400)
- Auth enforcement (missing/invalid token returns 401/403)
- Database operations (create, read, update, delete correctly)
- Component rendering with mock API data

Don't test:
- Individual database queries in isolation (test through service)
- Component styling (use visual regression tools)

### E2E Tests
**Target**: Critical user journeys from browser
**Speed**: 2-10s per test
**Mocking**: Nothing — test the real system
**Coverage goal**: 5-15 tests covering critical flows

Test:
- Sign up / Sign in / Sign out
- Core business flow (create order, submit form, complete workflow)
- Error recovery (network failure, invalid submission)

Don't test:
- Every possible user path (combinatorial explosion)
- Edge cases (handle at unit/integration level)
- Visual layout (use visual regression tools)

## Naming Convention

```
should <expected behavior> when <condition>
```

Good:
- `should return user when ID exists`
- `should throw NotFoundError when user ID is invalid`
- `should disable submit button when form is submitting`
- `should redirect to login when token is expired`

Bad:
- `test1`, `works correctly`, `handles edge case`
- `should call the function` (tests implementation, not behavior)

## Mocking Strategy

### What to Mock
- External HTTP APIs (use MSW for frontend, nock/MSW for backend)
- Date/time (`vi.setSystemTime`)
- Random values (`vi.spyOn(Math, 'random')`)
- File system operations
- Email/SMS services

### What NOT to Mock
- Your own code (if you're mocking your service to test your controller, the test is too shallow)
- Database in integration tests (use test database)
- Domain logic (the whole point is to test the real thing)

### Mock Hierarchy
```
Prefer:
1. No mock (real implementation)
2. Fake (in-memory implementation of interface)
3. Stub (returns fixed values)
4. Spy (records calls, delegates to real)
5. Mock (programmed expectations) — use sparingly
```

## Test Data Management

### Factories (preferred)
```typescript
function createUser(overrides?: Partial<User>): User {
  return {
    id: randomUUID(),
    name: 'Test User',
    email: `test-${randomUUID().slice(0, 8)}@example.com`,
    role: 'user',
    createdAt: new Date().toISOString(),
    ...overrides,
  };
}
```

### Database Cleanup
```typescript
// Option 1: Transaction rollback (fastest)
beforeEach(async () => {
  await db.begin();
});
afterEach(async () => {
  await db.rollback();
});

// Option 2: Truncate tables (reliable)
afterEach(async () => {
  await db.truncate(['users', 'orders']);
});
```

## When to Write Tests

- **Before fixing a bug**: Write the failing test first, then fix
- **During feature development**: Write alongside implementation
- **After refactoring**: Verify existing tests still pass
- **Before merging**: FORGE assessment checks coverage

## Coverage Targets

| Code Type | Target | Rationale |
|-----------|--------|-----------|
| Business logic | 90%+ | Core value, must be reliable |
| API handlers | 80%+ | System boundary, many edge cases |
| UI components | 70%+ | Rendering + basic interaction |
| Utilities | 90%+ | Used everywhere, must be solid |
| Configuration | 50%+ | Mostly static, low risk |
| Generated code | 0% | Don't test generated code |
