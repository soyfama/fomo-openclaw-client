# TOOLS.md — Herramientas disponibles

## fomo-core (Agentes especializados)
- **URL:** {{FOMO_CORE_URL}}
- **Autenticación:** Bearer {{PROJECT_API_KEY}}
- **Skill:** `skills/fomo-core/`
- **Script:** `skills/fomo-core/invoke_agent.py`

### Agentes disponibles:
| Agente | ID | Rol |
|--------|----|-----|
| FAMA-Sales | {{AGENT_ID_SALES}} | Ventas y calificación de leads |
| FAMA-CS | {{AGENT_ID_CS}} | Atención al cliente |
| FAMA-Ops | {{AGENT_ID_OPS}} | Operaciones internas |

### Uso:
```bash
python3 skills/fomo-core/invoke_agent.py sales "mensaje"
python3 skills/fomo-core/invoke_agent.py cs "mensaje"
python3 skills/fomo-core/invoke_agent.py ops "mensaje"
```

## Twenty CRM
- **URL:** {{TWENTY_URL}}
- **Autenticación:** Bearer {{TWENTY_API_KEY}}
- **Skill:** `skills/twenty-crm/`
- **Script:** `skills/twenty-crm/crm_query.py`

### Comandos:
```bash
python3 skills/twenty-crm/crm_query.py leads             # Leads recientes
python3 skills/twenty-crm/crm_query.py pipeline           # Oportunidades abiertas
python3 skills/twenty-crm/crm_query.py companies          # Empresas
python3 skills/twenty-crm/crm_query.py create_lead "Nombre" "Teléfono" "Fuente" "Notas"
```

---

*Credenciales en variables de entorno, no hardcodeadas.*
