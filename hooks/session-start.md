# Session Start Hook

Copy this bash script to `hooks/session-start` (no extension) and make it executable.

```bash
#!/bin/bash
# DevForge Framework — Session Start Hook

echo "================================================================"
echo "  DevForge Framework v1.0.0"
echo "  Multi-Agent Web Development System"
echo "================================================================"
echo ""
echo "  Protocols: RADAR (decisions) | FORGE (quality gate)"
echo ""
echo "  Commands:"
echo "    /init              Bootstrap DevForge in project"
echo "    /feature <name>    Build complete feature"
echo "    /fix <issue>       Systematic bug fix"
echo "    /refactor <scope>  Guided refactoring"
echo "    /review <target>   Multi-agent code review"
echo "    /test <scope>      Generate/run tests"
echo "    /deploy <env>      Deploy to environment"
echo "    /audit <type>      Security/perf/a11y audit"
echo "    /status            Project health"
echo "    /doc <scope>       Generate documentation"
echo ""
echo "  Agents: @architect @frontend @backend @fullstack @qa @devops @security"
echo ""

# Show project stats if DevForge is initialized
if [ -d "devforge/memory" ]; then
  ADR_COUNT=$(find devforge/memory/decisions/ -name '*.md' 2>/dev/null | wc -l)
  LESSON_COUNT=$(find devforge/memory/lessons/ -name '*.md' 2>/dev/null | wc -l)
  DEBT_COUNT=$(find devforge/memory/tech-debt/ -name '*.md' 2>/dev/null | wc -l)
  PATTERN_COUNT=$(find devforge/memory/patterns/ -name '*.md' 2>/dev/null | wc -l)
  echo "  Memory: ${ADR_COUNT} ADRs | ${LESSON_COUNT} lessons | ${DEBT_COUNT} tech-debt | ${PATTERN_COUNT} patterns"
fi

# Detect stack
if [ -f "package.json" ]; then
  if grep -q '"next"' package.json 2>/dev/null; then
    echo "  Stack: Next.js (detected)"
  elif grep -q '"nuxt"' package.json 2>/dev/null; then
    echo "  Stack: Nuxt (detected)"
  elif grep -q '"svelte"' package.json 2>/dev/null; then
    echo "  Stack: SvelteKit (detected)"
  elif grep -q '"express"' package.json 2>/dev/null; then
    echo "  Stack: Express.js (detected)"
  else
    echo "  Stack: Node.js (detected)"
  fi
elif [ -f "pyproject.toml" ]; then
  echo "  Stack: Python (detected)"
elif [ -f "go.mod" ]; then
  echo "  Stack: Go (detected)"
fi

BRANCH=$(git branch --show-current 2>/dev/null)
if [ -n "$BRANCH" ]; then
  CHANGES=$(git status --porcelain 2>/dev/null | wc -l)
  echo "  Branch: ${BRANCH} | Changes: ${CHANGES}"
fi

echo "================================================================"
```
