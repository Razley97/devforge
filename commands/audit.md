---
name: audit
description: "[devforge] Ejecutar auditorias especializadas del proyecto (seguridad, performance, accesibilidad)"
argument-hint: "<scope>"
allowed-tools: [Read, Write, Edit, Grep, Glob, Bash, Agent]
---
# /audit <type> — Project Audits

Run specialized audits on the project.

## Types

### `/audit security`
**Agent**: Security

1. Run dependency audit (`npm audit`, `pip audit`, `govulncheck`)
2. Scan for hardcoded secrets (grep for API keys, passwords, tokens)
3. Check OWASP Top 10 compliance across codebase
4. Review authentication and authorization implementation
5. Check security headers configuration
6. Produce security audit report with findings by severity

### `/audit performance`
**Agent**: QA + Architect

1. Analyze bundle size (if frontend: `npx vite-bundle-analyzer` or `next-bundle-analyzer`)
2. Check for N+1 queries in data access code
3. Check for missing pagination on list endpoints
4. Check for missing lazy loading on heavy components
5. Check for missing caching opportunities
6. Check for memory leak patterns (uncleared listeners, timers)
7. Produce performance report with actionable recommendations

### `/audit a11y`
**Agent**: Frontend

1. Check semantic HTML usage across components
2. Check ARIA attributes on custom interactive components
3. Check color contrast ratios
4. Check keyboard navigation paths
5. Check form labels and error associations
6. Check image alt text
7. Check focus management in modals/dialogs
8. Produce accessibility report with WCAG 2.2 AA compliance score

### `/audit architecture`
**Agent**: Architect

1. Map module dependencies (detect circular dependencies)
2. Analyze coupling between modules
3. Check dependency direction (should point inward)
4. Review folder structure vs conventions
5. Identify dead code and unused exports
6. Check for god modules (files > 500 lines, functions > 100 lines)
7. Produce architecture health report

### `/audit full`
Run all audit types and produce consolidated report with prioritized action items.

## Output

All audits produce a report with:
- Summary scores
- Findings grouped by severity (Critical → High → Medium → Low)
- Specific file:line references
- Concrete fix recommendations
- Estimated effort per fix (XS/S/M/L/XL)
