---
name: api-gen
description: Generate complete API endpoints with validation, error handling, tests, and documentation
version: 1.0.0
---

# API Generator

## When to Use

- Creating new REST/GraphQL endpoints
- Creating CRUD operations for a resource
- Adding new operations to existing resources
- Generating API contracts and documentation

## Input Required

1. **Resource name**: Singular form (e.g., `user`, `order`, `product`)
2. **Operations**: list | get | create | update | delete | custom actions
3. **Fields/Schema**: Data model for the resource
4. **Auth requirements**: public | authenticated | role-based
5. **Relations**: Other resources this relates to

## Generation Protocol

### Step 1: Detect Stack and Conventions

```
1. Read devforge/memory/capabilities/stack.md
2. Identify backend framework:
   - Express/Fastify/NestJS → Node.js patterns
   - FastAPI/Django → Python patterns
   - Gin/Echo → Go patterns
   - ASP.NET → .NET patterns
3. Read existing API code to match:
   - Route file organization
   - Validation approach
   - Error handling pattern
   - Response format
   - Authentication middleware
4. Read devforge/memory/decisions/ for API design ADRs
```

### Step 2: Generate Validation Schema

```typescript
// Node.js with Zod
// src/features/<resource>/schemas.ts

import { z } from 'zod';

export const create<Resource>Schema = z.object({
  name: z.string().min(1).max(200).trim(),
  email: z.string().email(),
  role: z.enum(['user', 'admin']).default('user'),
  metadata: z.record(z.string()).optional(),
});

export const update<Resource>Schema = create<Resource>Schema.partial();

export const list<Resource>QuerySchema = z.object({
  page: z.coerce.number().int().min(1).default(1),
  pageSize: z.coerce.number().int().min(1).max(100).default(20),
  sort: z.enum(['createdAt', 'name', 'email']).default('createdAt'),
  order: z.enum(['asc', 'desc']).default('desc'),
  search: z.string().max(200).optional(),
});

export type Create<Resource>Payload = z.infer<typeof create<Resource>Schema>;
export type Update<Resource>Payload = z.infer<typeof update<Resource>Schema>;
export type List<Resource>Query = z.infer<typeof list<Resource>QuerySchema>;
```

```python
# Python with Pydantic
# src/features/<resource>/schemas.py

from pydantic import BaseModel, EmailStr, Field
from typing import Optional, Literal
from datetime import datetime

class Create<Resource>Request(BaseModel):
    name: str = Field(min_length=1, max_length=200)
    email: EmailStr
    role: Literal["user", "admin"] = "user"

class Update<Resource>Request(BaseModel):
    name: Optional[str] = Field(None, min_length=1, max_length=200)
    email: Optional[EmailStr] = None
    role: Optional[Literal["user", "admin"]] = None

class <Resource>Response(BaseModel):
    id: str
    name: str
    email: str
    role: str
    created_at: datetime
    updated_at: datetime

class PaginatedResponse(BaseModel):
    data: list[<Resource>Response]
    meta: PaginationMeta
```

### Step 3: Generate Service Layer

```typescript
// src/features/<resource>/service.ts

export class <Resource>Service {
  constructor(private db: Database) {}

  async list(query: List<Resource>Query) {
    const { page, pageSize, sort, order, search } = query;
    const offset = (page - 1) * pageSize;

    const where = search
      ? { OR: [
          { name: { contains: search, mode: 'insensitive' } },
          { email: { contains: search, mode: 'insensitive' } },
        ]}
      : {};

    const [items, total] = await Promise.all([
      this.db.<resource>.findMany({
        where,
        orderBy: { [sort]: order },
        skip: offset,
        take: pageSize,
        select: { id: true, name: true, email: true, role: true, createdAt: true },
      }),
      this.db.<resource>.count({ where }),
    ]);

    return {
      data: items,
      meta: {
        page,
        pageSize,
        total,
        totalPages: Math.ceil(total / pageSize),
      },
    };
  }

  async getById(id: string) {
    const item = await this.db.<resource>.findUnique({ where: { id } });
    if (!item) throw new NotFoundError('<Resource>', id);
    return item;
  }

  async create(payload: Create<Resource>Payload) {
    // Check uniqueness constraints
    const existing = await this.db.<resource>.findUnique({
      where: { email: payload.email },
    });
    if (existing) throw new ConflictError('Email already in use');

    return this.db.<resource>.create({ data: payload });
  }

  async update(id: string, payload: Update<Resource>Payload) {
    await this.getById(id); // Verify exists
    return this.db.<resource>.update({ where: { id }, data: payload });
  }

  async delete(id: string) {
    await this.getById(id); // Verify exists
    await this.db.<resource>.delete({ where: { id } });
  }
}
```

