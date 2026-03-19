# Arquitectura FOMO — Estado actual y roadmap
*Última actualización: 2026-03-19*

---

## El stack completo

```
┌─────────────────────────────────────────────────────────┐
│                    INTERFACES                           │
│                                                         │
│   Mariano / Guille                  Clientes FOMO       │
│   (Telegram directo)              (WhatsApp / Telegram) │
└──────────────┬──────────────────────────┬───────────────┘
               │                          │
               ▼                          ▼
┌──────────────────────┐    ┌─────────────────────────────┐
│  AGORA (OpenClaw)    │    │       fomo-core              │
│  Puerto 18791        │    │   core.fomo.com.ar          │
│  Chief of Staff +    │◄──►│                             │
│  FAMA-Manager        │    │  ┌──────────────────────┐   │
│                      │    │  │ Proyecto fomo-internal│   │
│  - Habla con Mariano │    │  │                      │   │
│  - Habla con Guille  │    │  │  FAMA-Sales          │   │
│  - Orquesta agentes  │    │  │  (Kimi K2.5)         │   │
│  - Ve el pipeline    │    │  │  Atiende leads inbound│   │
│  - Toma decisiones   │    │  │                      │   │
└──────────────────────┘    │  │  FAMA-CS             │   │
                            │  │  (MiniMax M2.5)      │   │
                            │  │  Soporte a clientes  │   │
                            │  │                      │   │
                            │  │  FAMA-Ops            │   │
                            │  │  (Sonnet 4.6)        │   │
                            │  │  Operaciones internas│   │
                            │  └──────────────────────┘   │
                            │                             │
                            │  Proyectos por cliente:     │
                            │  - Cliente A (concesionaria)│
                            │  - Cliente B (ferretería)   │
                            │  - ...                      │
                            └─────────────────────────────┘
```

---

## AGORA = Manager + CoS

AGORA tiene dos roles en uno:

### 1. Chief of Staff (OpenClaw - Telegram)
- Canal directo con Mariano y Guillermina
- Memoria, contexto, proactividad
- Sabe todo sobre el negocio
- Puede ejecutar tareas operativas

### 2. FAMA-Manager (dentro de fomo-core)
- Orquesta los otros agentes (Sales, CS, Ops)
- Ve el pipeline completo en Twenty CRM
- Toma decisiones de escalación
- Reporta métricas a los socios

**La conexión:** AGORA (OpenClaw) invoca FAMA-Manager en fomo-core vía `POST /api/v1/agents/:id/invoke`. Desde afuera parece una sola entidad; por dentro son dos capas.

---

## Estado actual (2026-03-19)

### ✅ Funcionando
| Sistema | URL / Estado | Notas |
|---------|-------------|-------|
| fomo-core | core.fomo.com.ar | Corriendo, DB lista |
| Twenty CRM | crm.fomo.com.ar | TWENTY_API_KEY cargada |
| fomo-core-dashboard | fomo-core-dashboard.fomo.com.ar | Deployado |
| FAMA (yo) | Telegram activo | OpenClaw principal |
| Dokploy | panel.fomo.com.ar | Token auto-refresh diario |

### 🔴 Pendiente crítico
| Item | Bloqueado por | Prioridad |
|------|--------------|-----------|
| AGORA activo | Iniciar servicio systemd | Alta |
| ANTHROPIC_API_KEY en fomo-core | Clave de Anthropic | Alta |
| Seed agentes en DB | Correr script seed | Media |
| AGORA ↔ fomo-core skill | Ambos running + configurar | Media |
| Guillermina como allowFrom en AGORA | Su Telegram ID | Media |

### ⚙️ Configurado pero sin activar
| Item | Dónde | Qué falta |
|------|-------|-----------|
| AGORA bot | /home/agora/.openclaw | `systemctl start openclaw-agora` |
| fomo-internal project | fomo-core DB | Seed agentes (FAMA-Sales/CS/Ops) |
| FAMA-Manager | fomo-core | Seed + ANTHROPIC_API_KEY |

---

## Próximos pasos (en orden)

### Paso 1 — Iniciar AGORA
```bash
sudo systemctl start openclaw-agora.service
sudo systemctl enable openclaw-agora.service
```
AGORA ya tiene bot token configurado. Mariano puede hablarle por Telegram.

