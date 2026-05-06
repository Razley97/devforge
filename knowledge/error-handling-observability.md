# Error Handling and Observability Guide

## Error Handling Strategy

### Error Hierarchy

Define a structured error hierarchy for consistent handling:

```typescript
// Base application error
class AppError extends Error {
  constructor(
    message: string,
    public code: string,
    public statusCode: number = 500,
    public isOperational: boolean = true,
    public context?: Record<string, unknown>
  ) {
    super(message)
    this.name = this.constructor.name
  }
}

// Specific error types
class ValidationError extends AppError {
  constructor(message: string, context?: Record<string, unknown>) {
    super(message, 'VALIDATION_ERROR', 400, true, context)
  }
}

class NotFoundError extends AppError {
  constructor(resource: string, id: string) {
    super(`${resource} not found: ${id}`, 'NOT_FOUND', 404, true, { resource, id })
  }
}

class UnauthorizedError extends AppError {
  constructor(message = 'Authentication required') {
    super(message, 'UNAUTHORIZED', 401, true)
  }
}

class ForbiddenError extends AppError {
  constructor(message = 'Insufficient permissions') {
    super(message, 'FORBIDDEN', 403, true)
  }
}

class ConflictError extends AppError {
  constructor(message: string, context?: Record<string, unknown>) {
    super(message, 'CONFLICT', 409, true, context)
  }
}

class ExternalServiceError extends AppError {
  constructor(service: string, originalError?: Error) {
    super(`External service failed: ${service}`, 'EXTERNAL_ERROR', 502, true, {
      service, originalMessage: originalError?.message
    })
  }
}
```

### Error Handling Patterns

#### API Error Handler (Express/Fastify)
```typescript
function errorHandler(err: Error, req: Request, res: Response, next: NextFunction) {
  if (err instanceof AppError && err.isOperational) {
    logger.warn('Operational error', {
      code: err.code,
      message: err.message,
      path: req.path,
      method: req.method,
      userId: req.user?.id,
    })
    return res.status(err.statusCode).json({
      error: { code: err.code, message: err.message }
    })
  }

  // Unexpected error — log full stack, return generic message
  logger.error('Unexpected error', {
    error: err.message,
    stack: err.stack,
    path: req.path,
    method: req.method,
  })
  return res.status(500).json({
    error: { code: 'INTERNAL_ERROR', message: 'An unexpected error occurred' }
  })
}
```

#### React Error Boundary
```typescript
class ErrorBoundary extends React.Component<Props, State> {
  state = { hasError: false, error: null }

  static getDerivedStateFromError(error: Error) {
    return { hasError: true, error }
  }

  componentDidCatch(error: Error, info: React.ErrorInfo) {
    logger.error('React error boundary caught', {
      error: error.message,
      componentStack: info.componentStack,
    })
  }

  render() {
    if (this.state.hasError) return this.props.fallback
    return this.props.children
  }
}
```

#### Async Operation Pattern
```typescript
// Always handle async errors explicitly
async function fetchUserData(userId: string) {
  try {
    const user = await userService.findById(userId)
    if (!user) throw new NotFoundError('User', userId)
    return user
  } catch (error) {
    if (error instanceof AppError) throw error
    throw new ExternalServiceError('UserService', error as Error)
  }
}
```

### Rules

1. **Never swallow errors** — catch only to transform or add context, then re-throw
2. **Operational vs programmer errors** — operational errors (bad input, not found) are expected; programmer errors (null reference, type error) indicate bugs
3. **Never expose internals** — stack traces, SQL errors, file paths stay in logs, never in API responses
4. **Fail fast at boundaries** — validate inputs immediately, don't let bad data propagate
5. **Error messages for humans** — user-facing messages should explain what went wrong and suggest action

## Structured Logging

### Log Format (JSON)

```typescript
import pino from 'pino'

const logger = pino({
  level: process.env.LOG_LEVEL || 'info',
  formatters: {
    level: (label) => ({ level: label }),
  },
  timestamp: pino.stdTimeFunctions.isoTime,
  redact: ['req.headers.authorization', 'password', 'token', 'creditCard'],
})
```

### Log Levels

| Level | When to Use | Example |
|-------|------------|---------|
| `error` | Something failed that shouldn't have | DB connection lost, unhandled exception |
| `warn` | Something unexpected but handled | Rate limit hit, deprecated API called |
| `info` | Significant business events | User registered, order placed, deploy completed |
| `debug` | Detailed operational info | SQL queries, cache hits/misses, request/response payloads |

