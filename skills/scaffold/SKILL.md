---
name: scaffold
description: Generate project structure and boilerplate for supported stacks
version: 1.0.0
---

# Project Scaffold

## When to Use

- Initializing a new project from scratch
- Adding a new feature module to an existing project
- Creating standard directory structure

## Supported Stacks

See `knowledge/stack-catalog.md` for full details on each stack's structure.

## Scaffold Types

### 1. Full Project Scaffold (`/init` or new project)

Generate a complete project structure for the detected/selected stack.

**Next.js (App Router)**:
```
project-name/
├── src/
│   ├── app/
│   │   ├── layout.tsx           # Root layout with metadata
│   │   ├── page.tsx             # Home page
│   │   ├── loading.tsx          # Global loading UI
│   │   ├── error.tsx            # Global error boundary
│   │   ├── not-found.tsx        # 404 page
│   │   └── api/
│   │       └── health/route.ts  # Health check endpoint
│   ├── components/
│   │   └── ui/                  # Shared UI primitives
│   ├── features/                # Feature modules
│   ├── lib/
│   │   ├── db.ts                # Database client
│   │   ├── auth.ts              # Auth utilities
│   │   └── utils.ts             # Shared utilities
│   └── types/                   # Global type definitions
├── public/                      # Static assets
├── tests/                       # E2E tests (Playwright)
├── .env.example                 # Environment template
├── next.config.ts
├── tailwind.config.ts
├── tsconfig.json
├── package.json
└── README.md
```

**FastAPI (Python)**:
```
project-name/
├── src/
│   ├── api/
│   │   └── v1/
│   │       ├── endpoints/
│   │       │   └── health.py
│   │       └── router.py
│   ├── core/
│   │   ├── config.py            # pydantic-settings
│   │   ├── security.py
│   │   └── logging.py
│   ├── models/                  # SQLAlchemy models
│   ├── schemas/                 # Pydantic schemas
│   ├── services/                # Business logic
│   ├── db/
│   │   ├── session.py
│   │   └── migrations/
│   └── main.py                  # FastAPI app entry
├── tests/
│   ├── conftest.py
│   └── api/
├── alembic.ini
├── pyproject.toml
├── .env.example
└── README.md
```

**Express/Fastify (Node.js API)**:
```
project-name/
├── src/
│   ├── features/                # Feature modules
│   │   └── health/
│   │       ├── routes.ts
│   │       └── routes.test.ts
│   ├── middleware/
│   │   ├── auth.ts
│   │   ├── errorHandler.ts
│   │   ├── requestId.ts
│   │   └── validate.ts
│   ├── config/
│   │   └── index.ts
│   ├── db/
│   │   └── client.ts
│   ├── types/
│   ├── app.ts
│   └── server.ts
├── tests/
│   └── helpers.ts
├── .env.example
├── tsconfig.json
├── package.json
└── README.md
```

### 2. Module Scaffold (feature within existing project)

When adding a new feature module to an existing project:

#### Step 1: Detect Stack
Read `devforge/memory/capabilities/stack.md` and existing code.

#### Step 2: Create Feature Directory

**TypeScript (React/Next.js/Express)**:
```
src/features/<feature-name>/
├── components/          # UI components (if frontend)
│   └── index.ts
├── hooks/               # Custom hooks (React) / composables (Vue)
│   └── index.ts
├── schemas.ts           # Validation schemas (Zod)
├── service.ts           # Business logic
├── routes.ts            # API routes (if backend)
├── actions.ts           # Server Actions (if Next.js App Router)
├── types.ts             # Feature types
├── __tests__/           # Tests
└── index.ts             # Public API (barrel export)
```

**Python (FastAPI)**:
```
src/<feature_name>/
├── endpoints.py         # Route handlers
├── service.py           # Business logic
├── schemas.py           # Pydantic models
├── models.py            # SQLAlchemy models
├── repository.py        # Data access (if complex)
└── tests/
    ├── test_endpoints.py
    └── test_service.py
```

**Go**:
```
internal/<feature>/
├── handler.go           # HTTP handlers
├── service.go           # Business logic
├── repository.go        # Data access
├── model.go             # Domain models
├── handler_test.go
└── service_test.go
```

#### Step 3: Generate Boilerplate

Create minimal, typed files that follow project conventions. Each file should:
- Have correct imports for the project's framework
- Export named entities (not default)
- Include type annotations (TypeScript types, Python type hints, Go interfaces)
- Be ready to extend
- Include a co-located test file with at least one placeholder test

## Rules

1. ALWAYS match existing project conventions (naming, structure, style)
2. NEVER create files that duplicate existing functionality
3. Keep boilerplate minimal — just enough structure to start
4. Include type annotations from the start
5. Create barrel exports (index.ts) for clean imports in TypeScript projects
6. Include `.env.example` for any new environment variables needed
7. ALWAYS include a health check endpoint in full project scaffolds
8. ALWAYS generate at least one test file with the scaffold
