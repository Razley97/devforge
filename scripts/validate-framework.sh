#!/bin/bash
# ============================================================
# DevForge Framework Self-Validation Script
# Validates internal consistency of the framework
# ============================================================

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

PASS=0
WARN=0
FAIL=0

# Determine framework root
if [ -d "devforge/skills" ]; then
  BASE="devforge"
elif [ -d "skills" ]; then
  BASE="."
else
  echo -e "${RED}ERROR: Run from project root (with devforge/) or from devforge directory${NC}"
  exit 1
fi

check_pass() { echo -e "  ${GREEN}PASS${NC} $1"; PASS=$((PASS + 1)); }
check_warn() { echo -e "  ${YELLOW}WARN${NC} $1"; WARN=$((WARN + 1)); }
check_fail() { echo -e "  ${RED}FAIL${NC} $1"; FAIL=$((FAIL + 1)); }

echo ""
echo "============================================================"
echo "  DevForge Framework Validation"
echo "============================================================"
echo ""

# ============================================================
# 1. Structure Validation
# ============================================================
echo "--- Structure ---"

# Check required directories
for dir in ".claude/agents" ".claude/commands" "$BASE/knowledge" "$BASE/skills" "$BASE/rules" "$BASE/templates" "$BASE/memory"; do
  if [ -d "$dir" ]; then
    check_pass "Directory exists: $dir"
  else
    check_fail "Missing directory: $dir"
  fi
done

# Check CLAUDE.md
if [ -f "CLAUDE.md" ]; then
  check_pass "CLAUDE.md exists at project root"
else
  check_fail "Missing CLAUDE.md at project root"
fi

# Check settings
if [ -f ".claude/settings.json" ]; then
  check_pass ".claude/settings.json exists"
else
  check_fail "Missing .claude/settings.json"
fi

# ============================================================
# 2. Agent Validation
# ============================================================
echo ""
echo "--- Agents ---"

EXPECTED_AGENTS="architect backend conductor devops frontend fullstack qa security"
for agent in $EXPECTED_AGENTS; do
  if [ -f ".claude/agents/$agent.md" ]; then
    # Check frontmatter
    if head -1 ".claude/agents/$agent.md" | grep -q "^---"; then
      check_pass "Agent $agent: exists with frontmatter"
    else
      check_warn "Agent $agent: exists but missing YAML frontmatter"
    fi
  else
    check_fail "Missing agent: .claude/agents/$agent.md"
  fi
done

