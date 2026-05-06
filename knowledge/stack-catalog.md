# Stack Catalog

Reference guide for supported stacks. Agents use this to adapt their behavior to the project's technology.

## React / Next.js 15 (App Router)

### Structure
```
src/
  app/                    # Routes (file-based routing)
    layout.tsx            # Root layout
    page.tsx              # Home page
    loading.tsx           # Loading UI (Suspense boundary)
    error.tsx             # Error boundary
    not-found.tsx         # 404 page
    (auth)/               # Route group (no URL segment)
      login/page.tsx
    api/                  # API routes
      v1/
        users/route.ts
  features/               # Feature-based organization
    users/
      components/
      hooks/
      actions.ts          # Server Actions
      types.ts
  components/             # Shared UI components
    ui/                   # Primitives (Button, Input, Badge)
  lib/                    # Utilities, config, clients
  types/                  # Global types
```

### Conventions
- Server Components by default, `'use client'` only when needed (interactivity, browser APIs)
- Server Actions for mutations (`'use server'`)
- `useActionState` for form state management
- `<Suspense>` boundaries for streaming non-critical data
- TanStack Query for client-side server state (when RSC isn't sufficient)
- Zustand for global client state (when needed)
- Zod for validation (shared between server and client)
- CSS: Tailwind CSS with `cn()` utility (clsx + tailwind-merge)
- Parallel routes (`@modal/`) and intercepting routes for advanced layouts
- `next/image` with automatic optimization, `next/font` for zero-layout-shift fonts

### Commands
```bash
npm run dev          # Development server
npm run build        # Production build
npm run start        # Start production
npm run lint         # ESLint
npm run typecheck    # tsc --noEmit
npm test             # Vitest
npm run test:e2e     # Playwright
```

---

## Vue / Nuxt 3

### Structure
```
app/
  pages/                  # File-based routing
  components/             # Auto-imported components
  composables/            # Auto-imported composables
  layouts/                # Page layouts
  middleware/             # Route middleware
  plugins/               # Nuxt plugins
server/
  api/                   # Server API routes
  middleware/            # Server middleware
  utils/                # Server utilities
```

### Conventions
- Composition API exclusively (no Options API)
- `<script setup lang="ts">` in all components
- Auto-imports for components, composables, utils
- Pinia for global state
- `useFetch`/`useAsyncData` for data fetching
- VeeValidate + Zod for form validation
- UnoCSS or Tailwind for styling

---

## SvelteKit

### Structure
```
src/
  routes/                 # File-based routing
    +page.svelte          # Page component
    +page.server.ts       # Page load function
    +layout.svelte        # Layout
    api/                  # API routes
      +server.ts
  lib/
    components/           # Shared components
    features/            # Feature modules
    stores/              # Svelte stores
    server/              # Server-only code
```

### Conventions
- Svelte 5 runes (`$state`, `$derived`, `$effect`)
- `+page.server.ts` for server-side data loading
- Form actions for mutations
- Svelte stores for shared client state

---

## Express / Fastify (Node.js API)

### Structure
```
src/
  features/               # Feature-based organization
    users/
      routes.ts           # Route definitions
      service.ts          # Business logic
      repository.ts       # Data access (if complex)
      schemas.ts          # Zod validation schemas
      types.ts
      __tests__/
  middleware/              # Express/Fastify middleware
    auth.ts
    validate.ts
    errorHandler.ts
  config/                 # App configuration
  db/                     # Database client, migrations
  types/                  # Global types
  app.ts                  # Express/Fastify app setup
  server.ts               # Server entry point
```

### Conventions
- TypeScript strict mode
- Zod for request validation
- Central error handler middleware
- Structured logging (pino/winston)
- Layered: routes → services → repositories
- Jest or Vitest for testing + Supertest for HTTP tests

---

## Python / FastAPI

### Structure
```
src/
  api/
    v1/
      endpoints/
        users.py          # Route handlers
      dependencies.py     # Shared dependencies
  core/
    config.py             # Settings via pydantic-settings
    security.py           # Auth utilities
  models/
    user.py               # SQLAlchemy models
  schemas/
    user.py               # Pydantic schemas
  services/
    user_service.py       # Business logic
  db/
    session.py            # Database session
    migrations/           # Alembic migrations
  main.py                 # FastAPI app
```

### Conventions
- Pydantic for all schemas (request, response, config)
- SQLAlchemy 2.0 with async sessions
- Alembic for migrations
- `Depends()` for dependency injection
- pytest + httpx for testing
- Ruff for linting and formatting

---

## Go / Gin

### Structure
```
cmd/
  server/
    main.go               # Entry point
internal/
  handler/                # HTTP handlers
  service/                # Business logic
  repository/             # Data access
  model/                  # Domain models
  middleware/             # HTTP middleware
  config/                # Configuration
pkg/                      # Shared packages (if any)
migrations/               # Database migrations
```

### Conventions
- Standard project layout
- Interfaces defined by consumer, not provider
- Context propagation for cancellation
- Table-driven tests
- Go modules for dependency management
- sqlx or pgx for database access
- golang-migrate for migrations

---

## Astro

### Structure
```
src/
  pages/                  # File-based routing (.astro, .md, .mdx)
    index.astro           # Home page
    blog/
      [slug].astro        # Dynamic route
  layouts/                # Page layouts
    BaseLayout.astro
  components/             # UI components (.astro, .tsx, .vue, .svelte)
    Header.astro
    Counter.tsx           # React island (interactive)
  content/                # Content collections (Markdown/MDX)
    config.ts             # Collection schemas
    blog/
      post-1.md
  styles/                 # Global styles
  lib/                    # Utilities
public/                   # Static assets
astro.config.mjs
```

### Conventions
- **Island Architecture**: Static by default, `client:*` directives for interactivity
- `client:load` for immediately interactive, `client:visible` for lazy hydration
- Content Collections with Zod schemas for type-safe Markdown/MDX
- Supports React, Vue, Svelte, Solid components in the same project
- Built-in image optimization with `<Image />` component
- SSG by default, SSR opt-in per route with `export const prerender = false`

### Commands
```bash
npm run dev          # Development server
npm run build        # Static build (dist/)
npm run preview      # Preview production build
npx astro add react  # Add framework integration
```

---

## Remix / React Router v7

### Structure
```
app/
  routes/                 # File-based routing (flat or nested)
    _index.tsx            # Home page
    users.tsx             # /users layout
    users.$id.tsx         # /users/:id
  components/             # Shared components
  lib/                    # Utilities, clients
  models/                 # Data models / services
  root.tsx                # Root layout
  entry.client.tsx        # Client entry
  entry.server.tsx        # Server entry
public/                   # Static assets
```

### Conventions
- **Loader/Action pattern**: `loader()` for GET data, `action()` for mutations
- Progressive enhancement: forms work without JS
- `useLoaderData()` for type-safe data access
- `useFetcher()` for non-navigation mutations
- Nested routing with `<Outlet />` for layout composition
- Error boundaries per route with `ErrorBoundary` export

### Commands
```bash
npm run dev          # Development server
npm run build        # Production build
npm run start        # Start production server
npm run typecheck    # TypeScript check
```

---

## .NET / Minimal API

### Structure
```
src/
  Api/
    Endpoints/            # Minimal API endpoint groups
    Middleware/
    Filters/
  Domain/
    Entities/             # Domain models
    Interfaces/           # Repository interfaces
  Infrastructure/
    Data/                 # EF Core DbContext, migrations
    Repositories/
  Application/
    Services/             # Business logic
    DTOs/                 # Data transfer objects
  Program.cs              # App entry point
```

### Conventions
- Minimal API (not controllers) for new projects
- Entity Framework Core for data access
- FluentValidation for input validation
- MediatR for CQRS (if complex)
- xUnit + FluentAssertions for testing
