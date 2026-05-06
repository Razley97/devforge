#!/bin/bash
set -e

# ============================================================
# DevForge Framework Installer v1.0.0
# Multi-Agent Web Development System for Claude Code
# ============================================================

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

# Source = where this script lives (devforge distribution)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Target = current working directory (your project)
TARGET_DIR="$(pwd)"

echo ""
echo -e "${BLUE}============================================================${NC}"
echo -e "${BLUE}  DevForge Framework v1.0.0 — Installer${NC}"
echo -e "${BLUE}  Multi-Agent Web Development System for Claude Code${NC}"
echo -e "${BLUE}============================================================${NC}"
echo ""
echo -e "  Source:  ${SCRIPT_DIR}"
echo -e "  Target:  ${TARGET_DIR}"
echo ""

# Safety: don't install into devforge source itself
if [ "$SCRIPT_DIR" = "$TARGET_DIR" ]; then
  echo -e "${RED}ERROR: No puedes instalar DevForge en su propio directorio.${NC}"
  echo "Ejecuta desde la raiz de tu proyecto:"
  echo "  cd /path/to/tu-proyecto && bash $0"
  exit 1
fi

# Check if already installed
if [ -d "$TARGET_DIR/devforge/skills" ] && [ -f "$TARGET_DIR/CLAUDE.md" ]; then
  echo -e "${YELLOW}DevForge ya esta instalado en este proyecto.${NC}"
  read -p "Reinstalar? (sobrescribe framework, preserva memory/) (y/N) " -n 1 -r
  echo
  if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Instalacion cancelada."
    exit 0
  fi
fi

echo -e "${GREEN}Instalando DevForge...${NC}"
echo ""

# --- Step 1: .claude/ (agents, commands, settings) ---
echo -e "  [1/6] Configurando .claude/ (agents, commands, settings)..."

mkdir -p "$TARGET_DIR/.claude/agents"
mkdir -p "$TARGET_DIR/.claude/commands"

cp "$SCRIPT_DIR/.claude/agents/"*.md "$TARGET_DIR/.claude/agents/"
cp "$SCRIPT_DIR/.claude/commands/"*.md "$TARGET_DIR/.claude/commands/"

if [ ! -f "$TARGET_DIR/.claude/settings.json" ]; then
  cp "$SCRIPT_DIR/.claude/settings.json" "$TARGET_DIR/.claude/settings.json"
  echo "    Creado .claude/settings.json"
else
  echo "    .claude/settings.json ya existe — preservando customizaciones"
fi

echo -e "    ${GREEN}OK${NC} 8 agents, 10 commands instalados"

# --- Step 2: CLAUDE.md ---
echo -e "  [2/6] Configurando CLAUDE.md..."

if [ -f "$TARGET_DIR/CLAUDE.md" ]; then
  cp "$TARGET_DIR/CLAUDE.md" "$TARGET_DIR/CLAUDE.md.backup"
  echo "    CLAUDE.md existente respaldado en CLAUDE.md.backup"
fi

cp "$SCRIPT_DIR/CLAUDE.md" "$TARGET_DIR/CLAUDE.md"
echo -e "    ${GREEN}OK${NC} CLAUDE.md instalado en raiz del proyecto"

# --- Step 3: devforge/ (knowledge, skills, rules, templates) ---
echo -e "  [3/6] Configurando devforge/ (knowledge, skills, rules, templates)..."

mkdir -p "$TARGET_DIR/devforge"

# Framework files: always overwrite
for dir in knowledge skills templates; do
  if [ -d "$SCRIPT_DIR/$dir" ]; then
    cp -r "$SCRIPT_DIR/$dir" "$TARGET_DIR/devforge/"
  fi
done

# Rules: preserve if customized
if [ ! -d "$TARGET_DIR/devforge/rules" ]; then
  if [ -d "$SCRIPT_DIR/rules" ]; then
    cp -r "$SCRIPT_DIR/rules" "$TARGET_DIR/devforge/"
    echo "    Creado devforge/rules/"
  fi
else
  echo "    devforge/rules/ ya existe — preservando customizaciones"
fi

echo -e "    ${GREEN}OK${NC} knowledge, skills, templates, rules"

# --- Step 4: memory/ ---
echo -e "  [4/6] Inicializando devforge/memory/..."

mkdir -p "$TARGET_DIR/devforge/memory/decisions"
mkdir -p "$TARGET_DIR/devforge/memory/lessons/technical"
mkdir -p "$TARGET_DIR/devforge/memory/lessons/process"
mkdir -p "$TARGET_DIR/devforge/memory/lessons/performance"
mkdir -p "$TARGET_DIR/devforge/memory/patterns"
mkdir -p "$TARGET_DIR/devforge/memory/tech-debt"
mkdir -p "$TARGET_DIR/devforge/memory/capabilities"

echo -e "    ${GREEN}OK${NC} Estructura de memoria inicializada"

# --- Step 5: .devforge/ (runtime, gitignored) ---
echo -e "  [5/6] Configurando .devforge/ (runtime)..."

mkdir -p "$TARGET_DIR/.devforge/sessions"
mkdir -p "$TARGET_DIR/.devforge/cache"

echo -e "    ${GREEN}OK${NC} Directorio runtime creado"

# --- Step 6: .gitignore ---
echo -e "  [6/6] Actualizando .gitignore..."

GITIGNORE="$TARGET_DIR/.gitignore"

add_gitignore() {
  local pattern="$1"
  if [ -f "$GITIGNORE" ]; then
    if ! grep -qxF "$pattern" "$GITIGNORE" 2>/dev/null; then
      echo "$pattern" >> "$GITIGNORE"
    fi
  else
    echo "$pattern" > "$GITIGNORE"
  fi
}

add_gitignore ".devforge/"
add_gitignore ".claude/settings.local.json"

echo -e "    ${GREEN}OK${NC} .gitignore actualizado"

# --- Done ---
echo ""
echo -e "${GREEN}============================================================${NC}"
echo -e "${GREEN}  DevForge instalado correctamente!${NC}"
echo -e "${GREEN}============================================================${NC}"
echo ""
echo "  Proyecto: $TARGET_DIR"
echo ""
echo "  Archivos creados:"
echo "    .claude/agents/       — 8 agentes especializados"
echo "    .claude/commands/     — 10 comandos slash"
echo "    .claude/settings.json — Permisos"
echo "    CLAUDE.md             — Instrucciones maestras"
echo "    devforge/knowledge/   — 7 guias de referencia"
echo "    devforge/skills/      — 11 protocolos de skills"
echo "    devforge/rules/       — 8 guardrails"
echo "    devforge/templates/   — 6 templates de output"
echo "    devforge/memory/      — Conocimiento persistente (vacio)"
echo "    .devforge/            — Runtime state (gitignored)"
echo ""
echo -e "  ${BLUE}Siguientes pasos:${NC}"
echo "    1. Abrir Claude Code:  claude"
echo "    2. Inicializar:        /init"
echo "    3. Empezar a trabajar: /feature mi-primera-feature"
echo ""
