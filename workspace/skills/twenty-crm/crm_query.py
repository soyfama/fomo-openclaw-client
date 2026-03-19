#!/usr/bin/env python3
"""
crm_query.py — Consulta Twenty CRM via REST API.

Uso:
    python3 crm_query.py <comando> [args...]

Comandos:
    leads              — Leads recientes
    pipeline           — Oportunidades abiertas
    companies          — Empresas registradas
    create_lead <name> <phone> <source> <notes> — Crear lead

Env vars requeridas:
    TWENTY_URL, TWENTY_API_KEY
"""

import os
import sys
import json
import requests

# ─── Config ──────────────────────────────────────────────

TWENTY_URL = os.environ.get("TWENTY_URL", "https://crm.fomo.com.ar")
TWENTY_API_KEY = os.environ.get("TWENTY_API_KEY", "")

# ─── Helpers ─────────────────────────────────────────────

def _headers():
    return {
        "Authorization": f"Bearer {TWENTY_API_KEY}",
        "Content-Type": "application/json",
    }

def _get(endpoint: str, params: dict | None = None) -> dict:
    """GET request to Twenty API."""
    url = f"{TWENTY_URL.rstrip('/')}/api{endpoint}"
    resp = requests.get(url, headers=_headers(), params=params, timeout=30)
    if resp.status_code != 200:
        return {"error": f"HTTP {resp.status_code}", "detail": resp.text[:500]}
    return resp.json()

def _post(endpoint: str, data: dict) -> dict:
    """POST request to Twenty API."""
    url = f"{TWENTY_URL.rstrip('/')}/api{endpoint}"
    resp = requests.post(url, headers=_headers(), json=data, timeout=30)
    if resp.status_code not in (200, 201):
        return {"error": f"HTTP {resp.status_code}", "detail": resp.text[:500]}
    return resp.json()

# ─── Commands ────────────────────────────────────────────

def query_leads():
    """Get recent leads."""
    data = _get("/objects/people", {"limit": 20, "order_by": "createdAt:desc"})
    if "error" in data:
        print(f"Error: {data['error']} - {data.get('detail', '')}")
        return

    records = data.get("data", data.get("records", []))
    if not records:
        print("No hay leads registrados.")
        return

    print(f"=== Leads recientes ({len(records)}) ===\n")
    for r in records:
        name = r.get("name", {})
        if isinstance(name, dict):
            full_name = f"{name.get('firstName', '')} {name.get('lastName', '')}".strip()
        else:
            full_name = str(name)
        phone = r.get("phone", "—")
        email = r.get("email", "—")
        created = r.get("createdAt", "—")[:10]
        print(f"  • {full_name} | Tel: {phone} | Email: {email} | Creado: {created}")


def query_pipeline():
    """Get open opportunities."""
    data = _get("/objects/opportunities", {"limit": 20, "order_by": "createdAt:desc"})
    if "error" in data:
        print(f"Error: {data['error']} - {data.get('detail', '')}")
        return

    records = data.get("data", data.get("records", []))
    if not records:
        print("No hay oportunidades en el pipeline.")
        return

    print(f"=== Pipeline ({len(records)} oportunidades) ===\n")
    for r in records:
        name = r.get("name", "Sin nombre")
        stage = r.get("stage", "—")
        amount = r.get("amount", "—")
        close_date = r.get("closeDate", "—")
        if close_date and len(str(close_date)) > 10:
            close_date = str(close_date)[:10]
        print(f"  • {name} | Etapa: {stage} | Monto: {amount} | Cierre: {close_date}")


def query_companies():
    """Get registered companies."""
    data = _get("/objects/companies", {"limit": 20, "order_by": "createdAt:desc"})
    if "error" in data:
        print(f"Error: {data['error']} - {data.get('detail', '')}")
        return

    records = data.get("data", data.get("records", []))
    if not records:
        print("No hay empresas registradas.")
        return

    print(f"=== Empresas ({len(records)}) ===\n")
    for r in records:
        name = r.get("name", "Sin nombre")
        domain = r.get("domainName", "—")
        employees = r.get("employees", "—")
        print(f"  • {name} | Dominio: {domain} | Empleados: {employees}")


def create_lead(name: str, phone: str, source: str, notes: str):
    """Create a new lead (person) in Twenty."""
    # Split name into first/last
    parts = name.strip().split(" ", 1)
    first_name = parts[0]
    last_name = parts[1] if len(parts) > 1 else ""

    payload = {
        "name": {
            "firstName": first_name,
            "lastName": last_name,
        },
        "phone": phone,
        "jobTitle": source,  # Using jobTitle to store source temporarily
    }

    data = _post("/objects/people", payload)
    if "error" in data:
        print(f"Error al crear lead: {data['error']} - {data.get('detail', '')}")
        return

    record_id = data.get("data", {}).get("id", data.get("id", "?"))
    print(f"Lead creado: {name} (ID: {record_id})")
    if notes:
        print(f"  Notas: {notes}")


# ─── CLI ─────────────────────────────────────────────────

COMMANDS = {
    "leads": lambda: query_leads(),
    "pipeline": lambda: query_pipeline(),
    "companies": lambda: query_companies(),
}

def main():
    if not TWENTY_API_KEY:
        print("Error: TWENTY_API_KEY no configurada")
        sys.exit(1)

    if len(sys.argv) < 2:
        print("Uso: python3 crm_query.py <leads|pipeline|companies|create_lead>")
        sys.exit(1)

    command = sys.argv[1].lower()

    if command == "create_lead":
        if len(sys.argv) < 6:
            print('Uso: python3 crm_query.py create_lead "Nombre" "Teléfono" "Fuente" "Notas"')
            sys.exit(1)
        create_lead(sys.argv[2], sys.argv[3], sys.argv[4], sys.argv[5])
    elif command in COMMANDS:
        COMMANDS[command]()
    else:
        print(f"Comando desconocido: {command}")
        print("Comandos: leads, pipeline, companies, create_lead")
        sys.exit(1)


if __name__ == "__main__":
    main()
