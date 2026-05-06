---
name: db-gen
description: Generate database migrations, models, seed data, and type-safe schemas
version: 1.0.0
---

# Database Generator

## When to Use

- Creating new database tables/collections
- Adding columns/fields to existing tables
- Creating indexes for query optimization
- Generating seed data for development/testing
- Creating relations between models

## Input Required

1. **Entity name**: Singular (e.g., `User`, `Order`, `Product`)
2. **Fields**: Name, type, constraints (required, unique, default)
3. **Relations**: belongsTo, hasMany, manyToMany
4. **Indexes**: Fields that need indexes (query patterns)

## Generation Protocol

### Step 1: Detect ORM and Convention

```
1. Read devforge/memory/capabilities/stack.md
2. Detect ORM: Prisma | Drizzle | TypeORM | SQLAlchemy | GORM | EF Core | Knex
3. Read existing models to match naming and structure
4. Read existing migrations for naming convention
```

### Step 2: Generate Model/Schema

**Prisma**:
```prisma
model User {
  id        String   @id @default(cuid())
  email     String   @unique
  name      String
  role      Role     @default(USER)
  bio       String?
  avatarUrl String?  @map("avatar_url")
  posts     Post[]
  createdAt DateTime @default(now()) @map("created_at")
  updatedAt DateTime @updatedAt @map("updated_at")

  @@map("users")
  @@index([email])
  @@index([createdAt])
}

enum Role {
  USER
  ADMIN
}
```

**Drizzle**:
```typescript
export const users = pgTable('users', {
  id: text('id').primaryKey().$defaultFn(() => createId()),
  email: text('email').notNull().unique(),
  name: text('name').notNull(),
  role: text('role', { enum: ['user', 'admin'] }).notNull().default('user'),
  bio: text('bio'),
  avatarUrl: text('avatar_url'),
  createdAt: timestamp('created_at').notNull().defaultNow(),
  updatedAt: timestamp('updated_at').notNull().defaultNow(),
}, (table) => ({
  emailIdx: index('users_email_idx').on(table.email),
}));

export const usersRelations = relations(users, ({ many }) => ({
  posts: many(posts),
}));
```

**SQLAlchemy**:
```python
class User(Base):
    __tablename__ = "users"

    id: Mapped[str] = mapped_column(String, primary_key=True, default=lambda: str(uuid4()))
    email: Mapped[str] = mapped_column(String(255), unique=True, nullable=False, index=True)
    name: Mapped[str] = mapped_column(String(200), nullable=False)
    role: Mapped[str] = mapped_column(String(20), nullable=False, default="user")
    bio: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    avatar_url: Mapped[Optional[str]] = mapped_column(String(500), nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime, default=func.now(), nullable=False)
    updated_at: Mapped[datetime] = mapped_column(DateTime, default=func.now(), onupdate=func.now())

    posts: Mapped[list["Post"]] = relationship(back_populates="author")
```

### Step 3: Generate Migration

```typescript
// Prisma: Auto-generated via prisma migrate dev
// Drizzle:
export async function up(db: Database) {
  await db.schema.createTable('users', (t) => ({
    id: t.text('id').primaryKey(),
    email: t.text('email').notNull().unique(),
    name: t.text('name').notNull(),
    role: t.text('role').notNull().default('user'),
    bio: t.text('bio'),
    avatar_url: t.text('avatar_url'),
    created_at: t.timestamp('created_at').notNull().defaultNow(),
    updated_at: t.timestamp('updated_at').notNull().defaultNow(),
  }));
  await db.schema.createIndex('users_email_idx').on('users', 'email');
}

export async function down(db: Database) {
  await db.schema.dropTable('users');
}
```

### Step 4: Generate Seed Data

```typescript
// src/db/seeds/<resource>.ts
export async function seed<Resource>(db: Database) {
  const items = [
    {
      id: 'seed-user-1',
      email: 'admin@example.com',
      name: 'Admin User',
      role: 'admin',
    },
    {
      id: 'seed-user-2',
      email: 'user@example.com',
      name: 'Regular User',
      role: 'user',
      bio: 'A regular user for testing',
    },
  ];

  for (const item of items) {
    await db.<resource>.upsert({
      where: { email: item.email },
      create: item,
      update: item,
    });
  }

  console.log(`Seeded ${items.length} <resources>`);
}
```

### Step 5: Generate TypeScript Types

```typescript
// src/features/<resource>/types.ts
export interface <Resource> {
  id: string;
  email: string;
  name: string;
  role: 'user' | 'admin';
  bio: string | null;
  avatarUrl: string | null;
  createdAt: string;
  updatedAt: string;
}

export type Create<Resource>Input = Pick<<Resource>, 'email' | 'name'> & {
  role?: <Resource>['role'];
  bio?: string;
};

export type Update<Resource>Input = Partial<Create<Resource>Input>;
```

## Index Strategy

```markdown
CREATE INDEX when:
- Column is used in WHERE clauses frequently
- Column is used in JOIN conditions
- Column is used in ORDER BY
- Column has UNIQUE constraint (auto-indexed by most DBs)

DON'T CREATE INDEX when:
- Table has < 1000 rows (sequential scan is faster)
- Column has very low cardinality (boolean, status with 3 values)
- Table is write-heavy and rarely queried

Composite indexes:
- Order columns by selectivity (most selective first)
- Match the query's WHERE clause order
- Include ORDER BY column last
```

## Rules

1. ALWAYS use migrations — never modify schema directly
2. ALWAYS make migrations reversible (include down function)
3. ALWAYS add indexes for columns used in WHERE, JOIN, ORDER BY
4. ALWAYS use parameterized queries (ORM handles this, but verify for raw SQL)
5. ALWAYS use NOT NULL unless the field is genuinely optional
6. ALWAYS set appropriate field lengths (not VARCHAR(255) for everything)
7. NEVER store passwords in plaintext — hash with bcrypt/argon2
8. NEVER use auto-increment integers as public IDs — use UUIDs/CUIDs
9. NEVER delete data without soft-delete consideration
10. ALWAYS include created_at and updated_at timestamps
