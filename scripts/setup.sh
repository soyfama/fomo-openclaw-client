#!/usr/bin/env bash
set -euo pipefail

# ─── setup.sh — Personaliza la instancia para un cliente ───────
#
# Uso:
#   ./scripts/setup.sh              # Interactivo (pide cada valor)
#   ./scripts/setup.sh --from-env   # Toma todo de .env
#
# Reemplaza {{PLACEHOLDERS}} en todos los archivos del workspace
# y genera openclaw.json desde openclaw.template.json.
# ────────────────────────────────────────────────────────────────

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

info()  { echo -e "${GREEN}[✓]${NC} $1"; }
warn()  { echo -e "${YELLOW}[!]${NC} $1"; }
error() { echo -e "${RED}[✗]${NC} $1"; exit 1; }

# ─── Load .env if exists ────────────────────────────────

ENV_FILE="$PROJECT_DIR/.env"
if [[ -f "$ENV_FILE" ]]; then
    info "Cargando variables desde .env"
    set -a
    source "$ENV_FILE"
    set +a
fi

# ─── Collect values (interactive or from env) ───────────

ask_or_env() {
    local var_name="$1"
    local prompt="$2"
    local default="${3:-}"
    local current="${!var_name:-$default}"

    if [[ "${FROM_ENV:-}" == "true" ]]; then
        if [[ -z "$current" ]]; then
            error "Variable $var_name no configurada en .env"
        fi
        echo "$current"
        return
    fi

    if [[ -n "$current" ]]; then
        read -rp "$prompt [$current]: " value
        echo "${value:-$current}"
    else
        read -rp "$prompt: " value
        [[ -z "$value" ]] && error "$var_name es requerido"
        echo "$value"
    fi
}

if [[ "${1:-}" == "--from-env" ]]; then
    FROM_ENV=true
fi

echo ""
echo "═══════════════════════════════════════════"
echo "  FOMO OpenClaw — Setup de cliente"
echo "═══════════════════════════════════════════"
echo ""

CLIENT_NAME=$(ask_or_env CLIENT_NAME "Nombre del cliente")
BUSINESS_TYPE=$(ask_or_env BUSINESS_TYPE "Tipo de negocio")
OWNER_NAME=$(ask_or_env OWNER_NAME "Nombre del dueño")
TELEGRAM_BOT_TOKEN=$(ask_or_env TELEGRAM_BOT_TOKEN "Token del bot de Telegram")
OWNER_TELEGRAM_ID=$(ask_or_env OWNER_TELEGRAM_ID "Telegram ID del dueño")
FOMO_CORE_URL=$(ask_or_env FOMO_CORE_URL "URL de fomo-core" "https://core.fomo.com.ar")
PROJECT_API_KEY=$(ask_or_env PROJECT_API_KEY "API key del proyecto (fomo-core)")
AGENT_ID_SALES=$(ask_or_env AGENT_ID_SALES "ID agente Sales")
AGENT_ID_CS=$(ask_or_env AGENT_ID_CS "ID agente CS")
AGENT_ID_OPS=$(ask_or_env AGENT_ID_OPS "ID agente Ops")
TWENTY_URL=$(ask_or_env TWENTY_URL "URL de Twenty CRM" "https://crm.fomo.com.ar")
TWENTY_API_KEY=$(ask_or_env TWENTY_API_KEY "API key de Twenty CRM")

# ─── Replace placeholders ───────────────────────────────

info "Reemplazando placeholders..."

replace_in_file() {
    local file="$1"
    if [[ -f "$file" ]]; then
        sed -i \
            -e "s|{{CLIENT_NAME}}|${CLIENT_NAME}|g" \
            -e "s|{{BUSINESS_TYPE}}|${BUSINESS_TYPE}|g" \
            -e "s|{{OWNER_NAME}}|${OWNER_NAME}|g" \
            -e "s|{{TELEGRAM_BOT_TOKEN}}|${TELEGRAM_BOT_TOKEN}|g" \
            -e "s|{{OWNER_TELEGRAM_ID}}|${OWNER_TELEGRAM_ID}|g" \
            -e "s|{{FOMO_CORE_URL}}|${FOMO_CORE_URL}|g" \
            -e "s|{{PROJECT_API_KEY}}|${PROJECT_API_KEY}|g" \
            -e "s|{{AGENT_ID_SALES}}|${AGENT_ID_SALES}|g" \
            -e "s|{{AGENT_ID_CS}}|${AGENT_ID_CS}|g" \
            -e "s|{{AGENT_ID_OPS}}|${AGENT_ID_OPS}|g" \
            -e "s|{{TWENTY_URL}}|${TWENTY_URL}|g" \
            -e "s|{{TWENTY_API_KEY}}|${TWENTY_API_KEY}|g" \
            "$file"
    fi
}

# Process all workspace files
find "$PROJECT_DIR/workspace" -type f \( -name "*.md" -o -name "*.py" -o -name "*.json" \) | while read -r f; do
    replace_in_file "$f"
done

# Generate openclaw.json from template
replace_in_file "$PROJECT_DIR/openclaw.template.json"
cp "$PROJECT_DIR/openclaw.template.json" "$PROJECT_DIR/openclaw.json"
info "openclaw.json generado"

# ─── Summary ────────────────────────────────────────────

echo ""
echo "═══════════════════════════════════════════"
echo "  Setup completado"
echo "═══════════════════════════════════════════"
echo ""
info "Cliente: $CLIENT_NAME ($BUSINESS_TYPE)"
info "Dueño: $OWNER_NAME"
info "fomo-core: $FOMO_CORE_URL"
info "CRM: $TWENTY_URL"
echo ""
info "Próximo paso: docker compose up -d"
echo ""
