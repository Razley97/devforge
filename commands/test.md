---
name: test
description: "[devforge] Generar y ejecutar tests con reporte de cobertura"
argument-hint: "<scope>"
allowed-tools: [Read, Write, Edit, Grep, Glob, Bash, Agent]
---
# /test <scope> — Generate and Run Tests

Generate tests for existing code, run them, and report coverage.

## Scopes

- `/test all` — Run entire test suite, report coverage
- `/test changed` — Generate/run tests for uncommitted changes
- `/test <file-path>` — Generate tests for a specific file
- `/test <function-name>` — Generate tests for a specific function
- `/test coverage` — Report current coverage with improvement suggestions

## Workflow

### For `all` scope:
1. Run existing test suite: `npm test` / `pytest` / `go test ./...`
2. Report: passing, failing, coverage percentage
3. Identify files with lowest coverage
4. Suggest priority files for test improvement

### For `changed` scope:
1. Get changed files: `git diff --name-only`
2. Filter to source files (exclude tests, configs, docs)
3. For each changed file, analyze test coverage
4. Generate missing tests using test-gen skill
5. Run new tests and report results

### For file/function scope:
1. Read the target file/function
2. Analyze code paths and edge cases
3. Generate comprehensive tests using test-gen skill
4. Run tests and report coverage delta

### For `coverage` scope:
1. Run coverage tool (c8, istanbul, coverage.py, go tool cover)
2. Parse coverage report
3. Identify:
   - Files with 0% coverage (critical)
   - Files with < 50% coverage (low)
   - Uncovered branches in critical paths
4. Prioritize: business logic > API handlers > utilities > UI components

## Output

```markdown
## Test Results

### Run Summary
- Total: X tests
- Passing: Y
- Failing: Z
- Duration: Ns

### Coverage
| File | Statements | Branches | Lines | Delta |
|------|-----------|----------|-------|-------|
| ... | ...% | ...% | ...% | +/-N% |

### New Tests Generated
- src/features/user/service.test.ts (8 tests)
- src/features/user/components/UserForm.test.tsx (5 tests)

### Failing Tests
1. `src/features/user/service.test.ts > should return 404 for missing user`
   - Expected: NotFoundError
   - Received: undefined
   - Likely issue: Missing error handling in getUser()

### Recommendations
1. Add tests for `src/utils/formatDate.ts` (0% coverage, used in 12 files)
2. Add integration tests for POST /api/v1/orders (no endpoint tests)
```
