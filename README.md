# fomo-openclaw-client

Template de instancia OpenClaw para clientes FOMO. Cada cliente obtiene su propio Manager AI que:

1. **Habla con el dueño** del negocio vía WhatsApp/Telegram
2. **Orquesta agentes fomo-core** (Sales, CS, Ops) vía API
3. **Reporta a AGORA** (Chief of Staff interno de FOMO)

## Arquitectura

```
Cliente (WhatsApp/Telegram)
        ↓
┌──────────────────────┐
│  OpenClaw Manager    │──→ fomo-core API (Sales, CS, Ops)
│  (este template)     │──→ Twenty CRM (pipeline, leads)
│                      │──→ AGORA (reportes internos)
└──────────────────────┘
```

## Setup rápido

### 1. Clonar y configurar

```bash
git clone https://github.com/soyfama/fomo-openclaw-client.git
cd fomo-openclaw-client
cp .env.example .env
# Editar .env con los datos del cliente
```

### 2. Ejecutar setup

```bash
chmod +x scripts/setup.sh
./scripts/setup.sh
```

El script te pide (o toma de `.env`):
- Nombre del cliente y tipo de negocio
- Token del bot de Telegram
- Telegram ID del dueño
- API keys de fomo-core y Twenty CRM
- IDs de agentes

### 3. Deploy

```bash
docker compose up -d
```

### 4. Verificar

```bash
./scripts/health_check.sh
```

## Estructura

```
├── openclaw.template.json     # Config OpenClaw (con placeholders)
├── docker-compose.yml         # Deploy del contenedor
├── Dockerfile                 # Imagen OpenClaw + workspace
├── workspace/
│   ├── SOUL.md                # Personalidad del Manager
│   ├── AGENTS.md              # Instrucciones operativas
│   ├── USER.md                # Contexto del cliente
│   ├── IDENTITY.md            # Identidad del Manager
│   ├── MEMORY.md              # Memoria inicial
│   ├── TOOLS.md               # Herramientas disponibles
│   ├── HEARTBEAT.md           # Chequeos proactivos
│   └── skills/
│       ├── fomo-core/         # Invocación de agentes
│       └── twenty-crm/        # Consultas al CRM
├── scripts/
│   ├── setup.sh               # Personalización por cliente
│   └── health_check.sh        # Verificación de salud
└── .env.example               # Variables de entorno
```

## Provisioning automático

fomo-core puede provisionar automáticamente:
1. Clona este repo
2. Ejecuta `setup.sh` con variables del cliente
3. Deploya vía Dokploy

## Soporte

Contactar al equipo FOMO: fama@plataforma.fomo.com.ar
