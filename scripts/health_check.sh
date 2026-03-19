#!/usr/bin/env bash
set -euo pipefail

# ─── health_check.sh — Verifica que todo esté funcionando ──────

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

PASS=0
FAIL=0

check() {
    local name="$1"
    local result="$2"
    if [[ "$result" == "ok" ]]; then
        echo -e "  ${GREEN}✓${NC} $name"
        ((PASS++))
    else
        echo -e "  ${RED}✗${NC} $name — $result"
        ((FAIL++))
    fi
}

echo ""
echo "═══════════════════════════════════════════"
echo "  FOMO OpenClaw — Health Check"
echo "═══════════════════════════════════════════"
echo ""

# ─── 1. Config files ────────────────────────────────────

echo "📁 Archivos de configuración"

if [[ -f "$PROJECT_DIR/openclaw.json" ]]; then
    check "openclaw.json existe" "ok"
else
    check "openclaw.json existe" "no encontrado"
fi

for f in SOUL.md AGENTS.md USER.md IDENTITY.md TOOLS.md; do
    if [[ -f "$PROJECT_DIR/workspace/$f" ]]; then
        check "workspace/$f" "ok"
    else
        check "workspace/$f" "no encontrado"
    fi
done

# ─── 2. Placeholders check ──────────────────────────────

echo ""
echo "🔍 Placeholders sin reemplazar"

remaining=$(grep -r '{{' "$PROJECT_DIR/workspace/" --include="*.md" --include="*.py" -l 2>/dev/null || true)
if [[ -z "$remaining" ]]; then
    check "Sin placeholders pendientes" "ok"
else
    for f in $remaining; do
        check "Placeholders en $(basename "$f")" "tiene {{...}} sin reemplazar"
    done
fi

# ─── 3. Skills ──────────────────────────────────────────

echo ""
echo "🛠️  Skills"

for skill in fomo-core twenty-crm; do
    if [[ -f "$PROJECT_DIR/workspace/skills/$skill/SKILL.md" ]]; then
        check "Skill $skill" "ok"
    else
        check "Skill $skill" "SKILL.md no encontrado"
    fi
done

if [[ -f "$PROJECT_DIR/workspace/skills/fomo-core/invoke_agent.py" ]]; then
    check "invoke_agent.py" "ok"
else
    check "invoke_agent.py" "no encontrado"
fi

if [[ -f "$PROJECT_DIR/workspace/skills/twenty-crm/crm_query.py" ]]; then
    check "crm_query.py" "ok"
else
    check "crm_query.py" "no encontrado"
fi

# ─── 4. Environment ─────────────────────────────────────

echo ""
echo "🔑 Variables de entorno"

for var in FOMO_CORE_URL PROJECT_API_KEY TWENTY_URL TWENTY_API_KEY AGENT_ID_SALES AGENT_ID_CS AGENT_ID_OPS; do
    if [[ -n "${!var:-}" ]]; then
        check "$var" "ok"
    else
        check "$var" "no configurada"
    fi
done

# ─── 5. Connectivity ────────────────────────────────────

echo ""
echo "🌐 Conectividad"

FOMO_CORE_URL="${FOMO_CORE_URL:-https://core.fomo.com.ar}"
TWENTY_URL="${TWENTY_URL:-https://crm.fomo.com.ar}"

if curl -sf --max-time 5 "$FOMO_CORE_URL/health" > /dev/null 2>&1; then
    check "fomo-core ($FOMO_CORE_URL)" "ok"
else
    check "fomo-core ($FOMO_CORE_URL)" "no responde"
fi

if curl -sf --max-time 5 "$TWENTY_URL" > /dev/null 2>&1; then
    check "Twenty CRM ($TWENTY_URL)" "ok"
else
    check "Twenty CRM ($TWENTY_URL)" "no responde"
fi

# ─── Summary ────────────────────────────────────────────

echo ""
echo "─────────────────────────────────────────"
echo -e "  Resultado: ${GREEN}${PASS} ok${NC} / ${RED}${FAIL} errores${NC}"
echo "─────────────────────────────────────────"
echo ""

if [[ $FAIL -gt 0 ]]; then
    exit 1
fi
