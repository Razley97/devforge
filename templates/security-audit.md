---
type: security-audit
date: YYYY-MM-DD
agents: [security]
scope: full | endpoint | component | dependency
status: completed
risk-level: critical | high | medium | low | clean
---

# Security Audit: <Scope Description>

## Executive Summary
[1-2 sentences: overall security posture and critical findings]

## Audit Scope
- **Target**: [what was audited]
- **Method**: [OWASP Top 10, STRIDE, dependency scan, code review]
- **Files reviewed**: [count or list]

## Findings

### Critical (Must Fix Immediately)

| # | Category | File:Line | Finding | Remediation |
|---|----------|-----------|---------|-------------|
| 1 | A03-Injection | src/api/users.ts:42 | SQL concatenation with user input | Use parameterized query |

### High (Fix Before Deploy)

| # | Category | File:Line | Finding | Remediation |
|---|----------|-----------|---------|-------------|

### Medium (Fix This Sprint)

| # | Category | File:Line | Finding | Remediation |
|---|----------|-----------|---------|-------------|

### Low (Track as Tech Debt)

| # | Category | File:Line | Finding | Remediation |
|---|----------|-----------|---------|-------------|

## OWASP Coverage

| Category | Status | Notes |
|----------|--------|-------|
| A01 Broken Access Control | PASS/FAIL | |
| A02 Cryptographic Failures | PASS/FAIL | |
| A03 Injection | PASS/FAIL | |
| A04 Insecure Design | PASS/FAIL | |
| A05 Security Misconfiguration | PASS/FAIL | |
| A06 Vulnerable Components | PASS/FAIL | |
| A07 Authentication Failures | PASS/FAIL | |
| A08 Software & Data Integrity | PASS/FAIL | |
| A09 Logging & Monitoring | PASS/FAIL | |
| A10 SSRF | PASS/FAIL | |

## Threat Model (STRIDE)

| Threat | Applies | Mitigation | Status |
|--------|---------|------------|--------|
| Spoofing | | | |
| Tampering | | | |
| Repudiation | | | |
| Information Disclosure | | | |
| Denial of Service | | | |
| Elevation of Privilege | | | |

## Dependency Scan Results
- Total dependencies: X
- Vulnerabilities: X critical, X high, X medium, X low
- Action items: [list]

## Recommendations
1. [Priority 1 recommendation]
2. [Priority 2 recommendation]

## Next Steps
- [ ] Fix critical findings
- [ ] Schedule follow-up audit in [timeframe]

**Persisted in**: devforge/memory/decisions/ or devforge/memory/tech-debt/
