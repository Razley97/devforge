---
name: health
description: "[devforge] Dashboard de salud del framework DevForge"
argument-hint: "<scope>"
allowed-tools: [Read, Write, Edit, Grep, Glob, Bash, Agent]
---
# /health — Framework Health Dashboard

Shows the health and usage metrics of the DevForge framework itself (not the project code).

## Trigger
```
/health
```

## Workflow

### Phase 1: Framework Integrity
```
1. Run scripts/validate-framework.sh (or equivalent checks):
   - All 8 agents present with frontmatter
   - All 10+ commands present
   - All skills have SKILL.md
   - Knowledge guides present
   - Rules present with Statement sections
   - Memory structure intact
   - CLAUDE.md has required sections

2. Report: "Framework: INTACT | DEGRADED | BROKEN"
```

### Phase 2: Memory Health
```
1. Count and categorize memory artifacts:
   - Decisions (ADRs): count, latest date
   - Lessons: count by category (technical, process, performance)
   - Patterns: count
   - Tech Debt: count by severity (critical, high, medium, low)
   - Capabilities: stack.md exists and is current

2. Check for stale items:
   - ADRs with status "proposed" older than 30 days
   - Tech debt with severity "critical" older than 14 days
   - Lessons that might be outdated (>6 months)

3. Report memory utilization
```

### Phase 3: Quality Trends
```
1. Scan for FORGE reports in memory or .devforge/:
   - Last FORGE verdict and date
   - Trend: improving, stable, degrading
   - Most common WARN/FAIL categories

2. Test health:
   - Last test run status (if available)
   - Coverage trend (if tracked)

3. Report quality posture
```

### Phase 4: Actionable Recommendations
```
Based on findings, suggest:
- "You have 3 unresolved critical tech-debt items → consider /fix"
- "No FORGE assessment in 2 weeks → consider /review"
- "5 lessons learned but 0 patterns documented → consider extracting patterns"
- "Stack.md is 3 months old → consider re-running /init to update"
- "No security audit found → consider /audit security"
```

## Output Template

```markdown
# DevForge Health Report

## Framework Status: INTACT
- Agents: 8/8
- Commands: 12/12
- Skills: 12/12
- Knowledge: 8/8
- Rules: 18/18

## Memory
| Category | Count | Latest | Status |
|----------|-------|--------|--------|
| ADRs | 5 | 2025-03-15 | Active |
| Lessons | 8 | 2025-03-10 | Active |
| Patterns | 3 | 2025-02-28 | Active |
| Tech Debt | 4 | 2025-03-12 | 1 critical |
| Stack | 1 | 2025-01-15 | Current |

## Quality Posture
- Last FORGE: TEMPERED (2025-03-15)
- Coverage: 82% (trend: +3%)
- Open warnings: 2

## Recommendations
1. [Priority action]
2. [Secondary action]
```

## Rules
1. This is a read-only command — never modify files
2. Report facts, not opinions
3. Recommendations should be actionable (link to specific commands)
4. Run quickly — don't execute tests or builds, just read state