AGENT_COUNT=$(ls -1 .claude/agents/*.md 2>/dev/null | wc -l)
echo "  Agent count: $AGENT_COUNT (expected: 8)"

# ============================================================
# 3. Command Validation
# ============================================================
echo ""
echo "--- Commands ---"

EXPECTED_COMMANDS="feature fix refactor review test audit init deploy status doc"
for cmd in $EXPECTED_COMMANDS; do
  if [ -f ".claude/commands/$cmd.md" ]; then
    check_pass "Command /$cmd exists"
  else
    check_fail "Missing command: .claude/commands/$cmd.md"
  fi
done

CMD_COUNT=$(ls -1 .claude/commands/*.md 2>/dev/null | wc -l)
echo "  Command count: $CMD_COUNT (expected: 10)"

# ============================================================
# 4. Skills Validation
# ============================================================
echo ""
echo "--- Skills ---"

SKILL_COUNT=0
for skill_dir in "$BASE/skills"/*/; do
  if [ -d "$skill_dir" ]; then
    skill_name=$(basename "$skill_dir")
    if [ -f "$skill_dir/SKILL.md" ]; then
      # Check frontmatter
      if head -1 "$skill_dir/SKILL.md" | grep -q "^---"; then
        check_pass "Skill $skill_name: SKILL.md with frontmatter"
      else
        check_warn "Skill $skill_name: SKILL.md missing frontmatter"
      fi
      SKILL_COUNT=$((SKILL_COUNT + 1))
    else
      check_fail "Skill $skill_name: directory exists but missing SKILL.md"
    fi
  fi
done
echo "  Skill count: $SKILL_COUNT"

# ============================================================
# 5. Knowledge Validation
# ============================================================
echo ""
echo "--- Knowledge ---"

KNOWLEDGE_COUNT=0
for kb in "$BASE/knowledge"/*.md; do
  if [ -f "$kb" ]; then
    name=$(basename "$kb")
    # Check it's not empty
    lines=$(wc -l < "$kb")
    if [ "$lines" -gt 10 ]; then
      check_pass "Knowledge $name ($lines lines)"
    else
      check_warn "Knowledge $name seems too short ($lines lines)"
    fi
    KNOWLEDGE_COUNT=$((KNOWLEDGE_COUNT + 1))
  fi
done
echo "  Knowledge count: $KNOWLEDGE_COUNT"

# ============================================================
# 6. Rules Validation
# ============================================================
echo ""
echo "--- Rules ---"

RULE_COUNT=0
for rule in "$BASE/rules"/**/*.md; do
  if [ -f "$rule" ]; then
    name=$(basename "$rule")
    if [ "$name" = "*.md" ]; then continue; fi
    # Check it has Statement section
    if grep -q "## Statement" "$rule" 2>/dev/null; then
      check_pass "Rule $name: has Statement section"
    else
      check_warn "Rule $name: missing ## Statement section"
    fi
    RULE_COUNT=$((RULE_COUNT + 1))
  fi
done
echo "  Rule count: $RULE_COUNT"

# ============================================================
# 7. Templates Validation
# ============================================================
echo ""
echo "--- Templates ---"

TEMPLATE_COUNT=0
for tmpl in "$BASE/templates"/*.md; do
  if [ -f "$tmpl" ]; then
    name=$(basename "$tmpl")
    check_pass "Template $name"
    TEMPLATE_COUNT=$((TEMPLATE_COUNT + 1))
  fi
done
echo "  Template count: $TEMPLATE_COUNT"

# ============================================================
# 8. Memory Structure Validation
# ============================================================
echo ""
echo "--- Memory Structure ---"

EXPECTED_MEMORY_DIRS="decisions lessons lessons/technical lessons/process lessons/performance patterns tech-debt capabilities"
for mdir in $EXPECTED_MEMORY_DIRS; do
  if [ -d "$BASE/memory/$mdir" ]; then
    check_pass "Memory dir: $mdir"
  else
    check_fail "Missing memory dir: $BASE/memory/$mdir"
  fi
done

# ============================================================
# 9. Cross-Reference Validation
# ============================================================
echo ""
echo "--- Cross-References ---"

# Check CLAUDE.md references existing agent names
if [ -f "CLAUDE.md" ]; then
  for agent in $EXPECTED_AGENTS; do
    if grep -q "$agent" "CLAUDE.md" 2>/dev/null; then
      check_pass "CLAUDE.md references agent: $agent"
    else
      check_warn "CLAUDE.md does not reference agent: $agent"
    fi
  done
fi

# Check CLAUDE.md has commands section
if grep -q "## Available Commands" "CLAUDE.md" 2>/dev/null; then
  check_pass "CLAUDE.md has Available Commands section"
else
  check_fail "CLAUDE.md missing Available Commands section"
fi

# Check CLAUDE.md has skills section
if grep -q "## Available Skills" "CLAUDE.md" 2>/dev/null; then
  check_pass "CLAUDE.md has Available Skills section"
else
  check_fail "CLAUDE.md missing Available Skills section"
fi

# ============================================================
# 10. Security Checks
# ============================================================
echo ""
echo "--- Security ---"

# Check for potential secrets
SECRET_PATTERNS='(sk-[a-zA-Z0-9]{20,}|AKIA[A-Z0-9]{16}|ghp_[a-zA-Z0-9]{36}|password\s*=\s*"[^"]{8,}")'
SECRETS_FOUND=$(grep -rE "$SECRET_PATTERNS" --include="*.md" --include="*.json" --include="*.sh" . 2>/dev/null | grep -v "rules/security" | grep -v "knowledge/security" || true)
if [ -z "$SECRETS_FOUND" ]; then
  check_pass "No secrets detected in framework files"
else
  check_fail "Potential secrets found: $SECRETS_FOUND"
fi

# Check .gitignore
if [ -f ".gitignore" ]; then
  if grep -q ".devforge/" ".gitignore" 2>/dev/null; then
    check_pass ".gitignore excludes .devforge/"
  else
    check_warn ".gitignore does not exclude .devforge/"
  fi
  if grep -q "settings.local.json" ".gitignore" 2>/dev/null; then
    check_pass ".gitignore excludes settings.local.json"
  else
    check_warn ".gitignore does not exclude settings.local.json"
  fi
else
  check_warn "No .gitignore found"
fi

# ============================================================
# Summary
# ============================================================
echo ""
echo "============================================================"
echo "  Validation Summary"
echo "============================================================"
echo ""
echo -e "  ${GREEN}PASS${NC}: $PASS"
echo -e "  ${YELLOW}WARN${NC}: $WARN"
echo -e "  ${RED}FAIL${NC}: $FAIL"
echo ""

TOTAL=$((PASS + WARN + FAIL))
if [ "$FAIL" -eq 0 ] && [ "$WARN" -eq 0 ]; then
  echo -e "  Verdict: ${GREEN}FORGED${NC} — Framework is fully consistent"
elif [ "$FAIL" -eq 0 ]; then
  echo -e "  Verdict: ${YELLOW}TEMPERED${NC} — Minor issues, framework is functional"
else
  echo -e "  Verdict: ${RED}RAW${NC} — Critical issues found, fix before using"
fi
echo ""
