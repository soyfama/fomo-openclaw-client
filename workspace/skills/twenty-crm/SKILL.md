# Skill: twenty-crm — Consultas al CRM

## Descripción
Consulta y gestiona datos en Twenty CRM (leads, pipeline, empresas).

## Cuándo usar
- Ver leads recientes o pipeline de ventas
- Crear un lead nuevo
- Consultar empresas registradas
- Obtener métricas de ventas

## Uso

```bash
# Ver leads recientes
python3 skills/twenty-crm/crm_query.py leads

# Ver pipeline (oportunidades abiertas)
python3 skills/twenty-crm/crm_query.py pipeline

# Ver empresas
python3 skills/twenty-crm/crm_query.py companies

# Crear lead nuevo
python3 skills/twenty-crm/crm_query.py create_lead "Juan Pérez" "+5491112345678" "WhatsApp" "Interesado en presupuesto"
```

## Configuración requerida (env vars)

- `TWENTY_URL` — URL de Twenty CRM (default: https://crm.fomo.com.ar)
- `TWENTY_API_KEY` — API key del proyecto

## Respuesta

El script imprime los resultados formateados en texto. Para leads y pipeline, muestra los 20 más recientes. Los errores se imprimen con código HTTP y detalle.
