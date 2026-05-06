---
name: test-gen
description: Generate comprehensive tests for existing code based on analysis of code paths and edge cases
version: 1.0.0
---

# Test Generator

## When to Use

- Adding tests to existing untested code
- Increasing coverage for under-tested modules
- Generating tests from acceptance criteria (Gherkin → test)
- Creating test infrastructure (helpers, mocks, factories)

## Input Required

1. **Target**: File path, function name, or "changed files"
2. **Test level**: unit | integration | e2e | all
3. **Acceptance criteria**: Gherkin scenarios (if from Feature Spec)

## Generation Protocol

### Step 1: Analyze Target Code

```
1. Read the target file(s) completely
2. Identify all exported functions/classes/components
3. For each export, identify:
   - Input parameters and their types
   - Return type and possible values
   - Side effects (DB writes, API calls, state mutations)
   - Error conditions and thrown exceptions
   - External dependencies (injected services, imports)
   - Code branches (if/else, switch, ternary, short-circuit)
4. Identify edge cases:
   - Null/undefined inputs
   - Empty collections
   - Boundary values (0, 1, MAX_INT, empty string)
   - Invalid types (if JS without strict TS)
   - Concurrent access (if applicable)
```

### Step 2: Design Test Matrix

For each function/component, create a test matrix:

```markdown
| Function | Scenario | Input | Expected Output | Level |
|----------|----------|-------|-----------------|-------|
| getUser | happy path | valid ID | User object | unit |
| getUser | not found | invalid ID | NotFoundError | unit |
| getUser | null input | null | ValidationError | unit |
| createUser | valid data | complete payload | Created user | integration |
| createUser | duplicate email | existing email | ConflictError | integration |
| createUser | missing required | partial payload | ValidationError | unit |
```

### Step 3: Generate Tests

Follow the AAA pattern (Arrange, Act, Assert):

```typescript
describe('functionName', () => {
  // Group by behavior, not implementation
  describe('when input is valid', () => {
    it('should return expected result', () => {
      // Arrange: set up inputs and expected outputs
      const input = createValidInput();
      const expected = createExpectedOutput();

      // Act: call the function
      const result = functionName(input);

      // Assert: verify the output
      expect(result).toEqual(expected);
    });
  });

  describe('when input is invalid', () => {
    it('should throw descriptive error', () => {
      // Arrange
      const invalidInput = createInvalidInput();

      // Act & Assert
      expect(() => functionName(invalidInput)).toThrow('Expected error message');
    });
  });

  describe('edge cases', () => {
    it.each([
      ['empty string', '', 'Expected for empty'],
      ['null', null, 'Expected for null'],
      ['zero', 0, 'Expected for zero'],
    ])('handles %s input', (_, input, expected) => {
      expect(functionName(input)).toBe(expected);
    });
  });
});
```

### Step 4: Generate Mocks and Fixtures

```typescript
// test/fixtures/<resource>.ts
export function createMock<Resource>(overrides?: Partial<<Resource>>): <Resource> {
  return {
    id: randomUUID(),
    name: 'Test Resource',
    email: `test-${Date.now()}@example.com`,
    createdAt: new Date().toISOString(),
    ...overrides,
  };
}

// test/mocks/services.ts
export function createMock<Service>() {
  return {
    getById: vi.fn(),
    list: vi.fn(),
    create: vi.fn(),
    update: vi.fn(),
    delete: vi.fn(),
  };
}
```

### Step 5: Report Coverage

After generating tests, report:

```markdown
## Coverage Report

| File | Statements | Branches | Functions | Lines |
|------|-----------|----------|-----------|-------|
| target.ts | 85% (+30%) | 78% (+25%) | 90% (+40%) | 85% (+30%) |

### Untested Paths
- Line 42-48: Error handling for network timeout (difficult to test in unit, covered in integration)
- Line 67: Race condition guard (requires concurrent test setup)

### Test Summary
- Unit tests: 12 new
- Integration tests: 4 new
- Total test time: ~2s
```

## Test Naming Convention

```
should <expected behavior> when <condition>
```