### What to Log

```typescript
// Request logging (middleware)
logger.info({
  requestId: req.id,
  method: req.method,
  path: req.path,
  userId: req.user?.id,
  duration: Date.now() - startTime,
  statusCode: res.statusCode,
}, 'Request completed')

// Business event
logger.info({
  event: 'user.registered',
  userId: user.id,
  source: 'api',
}, 'New user registered')

// Error with context
logger.error({
  error: err.message,
  stack: err.stack,
  requestId: req.id,
  userId: req.user?.id,
  operation: 'createOrder',
  input: { productId, quantity }, // sanitized
}, 'Order creation failed')
```

### What NOT to Log

- Passwords, tokens, API keys, secrets
- Credit card numbers, SSNs, PII (unless masked)
- Full request/response bodies in production (use debug level)
- Health check requests (noise)

## Correlation and Tracing

### Request ID Propagation

```typescript
// Middleware: assign request ID
function requestIdMiddleware(req: Request, res: Response, next: NextFunction) {
  req.id = req.headers['x-request-id'] as string || crypto.randomUUID()
  res.setHeader('x-request-id', req.id)
  next()
}

// Pass to all downstream services
async function callExternalService(requestId: string, data: unknown) {
  return fetch('https://api.service.com/endpoint', {
    headers: {
      'x-request-id': requestId,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify(data),
  })
}
```

### Distributed Tracing (when applicable)

For microservices, propagate trace context:

```
Client → API Gateway → Service A → Service B
          trace-id: abc    trace-id: abc    trace-id: abc
          span-id: 001     span-id: 002     span-id: 003
                           parent-id: 001   parent-id: 002
```

Tools: OpenTelemetry (standard), Jaeger, Zipkin, AWS X-Ray, Datadog APM.

## Monitoring and Alerting

### Key Metrics

| Metric | Target | Alert Threshold |
|--------|--------|-----------------|
| Error rate (5xx) | < 0.1% | > 1% for 5 min |
| P95 latency | < 500ms | > 2s for 5 min |
| P99 latency | < 2s | > 5s for 5 min |
| Availability | > 99.9% | < 99.5% in 1h window |
| DB connection pool | < 80% used | > 90% used |
| Memory usage | < 80% | > 90% for 10 min |
| Queue depth | < 1000 | > 5000 for 10 min |

### Health Check Endpoint

```typescript
app.get('/health', async (req, res) => {
  const checks = {
    database: await checkDatabase(),
    redis: await checkRedis(),
    externalApi: await checkExternalApi(),
  }
  const healthy = Object.values(checks).every(c => c.status === 'ok')
  res.status(healthy ? 200 : 503).json({
    status: healthy ? 'healthy' : 'degraded',
    timestamp: new Date().toISOString(),
    checks,
  })
})
```

### Frontend Error Tracking

```typescript
// Global error handler
window.addEventListener('error', (event) => {
  reportError({
    message: event.message,
    source: event.filename,
    line: event.lineno,
    column: event.colno,
    stack: event.error?.stack,
    userAgent: navigator.userAgent,
    url: window.location.href,
  })
})

// Unhandled promise rejections
window.addEventListener('unhandledrejection', (event) => {
  reportError({
    message: event.reason?.message || 'Unhandled promise rejection',
    stack: event.reason?.stack,
    url: window.location.href,
  })
})
```

## Python Equivalents

### Error Hierarchy
```python
class AppError(Exception):
    def __init__(self, message: str, code: str, status_code: int = 500):
        self.message = message
        self.code = code
        self.status_code = status_code

class NotFoundError(AppError):
    def __init__(self, resource: str, id: str):
        super().__init__(f"{resource} not found: {id}", "NOT_FOUND", 404)

class ValidationError(AppError):
    def __init__(self, message: str):
        super().__init__(message, "VALIDATION_ERROR", 400)
```

### Structured Logging
```python
import structlog

logger = structlog.get_logger()

logger.info("user.registered", user_id=user.id, source="api")
logger.error("order.failed", error=str(e), user_id=user_id, order_id=order_id)
```

