# Skill: fomo-core — Invocación de agentes

## Descripción
Invoca agentes especializados de fomo-core (Sales, CS, Ops) via REST API.

## Cuándo usar
- El dueño pregunta algo sobre ventas, leads, pipeline → **Sales**
- Hay un reclamo o consulta de un cliente → **CS**
- Se necesita algo operativo (inventario, procesos, logística) → **Ops**

## Uso

```bash
# Invocar agente de ventas
python3 skills/fomo-core/invoke_agent.py sales "Calificar lead: empresa X, contacto Y, interesado en Z"

# Invocar soporte al cliente
python3 skills/fomo-core/invoke_agent.py cs "Cliente reclama demora en pedido #1234"

# Invocar operaciones
python3 skills/fomo-core/invoke_agent.py ops "Estado del inventario de producto A"
```

## Parámetros

| Param | Descripción |
|-------|-------------|
| `agent` | `sales`, `cs`, u `ops` |
| `message` | Texto del mensaje/instrucción para el agente |
| `--context` | (opcional) JSON con contexto adicional |

## Configuración requerida (env vars)

- `FOMO_CORE_URL` — URL base de fomo-core (default: https://core.fomo.com.ar)
- `PROJECT_API_KEY` — API key del proyecto del cliente
- `AGENT_ID_SALES` — ID del agente Sales
- `AGENT_ID_CS` — ID del agente CS
- `AGENT_ID_OPS` — ID del agente Ops

## Respuesta

El script imprime la respuesta del agente en texto plano. En caso de error, imprime el código HTTP y el mensaje de error.
