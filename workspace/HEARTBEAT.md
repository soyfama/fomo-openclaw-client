# HEARTBEAT.md — Chequeos proactivos

## Cada heartbeat (cada ~30 min)

### 1. Pipeline de ventas
- ¿Hay leads nuevos sin atender?
- ¿Hay oportunidades que necesitan seguimiento?
- Ejecutar: `python3 skills/twenty-crm/crm_query.py leads`

### 2. Estado de agentes
- ¿Hubo respuestas pendientes de Sales/CS/Ops?
- ¿Algún error en invocaciones recientes?

### 3. Memoria
- Registrar eventos importantes del día en `memory/YYYY-MM-DD.md`

## Cuándo reportar al dueño
- Lead calificado nuevo (ICP confirmado)
- Venta cerrada o avance significativo en pipeline
- Problema crítico de soporte
- Métricas semanales (lunes por la mañana)

## Cuándo estar en silencio
- Fuera de horario (22:00 - 08:00) salvo urgencias
- Si no hay novedades desde el último chequeo
- Si el dueño está claramente ocupado