### Paso 2 — ANTHROPIC_API_KEY en fomo-core
Sin esta clave los agentes que usan Sonnet (FAMA-Manager, FAMA-Ops) no van a responder.
→ Agregar en Dokploy → fomo-core → Environment.

### Paso 3 — Seed de agentes en fomo-core DB
```bash
# En el servidor, dentro del contenedor fomo-core
cd /opt/fomo-core
docker compose -f docker-compose.prod.yml exec app node -e "
  import('./dist/agents/fomo-internal/seed.js').then(m => m.seedFomoAgents())
"
```

### Paso 4 — Conectar AGORA ↔ fomo-core
Agregar en el workspace de AGORA la skill para invocar fomo-core:
- URL: `https://core.fomo.com.ar/api/v1/agents/:id/invoke`
- Auth: NEXUS_API_KEY

### Paso 5 — Onboarding Guillermina en AGORA
- Conseguir su Telegram ID
- Agregar a `allowFrom` en la config de AGORA
- AGORA ya conoce el contexto de ambos socios

---

## Credenciales clave (están en .credentials/)

| Servicio | Archivo | Notas |
|----------|---------|-------|
| Dokploy panel | dokploy-credentials.json | Auto-refresh diario |
| Dokploy API token | dokploy-api-token | Se renueva solo |
| NEXUS_API_KEY fomo-core | legacy.txt | nx_be418f3a... |
| TWENTY_API_KEY | Secret en fomo-internal | JWT largo, exp 2124 |
| OPENAI (Whisper) | legacy.txt | sk-proj-VhjIqSsa... |
| AGORA bot token | /home/agora/.openclaw/openclaw.json | 8575793122:AAH... |

---

## Modelos por agente

| Agente | Modelo | Razón |
|--------|--------|-------|
| FAMA (yo) | Claude Sonnet 4.6 | Asistente principal |
| AGORA | Claude Sonnet 4.6 | CoS / Manager |
| FAMA-Sales | Kimi K2.5 | Razonamiento fuerte, barato |
| FAMA-CS | MiniMax M2.5 | Conversacional, muy barato |
| FAMA-Manager | Claude Sonnet 4.6 | Decisiones estratégicas |
| FAMA-Ops | Claude Sonnet 4.6 | Operaciones internas |

---

## Flujo de un lead (cuando esté completo)

```
Lead manda WhatsApp
        ↓
fomo-core recibe (webhook WAHA)
        ↓
FAMA-Sales califica
  ├── No ICP → responde y cierra
  └── ICP → agenda demo
              ↓
        Crea lead en Twenty CRM
              ↓
        FAMA-Manager notifica a AGORA
              ↓
        AGORA avisa a Mariano/Guille por Telegram
              ↓
        Demo → cierre → nuevo proyecto en fomo-core
```
/**
 * Project routes — CRUD operations for agent projects.
 */
import type { FastifyInstance } from 'fastify';
import { z } from 'zod';
import type { AgentConfig, ProjectId } from '@/core/types.js';
import { loadProjectConfig } from '@/config/loader.js';
import type { RouteDependencies } from '../types.js';
import { sendSuccess, sendNotFound, sendError } from '../error-handler.js';
import { paginationSchema, paginate } from '../pagination.js';

// ─── Zod Schemas ────────────────────────────────────────────────

const createProjectSchema = z.object({
  name: z.string().min(1).max(200),
  description: z.string().max(2000).optional(),
  environment: z.enum(['production', 'staging', 'development']).optional(),
  owner: z.string().min(1).max(200),
  tags: z.array(z.string().max(50)).max(20).optional(),
  config: z.record(z.unknown()),
});

const updateProjectSchema = z.object({
  name: z.string().min(1).max(200).optional(),
  description: z.string().max(2000).optional(),
  environment: z.enum(['production', 'staging', 'development']).optional(),
  tags: z.array(z.string().max(50)).max(20).optional(),
  config: z.record(z.unknown()).optional(),
  status: z.enum(['active', 'paused', 'deleted']).optional(),
});

const projectFiltersSchema = z.object({
  owner: z.string().optional(),
  status: z.string().optional(),
  tags: z.string().optional(),
});

const importProjectSchema = z.object({
  filePath: z.string().min(1),
});

// ─── Route Plugin ───────────────────────────────────────────────

/** Register project CRUD routes. */
export function projectRoutes(
  fastify: FastifyInstance,
  deps: RouteDependencies,
): void {
  const { projectRepository } = deps;

