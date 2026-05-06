# Rule: Dependency Audit Required in CI

## Statement
CI pipelines must include a dependency vulnerability scan. Zero critical or high severity vulnerabilities allowed for merge to main. Medium/low are tracked as tech debt.

## Rationale
Third-party dependencies are the most common attack vector (OWASP A06). Automated scanning catches known CVEs before they reach production.

## Implementation by Stack

```yaml
# GitHub Actions
- name: Security audit
  run: |
    npm audit --audit-level=high
    # Fails if any high or critical vulnerability found
```

```yaml
# Python
- name: Safety check
  run: |
    pip install safety
    safety check --full-report
```

```yaml
# Go
- name: Govulncheck
  run: govulncheck ./...
```

```yaml
# .NET
- name: Dotnet audit
  run: dotnet list package --vulnerable --include-transitive
```

## Thresholds

| Severity | Action | Timeline |
|----------|--------|----------|
| Critical | BLOCK merge, fix immediately | Same day |
| High | BLOCK merge, fix before deploy | 48 hours |
| Medium | WARN, create tech-debt entry | This sprint |
| Low | INFO, track in dependency report | Next quarter |

## Enforcement
- CI pipeline: audit job must pass before merge
- FORGE R-layer: check for known vulnerabilities in new dependencies
- Monthly: full dependency report review