Examples:
- `should return user when ID exists`
- `should throw NotFoundError when ID does not exist`
- `should paginate results when page parameter is provided`
- `should hash password when creating user`
- `should reject request when auth token is expired`

## Multi-Stack Templates

### Python (pytest)

```python
# tests/test_<module>.py
import pytest
from unittest.mock import AsyncMock

@pytest.fixture
def service():
    return MyService(db=AsyncMock())

class TestFunctionName:
    """Group tests by function/behavior."""

    async def test_returns_expected_when_valid_input(self, service):
        """should return expected result when input is valid"""
        result = await service.function_name(valid_input)
        assert result.field == expected_value

    async def test_raises_not_found_when_missing(self, service):
        """should raise NotFoundError when resource doesn't exist"""
        service.db.find.return_value = None
        with pytest.raises(NotFoundError, match="not found"):
            await service.function_name("nonexistent")

    @pytest.mark.parametrize("invalid_input,expected_error", [
        ("", "cannot be empty"),
        (None, "required"),
        ("x" * 300, "too long"),
    ])
    async def test_rejects_invalid_input(self, service, invalid_input, expected_error):
        """should reject various invalid inputs"""
        with pytest.raises(ValidationError, match=expected_error):
            await service.function_name(invalid_input)
```

### Go (Table-Driven)

```go
func TestFunctionName(t *testing.T) {
    tests := []struct {
        name    string
        input   InputType
        want    OutputType
        wantErr bool
        errCode string
    }{
        {
            name:  "returns expected when valid input",
            input: validInput,
            want:  expectedOutput,
        },
        {
            name:    "returns error when invalid input",
            input:   invalidInput,
            wantErr: true,
            errCode: "VALIDATION_ERROR",
        },
    }

    for _, tt := range tests {
        t.Run(tt.name, func(t *testing.T) {
            got, err := FunctionName(tt.input)
            if tt.wantErr {
                require.Error(t, err)
                var appErr *AppError
                require.ErrorAs(t, err, &appErr)
                assert.Equal(t, tt.errCode, appErr.Code)
                return
            }
            require.NoError(t, err)
            assert.Equal(t, tt.want, got)
        })
    }
}
```

### .NET (xUnit)

```csharp
public class FunctionNameTests
{
    private readonly Mock<IRepository> _repo = new();
    private readonly MyService _service;

    public FunctionNameTests()
    {
        _service = new MyService(_repo.Object);
    }

    [Fact]
    public async Task ReturnsExpected_WhenValidInput()
    {
        _repo.Setup(r => r.GetById("123")).ReturnsAsync(expectedEntity);
        var result = await _service.FunctionName("123");
        result.Should().BeEquivalentTo(expectedOutput);
    }

    [Fact]
    public async Task ThrowsNotFound_WhenMissing()
    {
        _repo.Setup(r => r.GetById("bad")).ReturnsAsync((Entity?)null);
        var act = () => _service.FunctionName("bad");
        await act.Should().ThrowAsync<NotFoundException>();
    }

    [Theory]
    [InlineData("")]
    [InlineData(null)]
    public async Task RejectsInvalidInput(string? input)
    {
        var act = () => _service.FunctionName(input!);
        await act.Should().ThrowAsync<ValidationException>();
    }
}
```

## Rules

1. ALWAYS analyze code BEFORE writing tests — understand all paths
2. ALWAYS test behavior, not implementation details
3. ALWAYS include error/failure paths — not just happy paths
4. ALWAYS clean up test state (beforeEach/afterEach)
5. ALWAYS use descriptive test names that read as documentation
6. NEVER mock what you don't own — wrap in adapter, mock the adapter
7. NEVER write tests that depend on execution order
8. NEVER write tests that depend on external state (network, filesystem in unit tests)
9. NEVER write a test that can't fail — verify it catches real bugs
10. Prefer `toEqual` over `toBe` for objects (deep equality)
11. Prefer `userEvent` over `fireEvent` for component interaction tests
12. Prefer MSW over manual fetch mocking for API mocks
