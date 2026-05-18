---
name: doc
description: "[devforge] Generar documentacion tecnica desde el codebase"
argument-hint: "<scope>"
allowed-tools: [Read, Write, Edit, Grep, Glob, Bash, Agent]
---
# /doc <scope> — Generate Technical Documentation

Generate accurate technical documentation from the codebase.

## Scopes

### `/doc api`
Generate API documentation from route handlers:
- List all endpoints with method, path, auth requirement
- Document request/response schemas (from Zod/Pydantic)
- Document error responses
- Generate OpenAPI spec if applicable

### `/doc components`
Generate component documentation:
- List all exported components with props
- Document component hierarchy
- Show usage examples
- Note accessibility features

### `/doc architecture`
Generate architecture documentation:
- System overview diagram (mermaid)
- Module dependency map
- Data flow diagrams
- Technology stack summary
- Design patterns in use

### `/doc setup`
Generate setup documentation:
- Prerequisites (Node version, DB, etc.)
- Installation steps
- Environment variables needed
- Development commands
- Common troubleshooting

### `/doc changelog`
Generate changelog from git history:
- Parse conventional commits since last tag
- Group by type (features, fixes, breaking changes)
- Include PR references if available

## Rules

1. Documentation MUST be accurate — generated from actual code, not guessed
2. Keep it concise — developers read docs when stuck, not for fun
3. Include examples — show don't tell
4. Update don't duplicate — modify existing docs, don't create parallel ones
