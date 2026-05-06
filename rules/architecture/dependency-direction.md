# Rule: Dependencies Point Inward

## Statement
Module dependencies must follow the dependency rule: outer layers depend on inner layers, never the reverse.

```
UI → Application → Domain → Infrastructure
(never the reverse)
```

## Rationale
Correct dependency direction enables:
- Testing layers independently
- Replacing infrastructure without changing business logic
- Understanding code without knowing implementation details

## Enforcement
- FORGE assessment: O layer checks import direction
- Architecture audit: dependency graph analysis
- ESLint: `import/no-restricted-paths` (configure per project)

## Examples
```typescript
// GOOD: Service imports from domain types
import { User } from '@/domain/user';

// BAD: Domain imports from database implementation
import { PrismaClient } from '@prisma/client'; // Should not be in domain layer
```
