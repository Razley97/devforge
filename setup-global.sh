#!/bin/bash
set -e

# ============================================================
# DevForge Global Setup
# Instala DevForge como comando global en tu PC
# ============================================================

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEVFORGE_HOME="$HOME/.devforge-framework"

echo ""
echo -e "${BLUE}============================================================${NC}"
echo -e "${BLUE}  DevForge Global Setup${NC}"
echo -e "${BLUE}  Instalando como comando global en tu PC${NC}"
echo -e "${BLUE}============================================================${NC}"
echo ""

# --- Step 1: Copy framework to permanent home ---
echo -e "  [1/3] Copiando framework a ${DEVFORGE_HOME}..."

if [ -d "$DEVFORGE_HOME" ]; then
  echo -e "    ${YELLOW}Ya existe una instalacion. Actualizando...${NC}"
  rm -rf "$DEVFORGE_HOME/.claude" "$DEVFORGE_HOME/knowledge" "$DEVFORGE_HOME/skills" \
         "$DEVFORGE_HOME/templates" "$DEVFORGE_HOME/rules" "$DEVFORGE_HOME/memory" \
         "$DEVFORGE_HOME/CLAUDE.md" "$DEVFORGE_HOME/install.sh"
fi

mkdir -p "$DEVFORGE_HOME"

# Copy everything
cp -r "$SCRIPT_DIR/.claude" "$DEVFORGE_HOME/"
cp -r "$SCRIPT_DIR/knowledge" "$DEVFORGE_HOME/"
cp -r "$SCRIPT_DIR/skills" "$DEVFORGE_HOME/"
cp -r "$SCRIPT_DIR/templates" "$DEVFORGE_HOME/"
cp -r "$SCRIPT_DIR/rules" "$DEVFORGE_HOME/"
cp -r "$SCRIPT_DIR/memory" "$DEVFORGE_HOME/"
cp "$SCRIPT_DIR/CLAUDE.md" "$DEVFORGE_HOME/"
cp "$SCRIPT_DIR/install.sh" "$DEVFORGE_HOME/"

echo -e "    ${GREEN}OK${NC} Framework copiado a ~/.devforge-framework/"

# --- Step 2: Create global command ---
echo -e "  [2/3] Creando comando global 'devforge'..."

# Create bin directory if needed
mkdir -p "$HOME/bin"

cat > "$HOME/bin/devforge" << 'DEVFORGE_CMD'
#!/bin/bash
set -e

DEVFORGE_HOME="$HOME/.devforge-framework"

if [ ! -d "$DEVFORGE_HOME" ]; then
  echo "ERROR: DevForge no esta instalado. Ejecuta setup-global.sh primero."
  exit 1
fi

show_help() {
  echo ""
  echo "  DevForge Framework v1.0.0"
  echo "  ========================="
  echo ""
  echo "  Uso:"
  echo "    devforge init       Instalar DevForge en el proyecto actual"
  echo "    devforge update     Actualizar framework en proyecto (preserva memory/rules)"
  echo "    devforge remove     Desinstalar DevForge del proyecto actual"
  echo "    devforge status     Ver si el proyecto tiene DevForge instalado"
  echo "    devforge home       Mostrar ubicacion del framework global"
  echo "    devforge help       Mostrar esta ayuda"
  echo ""
}

cmd_init() {
  echo ""
  echo "  Instalando DevForge en: $(pwd)"
  echo ""
  bash "$DEVFORGE_HOME/install.sh"
}

cmd_update() {
  TARGET_DIR="$(pwd)"

  if [ ! -f "$TARGET_DIR/CLAUDE.md" ] || [ ! -d "$TARGET_DIR/devforge" ]; then
    echo "ERROR: Este proyecto no tiene DevForge instalado. Usa 'devforge init' primero."
    exit 1
  fi

  echo ""
  echo "  Actualizando DevForge en: $TARGET_DIR"
  echo "  (preservando memory/ y rules/)"
  echo ""

  # Update agents and commands
  cp "$DEVFORGE_HOME/.claude/agents/"*.md "$TARGET_DIR/.claude/agents/"
  cp "$DEVFORGE_HOME/.claude/commands/"*.md "$TARGET_DIR/.claude/commands/"
  echo "  OK .claude/agents/ y commands/ actualizados"

  # Update CLAUDE.md
  cp "$TARGET_DIR/CLAUDE.md" "$TARGET_DIR/CLAUDE.md.backup"
  cp "$DEVFORGE_HOME/CLAUDE.md" "$TARGET_DIR/CLAUDE.md"
  echo "  OK CLAUDE.md actualizado (backup en .backup)"

  # Update framework (NOT memory, NOT rules)
  for dir in knowledge skills templates; do
    cp -r "$DEVFORGE_HOME/$dir" "$TARGET_DIR/devforge/"
  done
  echo "  OK knowledge, skills, templates actualizados"

  echo ""
  echo "  DevForge actualizado. memory/ y rules/ preservados."
  echo ""
}

cmd_remove() {
  TARGET_DIR="$(pwd)"

  if [ ! -d "$TARGET_DIR/devforge" ]; then
    echo "Este proyecto no tiene DevForge instalado."
    exit 0
  fi

  read -p "  Desinstalar DevForge de $TARGET_DIR? (y/N) " -n 1 -r
  echo
  if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "  Cancelado."
    exit 0
  fi

  rm -rf "$TARGET_DIR/.claude/agents" "$TARGET_DIR/.claude/commands"
  rm -f "$TARGET_DIR/.claude/settings.json"
  rm -rf "$TARGET_DIR/devforge"
  rm -rf "$TARGET_DIR/.devforge"
  rm -f "$TARGET_DIR/CLAUDE.md"

  if [ -f "$TARGET_DIR/CLAUDE.md.backup" ]; then
    mv "$TARGET_DIR/CLAUDE.md.backup" "$TARGET_DIR/CLAUDE.md"
    echo "  CLAUDE.md.backup restaurado como CLAUDE.md"
  fi

  echo "  DevForge desinstalado de $TARGET_DIR"
}

