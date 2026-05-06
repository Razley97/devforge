# Design Patterns Catalog

Reference for the architect agent when selecting patterns. Organized by problem domain.

## Data Fetching Patterns

### Repository Pattern
**When**: Data access logic is complex or needs to be testable in isolation
**How**: Interface defines data operations, implementation handles DB/API calls
**Use in**: Backend services that talk to databases or external APIs
```
interface UserRepository {
  findById(id: string): Promise<User | null>
  findByEmail(email: string): Promise<User | null>
  create(data: CreateUserInput): Promise<User>
  update(id: string, data: UpdateUserInput): Promise<User>
}
```

### Service Layer Pattern
**When**: Business logic is more than simple CRUD
**How**: Services orchestrate repositories, apply business rules, handle transactions
**Use in**: Any backend with business logic beyond basic data access
```
class OrderService {
  constructor(
    private orderRepo: OrderRepository,
    private paymentService: PaymentService,
    private notificationService: NotificationService
  ) {}

  async createOrder(input: CreateOrderInput): Promise<Order> {
    // Business logic: validate stock, calculate total, process payment, notify
  }
}
```

### BFF (Backend-for-Frontend)
**When**: Frontend needs data aggregated from multiple services
**How**: Thin API layer that aggregates and shapes data for specific UI needs
**Use in**: Microservices architecture where frontend talks to multiple backends

## State Management Patterns

### State Machine
**When**: Entity has well-defined states and transitions (order status, wizard steps, auth flow)
**How**: Define states, events, and transitions explicitly. Invalid transitions are impossible.
**Libraries**: XState (full), useReducer with discriminated union (lightweight)
```
type OrderState = 'draft' | 'pending' | 'confirmed' | 'shipped' | 'delivered' | 'cancelled';
type OrderEvent = 'submit' | 'confirm' | 'ship' | 'deliver' | 'cancel';
// Only valid transitions allowed
```

### Observer / Event Emitter
**When**: Multiple parts of the system need to react to the same event
**How**: Publisher emits events, subscribers register handlers
**Use in**: Notifications, audit logging, real-time updates, decoupled modules

### Command Pattern
**When**: Operations need to be queued, undone, or replayed
**How**: Encapsulate operation as an object with execute() and optionally undo()
**Use in**: Undo/redo, macro recording, operation queuing

## Structural Patterns

### Adapter / Anti-Corruption Layer
**When**: Integrating with external API that has a different data model
**How**: Wrapper that translates external format to internal domain format
**Use in**: Third-party API integrations, legacy system wrappers
```
class StripePaymentAdapter implements PaymentProvider {
  async charge(amount: Money, customer: Customer): Promise<PaymentResult> {
    // Translate internal types to Stripe API format
    const stripeResult = await stripe.charges.create({...});
    // Translate Stripe response to internal PaymentResult
    return mapToPaymentResult(stripeResult);
  }
}
```

### Facade
**When**: Complex subsystem needs a simple interface for consumers
**How**: Single entry point that orchestrates internal complexity
**Use in**: Libraries with many modules, complex initialization, SDK wrappers

### Middleware / Chain of Responsibility
**When**: Request needs to pass through multiple processing steps
**How**: Each handler processes the request and passes to the next
**Use in**: HTTP middleware (auth, logging, validation, rate limiting), plugin systems

## Frontend Patterns

### Compound Components
**When**: Group of components that share implicit state
**How**: Parent provides context, children consume it
```tsx
<Select value={value} onChange={onChange}>
  <Select.Trigger>Choose option</Select.Trigger>
  <Select.Options>
    <Select.Option value="a">Option A</Select.Option>
    <Select.Option value="b">Option B</Select.Option>
  </Select.Options>
</Select>
```

### Render Props / Headless Components
**When**: Logic needs to be reused across different visual presentations
**How**: Component provides behavior via props/slots, consumer provides UI
```tsx
<Autocomplete
  items={users}
  onSelect={handleSelect}
  renderItem={(user) => <UserCard user={user} />}
  renderEmpty={() => <p>No results</p>}
/>
```

### Custom Hooks / Composables
**When**: Stateful logic needs to be reused across components
**How**: Extract state + effects into a reusable function
```tsx
function useDebounce<T>(value: T, delay: number): T { ... }
function usePagination(totalItems: number, pageSize: number) { ... }
function useLocalStorage<T>(key: string, defaultValue: T) { ... }
```

## Backend Patterns

### Queue + Worker
**When**: Operations take too long for a request cycle (email, PDF, image processing)
**How**: Producer adds job to queue, worker processes asynchronously
**Libraries**: BullMQ (Node), Celery (Python), machinery (Go)

### Circuit Breaker
**When**: External service might be down or slow
**How**: After N failures, stop trying for a cooldown period
**Use in**: External API calls, microservice communication

### Retry with Exponential Backoff
**When**: Transient failures (network glitch, temporary overload)
**How**: Retry with increasing delays (1s, 2s, 4s, 8s) + jitter
**Use in**: API calls, queue processing, database connections

## Selection Heuristic

| Problem | Pattern | Complexity |
|---------|---------|------------|
| Simple CRUD | Direct repository | Low |
| CRUD + business rules | Service + repository | Medium |
| Complex workflow | State machine + service | High |
| External API integration | Adapter | Medium |
| Real-time updates | Observer + WebSocket | Medium |
| Background processing | Queue + worker | Medium |
| Multi-step form | State machine | Medium |
| Reusable UI logic | Custom hooks | Low |
| Flexible component API | Compound components | Medium |
| Data aggregation | Facade or BFF | Medium |

## Anti-Patterns to Avoid

- **God Object**: One class/module that does everything → Split by responsibility
- **Shotgun Surgery**: One change requires editing 10 files → Improve cohesion
- **Leaky Abstraction**: Internal details leak through public API → Enforce boundaries
- **Premature Abstraction**: Creating patterns before you have 3 use cases → Wait for pattern to emerge
- **Cargo Cult**: Using patterns because "best practice" without understanding why → Justify every pattern