### FastAPI Error Handler
```python
@app.exception_handler(AppError)
async def app_error_handler(request: Request, exc: AppError):
    logger.warning("operational_error", code=exc.code, message=exc.message, path=request.url.path)
    return JSONResponse(
        status_code=exc.status_code,
        content={"error": {"code": exc.code, "message": exc.message}},
    )
```

## Go Error Handling

### Error Types
```go
package apperror

import "fmt"

type AppError struct {
    Code       string `json:"code"`
    Message    string `json:"message"`
    StatusCode int    `json:"-"`
    Err        error  `json:"-"` // wrapped original error
}

func (e *AppError) Error() string { return e.Message }
func (e *AppError) Unwrap() error { return e.Err }

func NotFound(resource, id string) *AppError {
    return &AppError{
        Code:       "NOT_FOUND",
        Message:    fmt.Sprintf("%s not found: %s", resource, id),
        StatusCode: 404,
    }
}

func Validation(message string) *AppError {
    return &AppError{Code: "VALIDATION_ERROR", Message: message, StatusCode: 400}
}

func Internal(err error) *AppError {
    return &AppError{
        Code: "INTERNAL_ERROR", Message: "An unexpected error occurred",
        StatusCode: 500, Err: err,
    }
}
```

### Error Middleware (Gin)
```go
func ErrorHandler() gin.HandlerFunc {
    return func(c *gin.Context) {
        c.Next()

        if len(c.Errors) > 0 {
            err := c.Errors.Last().Err
            var appErr *apperror.AppError
            if errors.As(err, &appErr) {
                c.JSON(appErr.StatusCode, gin.H{
                    "error": gin.H{"code": appErr.Code, "message": appErr.Message},
                })
            } else {
                log.Error("unexpected error", "error", err, "path", c.Request.URL.Path)
                c.JSON(500, gin.H{
                    "error": gin.H{"code": "INTERNAL_ERROR", "message": "An unexpected error occurred"},
                })
            }
        }
    }
}
```

### Structured Logging (slog)
```go
import "log/slog"

logger := slog.New(slog.NewJSONHandler(os.Stdout, &slog.HandlerOptions{
    Level: slog.LevelInfo,
}))

logger.Info("user registered",
    slog.String("userId", user.ID),
    slog.String("email", user.Email),
    slog.String("source", "api"),
)

logger.Error("order creation failed",
    slog.String("error", err.Error()),
    slog.String("userId", userID),
    slog.String("operation", "createOrder"),
)
```

## .NET Error Handling

### Error Types
```csharp
public abstract class AppException : Exception
{
    public string Code { get; }
    public int StatusCode { get; }

    protected AppException(string code, string message, int statusCode)
        : base(message) { Code = code; StatusCode = statusCode; }
}

public class NotFoundException : AppException
{
    public NotFoundException(string resource, string id)
        : base("NOT_FOUND", $"{resource} not found: {id}", 404) { }
}

public class ValidationException : AppException
{
    public IEnumerable<ValidationError> Errors { get; }
    public ValidationException(IEnumerable<ValidationError> errors)
        : base("VALIDATION_ERROR", "Validation failed", 400) { Errors = errors; }
}
```

### Global Error Handler (Minimal API)
```csharp
app.UseExceptionHandler(errorApp =>
{
    errorApp.Run(async context =>
    {
        var exception = context.Features.Get<IExceptionHandlerFeature>()?.Error;
        var (statusCode, response) = exception switch
        {
            AppException appEx => (appEx.StatusCode, new { error = new { code = appEx.Code, message = appEx.Message } }),
            _ => (500, new { error = new { code = "INTERNAL_ERROR", message = "An unexpected error occurred" } } as object),
        };

        if (exception is not AppException)
            logger.LogError(exception, "Unexpected error at {Path}", context.Request.Path);

        context.Response.StatusCode = statusCode;
        await context.Response.WriteAsJsonAsync(response);
    });
});
```

### Structured Logging (Serilog)
```csharp
Log.Logger = new LoggerConfiguration()
    .WriteTo.Console(new JsonFormatter())
    .Enrich.FromLogContext()
    .Enrich.WithProperty("Application", "MyApp")
    .Destructure.ByTransforming<AppException>(e => new { e.Code, e.Message })
    .CreateLogger();

Log.Information("User registered {@User}", new { user.Id, user.Email });
Log.Error(exception, "Order creation failed for {UserId}", userId);
```
