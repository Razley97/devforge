---
name: doc-gen
description: Documentation generation skill. Produces API docs, component docs, architecture docs, setup guides, and changelogs.
version: 1.0.0
---

# Doc Gen — Documentation Generation

## When to Use

- When `/doc` command is invoked
- When architect or conductor requests documentation as part of a workflow
- After completing a feature or release

## Documentation Types

### 1. API Documentation (`/doc api`)

**Input**: Route files, schema files, controller files
**Output**: API reference with endpoints, request/response schemas, auth requirements

**Protocol**:
1. Scan route/controller files for endpoint definitions
2. Extract request schemas (Zod, Pydantic, decorators)
3. Extract response types from service returns
4. Document auth requirements per endpoint
5. Generate in OpenAPI-aligned Markdown format

**Output Format**:
```markdown
# API Reference

## Authentication
All endpoints require Bearer token unless marked as Public.

## Endpoints

### Users

#### GET /api/v1/users
List all users (paginated).

**Auth**: Required (role: admin)
**Query Parameters**:
| Param | Type | Default | Description |
|-------|------|---------|-------------|
| page | number | 1 | Page number |
| limit | number | 20 | Items per page (max 100) |

**Response 200**:
```json
{
  "data": [{ "id": "string", "name": "string", "email": "string" }],
  "meta": { "page": 1, "limit": 20, "total": 45 }
}
```

**Errors**: 401 Unauthorized, 403 Forbidden
```

### 2. Component Documentation (`/doc components`)

**Input**: Component files, prop types, stories
**Output**: Component catalog with props table, usage examples, variants

**Protocol**:
1. Scan component directories for exported components
2. Extract props/types from TypeScript interfaces
3. Extract default values and required status
4. Look for existing stories or examples
5. Generate component reference

**Output Format**:
```markdown
# Components

## Button

A versatile button component with multiple variants.

**Props**:
| Prop | Type | Default | Required | Description |
|------|------|---------|----------|-------------|
| variant | 'primary' \| 'secondary' \| 'ghost' | 'primary' | No | Visual style |
| size | 'sm' \| 'md' \| 'lg' | 'md' | No | Size |
| disabled | boolean | false | No | Disabled state |
| onClick | () => void | - | Yes | Click handler |
| children | ReactNode | - | Yes | Button content |

**Usage**:
```tsx
<Button variant="primary" size="lg" onClick={handleSubmit}>
  Save Changes
</Button>
```

**Accessibility**: Renders as `<button>`, supports keyboard activation, disabled state announced to screen readers.
```

### 3. Architecture Documentation (`/doc architecture`)

**Input**: Project structure, ADRs, Feature Specs, stack.md
**Output**: Architecture overview with diagrams, decisions, patterns

**Protocol**:
1. Read `devforge/memory/capabilities/stack.md`
2. Read all `devforge/memory/decisions/ADR-*.md`
3. Read all `devforge/memory/patterns/*.md`
4. Analyze project structure (directories, entry points, dependencies)
5. Generate architecture document

**Output Format**:
```markdown
# Architecture Overview

## Stack
[From stack.md]

## System Context
[High-level description of what the system does and who uses it]

## Component Diagram
```
[Client] → [Next.js Frontend] → [API Routes] → [Service Layer] → [PostgreSQL]
                                       ↓
                                 [Redis Cache]
```

## Key Decisions
| ADR | Decision | Date | Status |
|-----|----------|------|--------|
| ADR-001 | PostgreSQL over MongoDB | 2025-01-15 | Accepted |

## Adopted Patterns
[From patterns/ memory]

## Data Model
[Key entities and relationships]
```

### 4. Setup Guide (`/doc setup`)

**Input**: package.json, .env.example, docker-compose.yml, README
**Output**: Step-by-step development environment setup

**Protocol**:
1. Detect package manager and runtime requirements
2. Read environment variable requirements
3. Read Docker/database requirements
4. Read any existing setup documentation
5. Generate complete setup guide

### 5. Changelog (`/doc changelog`)

**Input**: Git log with conventional commits
**Output**: Formatted changelog grouped by type

**Protocol**:
1. Read git log since last tag/release
2. Parse conventional commits
3. Group by type (Features, Fixes, Breaking Changes)
4. Format with links to commits

## Rules

1. Documentation must be accurate — never document something that doesn't exist
2. Always read the actual code before documenting — don't guess types or behaviors
3. Include code examples that actually work (copy from tests when available)
4. Document edge cases and limitations, not just happy paths
5. Keep documentation DRY — reference other docs instead of duplicating
6. Use consistent formatting (tables for props/params, code blocks for examples)
7. Timestamp all generated documentation
8. Mark auto-generated sections so manual edits aren't overwritten
