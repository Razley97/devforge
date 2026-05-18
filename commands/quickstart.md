---
name: quickstart
description: "[devforge] Tutorial interactivo para primer workflow DevForge"
argument-hint: "<scope>"
allowed-tools: [Read, Write, Edit, Grep, Glob, Bash, Agent]
---
# /quickstart — First Feature Walkthrough

Interactive tutorial that guides a new developer through their first DevForge workflow.

## Trigger
```
/quickstart
```

## Workflow

### Phase 1: Verify Setup
```
1. Check DevForge is installed:
   - CLAUDE.md exists at project root
   - .claude/agents/ has 8 agents
   - devforge/ has knowledge, skills, rules, templates, memory
   - .devforge/ runtime directory exists

2. Check stack detection:
   - Read devforge/memory/capabilities/stack.md
   - If missing, run /init first and guide user through it

3. Report readiness:
   "DevForge is ready. Stack: [detected]. Let's build your first feature."
```

### Phase 2: Choose a Simple Feature
```
1. Ask user: "What simple feature would you like to build?
   Examples: user profile page, contact form, search bar, settings page"

2. If user is unsure, suggest: "Let's build a health check endpoint —
   it's simple, useful, and touches all layers."

3. Confirm scope: "This looks like a [fullstack/frontend/backend] task
   touching ~[N] files. Perfect for a quickstart."
```

### Phase 3: Guided /feature Flow
```
Execute /feature with extra explanation at each step:

1. DISCOVERY (architect):
   "Step 1: The architect agent is asking questions to understand
   what we're building. Answer naturally."
   → Run architect discovery (shortened to 2 rounds for quickstart)

2. DESIGN (architect):
   "Step 2: The architect designed the approach. Here's the Feature Spec.
   This is the contract that guides implementation."
   → Show Feature Spec summary

3. IMPLEMENTATION (fullstack or specialist):
   "Step 3: Now we implement. The [agent] is writing code following
   the Feature Spec. Watch how it reads existing code first."
   → Run implementation

4. TESTING (qa):
   "Step 4: The QA agent generates tests from the acceptance criteria.
   Every feature gets tests — no exceptions."
   → Run test generation

5. QUALITY GATE (qa):
   "Step 5: FORGE evaluates the code across 5 dimensions:
   Functionality, Organization, Resilience, Growth-ready, Efficiency."
   → Run FORGE and explain the verdict

6. COMMIT:
   "Step 6: Done! Here's the conventional commit.
   Notice it credits all agents involved."
   → Show commit message
```

### Phase 4: What's Next
```
Output:
"Congratulations! You just built your first feature with DevForge.

Here's what you can do next:
- /feature <name>    — Build another feature (full workflow)
- /fix <issue>       — Fix a bug systematically
- /test changed      — Generate tests for recent changes
- /review            — Get a multi-agent code review
- /status            — See your project's health dashboard
- /audit security    — Run a security audit

Your project now has:
- 1 Feature Spec in memory
- Tests with coverage report
- A FORGE assessment baseline

Pro tips:
- DevForge remembers decisions (ADRs) and lessons between sessions
- Use /refactor to clean up code with behavior preservation
- Use /doc to generate documentation automatically
"
```

## Rules
1. Keep explanations concise — this is a tutorial, not a lecture
2. Use the simplest possible feature to demonstrate the workflow
3. If any step fails, explain why and help recover
4. Don't skip any phase — the point is to show the full workflow
5. Celebrate completion — positive reinforcement for first feature
