# Rule: No PII or Secrets in Log Output

## Statement
Log output must never contain passwords, tokens, API keys, credit card numbers, SSNs, email addresses (in bulk), or other personally identifiable information. Use structured loggers with redaction configured.

## Rationale
Logs are often stored in plain text, shipped to third-party aggregators, and accessible by operations teams. PII in logs creates GDPR/CCPA compliance violations and expands the attack surface for data breaches.

## Examples

Bad:
```typescript
logger.info('User login', { email: user.email, password: req.body.password })
logger.info('Payment processed', { cardNumber: card.number, cvv: card.cvv })
logger.debug('API call', { headers: req.headers }) // includes Authorization header
```

Good:
```typescript
logger.info('User login', { userId: user.id, method: 'password' })
logger.info('Payment processed', { last4: card.number.slice(-4), amount })
logger.debug('API call', { method: req.method, path: req.path, statusCode: res.statusCode })
```

## Redaction Configuration

```typescript
// Pino
const logger = pino({
  redact: [
    'req.headers.authorization',
    'req.headers.cookie',
    'password',
    'token',
    'secret',
    'creditCard',
    'ssn',
    '*.password',
    '*.token',
  ],
})
```

```python
# structlog
import structlog

def redact_processor(logger, method_name, event_dict):
    sensitive_keys = {'password', 'token', 'secret', 'credit_card', 'ssn', 'authorization'}
    for key in list(event_dict.keys()):
        if key.lower() in sensitive_keys:
            event_dict[key] = '[REDACTED]'
    return event_dict

structlog.configure(processors=[redact_processor, ...])
```

## Enforcement
- FORGE R-layer (Observability): FAIL if logging includes password, token, or secret fields
- Security scan: grep for logger calls that pass sensitive-sounding field names
- Code review: verify redaction config exists in logger setup
