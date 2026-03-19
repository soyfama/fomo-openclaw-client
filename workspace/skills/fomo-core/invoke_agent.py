#!/usr/bin/env python3
"""
invoke_agent.py — Invoca agentes de fomo-core via REST API.

Uso:
    python3 invoke_agent.py <agent> "<message>" [--context '{"key":"value"}']

Agentes: sales, cs, ops

Env vars requeridas:
    FOMO_CORE_URL, PROJECT_API_KEY, AGENT_ID_SALES, AGENT_ID_CS, AGENT_ID_OPS
"""

import os
import sys
import json
import requests

# ─── Config ──────────────────────────────────────────────

FOMO_CORE_URL = os.environ.get("FOMO_CORE_URL", "https://core.fomo.com.ar")
PROJECT_API_KEY = os.environ.get("PROJECT_API_KEY", "")

AGENT_IDS = {
    "sales": os.environ.get("AGENT_ID_SALES", ""),
    "cs": os.environ.get("AGENT_ID_CS", ""),
    "ops": os.environ.get("AGENT_ID_OPS", ""),
}

# ─── Functions ───────────────────────────────────────────

def invoke_agent(agent_name: str, message: str, context: dict | None = None) -> str:
    """Invoke a fomo-core agent and return its response."""
    agent_id = AGENT_IDS.get(agent_name)
    if not agent_id:
        return f"Error: agente '{agent_name}' no reconocido. Opciones: sales, cs, ops"

    if not PROJECT_API_KEY:
        return "Error: PROJECT_API_KEY no configurada"

    url = f"{FOMO_CORE_URL.rstrip('/')}/api/v1/agents/{agent_id}/invoke"

    payload = {
        "message": message,
    }
    if context:
        payload["context"] = context

    headers = {
        "Authorization": f"Bearer {PROJECT_API_KEY}",
        "Content-Type": "application/json",
    }

    try:
        resp = requests.post(url, json=payload, headers=headers, timeout=120)

        if resp.status_code == 200:
            data = resp.json()
            # fomo-core returns response in 'output' or 'response' field
            return data.get("output") or data.get("response") or json.dumps(data, ensure_ascii=False)
        else:
            return f"Error HTTP {resp.status_code}: {resp.text[:500]}"

    except requests.exceptions.Timeout:
        return "Error: timeout al invocar agente (120s)"
    except requests.exceptions.ConnectionError:
        return f"Error: no se pudo conectar a {FOMO_CORE_URL}"
    except Exception as e:
        return f"Error: {str(e)}"


# ─── CLI ─────────────────────────────────────────────────

def main():
    if len(sys.argv) < 3:
        print("Uso: python3 invoke_agent.py <sales|cs|ops> \"<mensaje>\" [--context '{...}']")
        sys.exit(1)

    agent_name = sys.argv[1].lower()
    message = sys.argv[2]

    context = None
    if "--context" in sys.argv:
        idx = sys.argv.index("--context")
        if idx + 1 < len(sys.argv):
            try:
                context = json.loads(sys.argv[idx + 1])
            except json.JSONDecodeError:
                print("Error: --context debe ser JSON válido")
                sys.exit(1)

    result = invoke_agent(agent_name, message, context)
    print(result)


if __name__ == "__main__":
    main()