cmd_status() {
  TARGET_DIR="$(pwd)"
  echo ""
  echo "  Proyecto: $TARGET_DIR"

  if [ -f "$TARGET_DIR/CLAUDE.md" ] && [ -d "$TARGET_DIR/devforge/skills" ]; then
    echo "  Estado:   INSTALADO"
    echo ""
    # Count memory items
    decisions=$(find "$TARGET_DIR/devforge/memory/decisions" -name "*.md" 2>/dev/null | wc -l)
    lessons=$(find "$TARGET_DIR/devforge/memory/lessons" -name "*.md" 2>/dev/null | wc -l)
    patterns=$(find "$TARGET_DIR/devforge/memory/patterns" -name "*.md" 2>/dev/null | wc -l)
    debt=$(find "$TARGET_DIR/devforge/memory/tech-debt" -name "*.md" 2>/dev/null | wc -l)
    echo "  Memoria del proyecto:"
    echo "    Decisions (ADRs): $decisions"
    echo "    Lessons:          $lessons"
    echo "    Patterns:         $patterns"
    echo "    Tech Debt:        $debt"
  else
    echo "  Estado:   NO INSTALADO"
    echo ""
    echo "  Ejecuta 'devforge init' para instalar."
  fi
  echo ""
}

cmd_home() {
  echo "  DevForge home: $DEVFORGE_HOME"
}

# --- Route command ---
case "${1:-help}" in
  init)    cmd_init ;;
  update)  cmd_update ;;
  remove)  cmd_remove ;;
  status)  cmd_status ;;
  home)    cmd_home ;;
  help|*)  show_help ;;
esac
DEVFORGE_CMD

chmod +x "$HOME/bin/devforge"

echo -e "    ${GREEN}OK${NC} Comando 'devforge' creado en ~/bin/"

# --- Step 3: Ensure ~/bin is in PATH ---
echo -e "  [3/3] Verificando PATH..."

PATH_LINE='export PATH="$HOME/bin:$PATH"'

# Detect current shell and appropriate profile
detect_shell_profile() {
  local current_shell="${SHELL:-/bin/bash}"
  local shell_name=$(basename "$current_shell")

  case "$shell_name" in
    zsh)
      if [ -f "$HOME/.zshrc" ]; then echo "$HOME/.zshrc"
      else echo "$HOME/.zprofile"; fi
      ;;
    fish)
      echo "$HOME/.config/fish/config.fish"
      ;;
    bash|*)
      if [ -f "$HOME/.bashrc" ]; then echo "$HOME/.bashrc"
      elif [ -f "$HOME/.bash_profile" ]; then echo "$HOME/.bash_profile"
      elif [ -f "$HOME/.profile" ]; then echo "$HOME/.profile"
      else echo "$HOME/.bashrc"; fi
      ;;
  esac
}

PROFILE_FILE=$(detect_shell_profile)
SHELL_NAME=$(basename "${SHELL:-/bin/bash}")

if echo "$PATH" | grep -q "$HOME/bin"; then
  echo -e "    ${GREEN}OK${NC} ~/bin ya esta en PATH"
else
  if [ -f "$PROFILE_FILE" ] && grep -qF 'HOME/bin' "$PROFILE_FILE" 2>/dev/null; then
    echo -e "    ${GREEN}OK${NC} PATH ya configurado en $PROFILE_FILE (recarga con: source $PROFILE_FILE)"
  else
    # Write shell-appropriate PATH config
    mkdir -p "$(dirname "$PROFILE_FILE")"
    if [ "$SHELL_NAME" = "fish" ]; then
      echo 'set -gx PATH $HOME/bin $PATH' >> "$PROFILE_FILE"
    else
      echo "$PATH_LINE" >> "$PROFILE_FILE"
    fi
    echo -e "    ${GREEN}OK${NC} PATH agregado a $PROFILE_FILE"
    echo -e "    ${YELLOW}Ejecuta: source $PROFILE_FILE  (o abre nueva terminal)${NC}"
  fi
fi

# PowerShell hint for Windows users
if [[ "$OS" == "Windows_NT" ]] || [[ "$(uname -s)" == MINGW* ]] || [[ "$(uname -s)" == MSYS* ]]; then
  echo ""
  echo -e "    ${YELLOW}Windows detectado. Para PowerShell, agrega manualmente:${NC}"
  echo "    \$env:Path = \"\$HOME\\bin;\" + \$env:Path"
  echo "    O agrega $HOME/bin al PATH del sistema via Configuracion > Variables de Entorno"
fi

# --- Done ---
echo ""
echo -e "${GREEN}============================================================${NC}"
echo -e "${GREEN}  DevForge instalado globalmente!${NC}"
echo -e "${GREEN}============================================================${NC}"
echo ""
echo "  Framework en:  ~/.devforge-framework/"
echo "  Comando en:    ~/bin/devforge"
echo "  Shell:         $SHELL_NAME (profile: $PROFILE_FILE)"
echo ""
echo -e "  ${BLUE}Uso:${NC}"
echo "    cd /ruta/a/mi-proyecto"
echo "    devforge init       # instalar en proyecto"
echo "    devforge update     # actualizar framework"
echo "    devforge status     # ver estado"
echo "    devforge remove     # desinstalar del proyecto"
echo ""
echo -e "  ${YELLOW}Si 'devforge' no se reconoce, ejecuta:${NC}"
echo "    source $PROFILE_FILE"
echo "    (o abre una nueva terminal)"
echo ""
