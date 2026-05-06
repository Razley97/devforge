# Rule: No console.log in Production Code

## Statement
Production code must not contain `console.log`, `console.warn`, `console.error`, or `print()` statements. Use a structured logger (pino, winston, structlog, slog) instead.

## Rationale
Console statements bypass log aggregation, lack structure (no JSON, no levels, no context), cannot be filtered by level, and may leak sensitive data. Structured loggers provide consistent format, redaction, and level control.

## Examples

Bad:
```typescript
console.log('User created:', user)
console.error('Failed to process payment', error)
```

```python
print(f"Processing order {order_id}")
```

Good:
```typescript
logger.info({ userId: user.id, event: 'user.created' }, 'User created')
logger.error({ error: error.message, orderId }, 'Payment processing failed')
```

```python
logger.info("processing_order", order_id=order_id)
```

## Exceptions
- `console.log` is acceptable in:
  - CLI tools where console IS the output
  - Test files (test utilities, debugging during test development)
  - Build scripts and configuration files
  - Temporary debugging (must be removed before commit)

## Enforcement
- FORGE O-layer: WARN if console.log detected in source files
- ESLint: `no-console` rule with allow for warn/error in specific files
- Pre-commit hook: grep for console.log in staged files
- Python: flake8-print plugin
