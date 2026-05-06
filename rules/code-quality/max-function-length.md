# Rule: Maximum Function Length

## Statement
Functions must not exceed 50 lines of code. Files must not exceed 300 lines.

## Rationale
Long functions are hard to understand, test, and maintain. They usually do too many things (violating SRP).

## Enforcement
- FORGE assessment: O layer warns at 50 lines, fails at 100 lines
- ESLint: `max-lines-per-function: ["warn", 50]`

## When Exceeded
Extract into smaller, named sub-functions. Each should have a clear, single purpose.