### Step 4: Generate Route Handler

```typescript
// src/features/<resource>/routes.ts

import { Router } from 'express';
import { authenticate, authorize } from '@/middleware/auth';
import { validate } from '@/middleware/validate';

const router = Router();

// GET /api/v1/<resources>
router.get('/',
  authenticate,
  validate({ query: list<Resource>QuerySchema }),
  async (req, res) => {
    const result = await <resource>Service.list(req.query);
    res.json(result);
  }
);

// GET /api/v1/<resources>/:id
router.get('/:id',
  authenticate,
  async (req, res) => {
    const item = await <resource>Service.getById(req.params.id);
    res.json({ data: item });
  }
);

// POST /api/v1/<resources>
router.post('/',
  authenticate,
  authorize('admin'),
  validate({ body: create<Resource>Schema }),
  async (req, res) => {
    const item = await <resource>Service.create(req.body);
    res.status(201).json({ data: item });
  }
);

// PATCH /api/v1/<resources>/:id
router.patch('/:id',
  authenticate,
  validate({ body: update<Resource>Schema }),
  async (req, res) => {
    const item = await <resource>Service.update(req.params.id, req.body);
    res.json({ data: item });
  }
);

// DELETE /api/v1/<resources>/:id
router.delete('/:id',
  authenticate,
  authorize('admin'),
  async (req, res) => {
    await <resource>Service.delete(req.params.id);
    res.status(204).send();
  }
);

export { router as <resource>Router };
```

### Step 5: Generate Tests

```typescript
// src/features/<resource>/__tests__/<resource>.integration.test.ts

describe('<Resource> API', () => {
  // Setup: test DB, seed data, auth tokens

  describe('GET /api/v1/<resources>', () => {
    it('returns paginated list', async () => { ... });
    it('filters by search query', async () => { ... });
    it('returns 401 without auth', async () => { ... });
  });

  describe('GET /api/v1/<resources>/:id', () => {
    it('returns single resource', async () => { ... });
    it('returns 404 for non-existent id', async () => { ... });
  });

  describe('POST /api/v1/<resources>', () => {
    it('creates resource with valid data', async () => { ... });
    it('returns 400 for invalid data', async () => { ... });
    it('returns 409 for duplicate unique fields', async () => { ... });
    it('returns 403 for non-admin user', async () => { ... });
  });

  describe('PATCH /api/v1/<resources>/:id', () => {
    it('updates resource partially', async () => { ... });
    it('returns 404 for non-existent id', async () => { ... });
  });

  describe('DELETE /api/v1/<resources>/:id', () => {
    it('deletes resource', async () => { ... });
    it('returns 404 for non-existent id', async () => { ... });
  });
});
```

## Generated File Structure

```
src/features/<resource>/
├── schemas.ts           # Validation schemas (Zod/Pydantic)
├── service.ts           # Business logic
├── routes.ts            # HTTP handlers
├── types.ts             # TypeScript types
├── __tests__/
│   └── <resource>.integration.test.ts
└── index.ts             # Public API
```

## Rules

1. ALWAYS validate ALL inputs with schema at the controller level
2. ALWAYS paginate list endpoints (default 20, max 100)
3. ALWAYS return consistent response format (data + meta or error)
4. ALWAYS use correct HTTP status codes
5. ALWAYS include integration tests for every endpoint
6. ALWAYS add authentication middleware (unless explicitly public)
7. NEVER expose internal IDs — use UUIDs for public identifiers
8. NEVER return sensitive fields (password, tokens) in responses
9. NEVER use SELECT * — specify fields explicitly
10. NEVER skip error handling — every endpoint has proper error responses
