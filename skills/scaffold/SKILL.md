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

## Module Scaffold Protocol

When adding a new feature module to an existing project:

### Step 1: Detect Stack
Read `devforge/memory/capabilities/stack.md` and existing code.

### Step 2: Create Feature Directory

```
src/features/<feature-name>/
├── components/          # UI components (if frontend)
│   └── index.ts
├── hooks/               # Custom hooks (React) / composables (Vue)
│   └── index.ts
├── schemas.ts           # Validation schemas (Zod/Pydantic)
├── service.ts           # Business logic
├── routes.ts            # API routes (if backend)
├── types.ts             # Feature types
├── __tests__/           # Tests
└── index.ts             # Public API (barrel export)
```

### Step 3: Generate Boilerplate

Create minimal, typed files that follow project conventions. Each file should:
- Have correct imports
- Export named entities (not default)
- Include TypeScript types
- Be ready to extend

## Rules

1. ALWAYS match existing project conventions (naming, structure, style)
2. NEVER create files that duplicate existing functionality
3. Keep boilerplate minimal — just enough structure to start
4. Include TypeScript types from the start
5. Create barrel exports (index.ts) for clean imports
