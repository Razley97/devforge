# Rule: Tests Must Pass Before Merge

## Statement
No code may be merged to main or develop branches without all tests passing. New code must have adequate test coverage (>= 80% for business logic).

## Enforcement
- CI pipeline: test job must pass before merge is allowed
- FORGE assessment: G layer checks coverage
- Branch protection rules: require status checks

## No Exceptions
If a test is flaky, fix or delete it. Never skip tests to unblock a merge.
