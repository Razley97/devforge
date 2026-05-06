---
name: component-gen
description: Generate production-grade UI components with types, tests, styles, and accessibility
version: 1.0.0
---

# Component Generator

## When to Use

- Creating new UI components (atoms, molecules, organisms)
- Creating page-level components with data fetching
- Creating form components with validation
- Creating layout components

## Input Required

1. **Component name**: PascalCase (e.g., `UserProfileCard`)
2. **Component type**: atom | molecule | organism | page | layout
3. **Props**: List of props with types
4. **Behavior**: What the component does (interactive? data fetching? form?)
5. **Stack**: Auto-detected from `devforge/memory/capabilities/stack.md`

## Generation Protocol

### Step 1: Detect Stack and Conventions

```
1. Read devforge/memory/capabilities/stack.md
2. Read existing components to match:
   - File naming (PascalCase vs kebab-case)
   - Style approach (Tailwind, CSS Modules, styled-components)
   - Test framework (Jest, Vitest, Testing Library)
   - Directory structure (feature-based, type-based)
   - Import style (barrel exports, direct imports)
3. Read devforge/memory/patterns/ for adopted component patterns
```

### Step 2: Generate Files

Based on component type, generate:

| File | Atom | Molecule | Organism | Page | Layout |
|------|------|----------|----------|------|--------|
| Component | Yes | Yes | Yes | Yes | Yes |
| Types | Props inline | Props file | Props file | Props file | Props file |
| Test | Render test | Render + interaction | Full flow | Integration | Render |
| Styles | Minimal | Yes | Yes | Yes | Yes |
| Hook | No | If stateful | Usually | Usually | No |
| Story | If Storybook | If Storybook | If Storybook | No | No |
| Index | Yes | Yes | Yes | Yes | Yes |

### Step 3: Component Template (React/TypeScript)

```typescript
// src/features/<feature>/components/<ComponentName>.tsx

import { type ComponentPropsWithoutRef, forwardRef } from 'react';
import { cn } from '@/lib/utils';

interface <ComponentName>Props extends ComponentPropsWithoutRef<'div'> {
  /** Description of prop */
  propName: PropType;
  /** Optional prop with default */
  variant?: 'default' | 'primary' | 'secondary';
}

const <ComponentName> = forwardRef<HTMLDivElement, <ComponentName>Props>(
  ({ propName, variant = 'default', className, children, ...props }, ref) => {
    return (
      <div
        ref={ref}
        className={cn(
          'base-styles',
          variant === 'primary' && 'primary-styles',
          className
        )}
        {...props}
      >
        {children}
      </div>
    );
  }
);

<ComponentName>.displayName = '<ComponentName>';

export { <ComponentName> };
export type { <ComponentName>Props };
```

### Step 4: Test Template

```typescript
// src/features/<feature>/components/<ComponentName>.test.tsx

import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { <ComponentName> } from './<ComponentName>';

describe('<ComponentName>', () => {
  it('renders with required props', () => {
    render(<<ComponentName> propName={value} />);
    expect(screen.getByRole('...')).toBeInTheDocument();
  });

  it('applies variant styles', () => {
    render(<<ComponentName> propName={value} variant="primary" />);
    expect(screen.getByRole('...')).toHaveClass('primary-styles');
  });

  it('handles user interaction', async () => {
    const user = userEvent.setup();
    const onAction = vi.fn();
    render(<<ComponentName> propName={value} onAction={onAction} />);

    await user.click(screen.getByRole('button'));
    expect(onAction).toHaveBeenCalledWith(expectedArg);
  });

  it('is accessible', () => {
    render(<<ComponentName> propName={value} />);
    // Verify semantic HTML, labels, roles
    expect(screen.getByRole('...')).toHaveAccessibleName('...');
  });
});
```

### Step 5: Index File

```typescript
// src/features/<feature>/components/index.ts
export { <ComponentName> } from './<ComponentName>';
export type { <ComponentName>Props } from './<ComponentName>';
```

## Accessibility Checklist (Applied Automatically)

Every generated component includes:

- [ ] Correct semantic HTML element (not div/span for interactive)
- [ ] Keyboard support (Tab, Enter, Space, Escape as appropriate)
- [ ] ARIA attributes where semantic HTML isn't sufficient
- [ ] Focus management (visible focus ring, logical tab order)
- [ ] Screen reader support (labels, descriptions, live regions)
- [ ] Color contrast compliance (use design tokens)
- [ ] Reduced motion support (if animated)
- [ ] Touch target size >= 44px (if interactive)

## Vue Component Template

```vue
<!-- src/features/<feature>/components/<ComponentName>.vue -->
<script setup lang="ts">
interface Props {
  /** Description */
  propName: PropType
  variant?: 'default' | 'primary'
}

const props = withDefaults(defineProps<Props>(), {
  variant: 'default',
})

const emit = defineEmits<{
  action: [value: string]
}>()
</script>

<template>
  <div :class="['base', props.variant === 'primary' && 'primary']">
    <slot />
  </div>
</template>
```

## Svelte Component Template

```svelte
<!-- src/lib/features/<feature>/<ComponentName>.svelte -->
<script lang="ts">
  interface Props {
    propName: PropType;
    variant?: 'default' | 'primary';
  }

  let { propName, variant = 'default', children }: Props = $props();
</script>

<div class="base" class:primary={variant === 'primary'}>
  {@render children?.()}
</div>
```

## Rules

1. ALWAYS detect and match existing project conventions before generating
2. ALWAYS include at minimum a render test
3. ALWAYS use semantic HTML as foundation
4. ALWAYS add TypeScript types for all props
5. NEVER generate a component without reading existing components first
6. NEVER use `any` type — use proper generics or `unknown`
7. NEVER skip accessibility — it's built-in, not an afterthought
