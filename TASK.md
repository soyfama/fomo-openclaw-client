# Task: Build fomo-openclaw-client

## What is this?
A complete OpenClaw instance template that gets deployed for EACH CLIENT of FOMO.
Every client gets their own Manager AI that:
1. Talks to the business owner via WhatsApp/Telegram (configured per client)
2. Orchestrates fomo-core agents (Sales, CS, Ops) via API
3. Reports to AGORA (FOMO's internal Chief of Staff)

## Architecture context
- fomo-core runs at https://core.fomo.com.ar (API: /api/v1)
- Each client has a project in fomo-core with their own API key (project_api_key)
- fomo-core agents: FAMA-Sales (lead qualification), FAMA-CS (customer support), FAMO-Ops (operations)
- The Manager invokes them via POST /api/v1/agents/{agentId}/invoke
- Twenty CRM at https://crm.fomo.com.ar (TWENTY_API_KEY per project)
- AGORA (internal CoS) at Telegram, receives reports from Manager

## OpenClaw config format (openclaw.json)
```json
{
  "port": 18800,
  "model": "anthropic/claude-sonnet-4-6",
  "channels": {
    "telegram": { "botToken": "{{TELEGRAM_BOT_TOKEN}}" }
  },
  "allowFrom": ["{{OWNER_TELEGRAM_ID}}"],
  "workspace": "/home/openclaw/workspace"
}
```

## What to build

### 1. Repo structure
```
fomo-openclaw-client/
├── README.md
├── openclaw.template.json        # Config template with {{PLACEHOLDERS}}
├── docker-compose.yml            # How this gets deployed per client
├── Dockerfile                    # OpenClaw + workspace setup
├── workspace/
│   ├── SOUL.md                   # Manager personality template
│   ├── AGENTS.md                 # How the Manager operates
│   ├── USER.md                   # Client business context template
│   ├── MEMORY.md                 # Initial memory
│   ├── TOOLS.md                  # Available tools
│   ├── IDENTITY.md               # Manager identity
│   ├── HEARTBEAT.md              # Proactive checks
│   └── skills/
│       ├── fomo-core/
│       │   ├── SKILL.md          # How to invoke fomo-core agents
│       │   └── invoke_agent.py   # Script: POST /api/v1/agents/:id/invoke
│       └── twenty-crm/
│           ├── SKILL.md          # How to query Twenty CRM
│           └── crm_query.py      # Script: query leads, companies, pipeline
├── scripts/
│   ├── setup.sh                  # Personalize workspace with client data
│   └── health_check.sh
└── .env.example
```

### 2. SOUL.md template
The Manager is professional, proactive, speaks in the business owner's language.
Knows the business, knows the agents it orchestrates, reports to AGORA.

### 3. fomo-core skill
`invoke_agent.py` should:
- Accept: agent_name (sales|cs|ops|manager), message, context
- POST to: ${FOMO_CORE_URL}/api/v1/agents/${AGENT_ID}/invoke
- Auth: Bearer ${PROJECT_API_KEY}
- Return: agent response

### 4. twenty-crm skill
`crm_query.py` should:
- query_pipeline(): get open opportunities
- query_leads(): recent leads
- create_lead(name, phone, source, notes): add new lead
- Uses: Bearer ${TWENTY_API_KEY} against ${TWENTY_URL}

### 5. setup.sh
Replaces placeholders in all files:
- {{CLIENT_NAME}}, {{BUSINESS_TYPE}}, {{OWNER_NAME}}
- {{TELEGRAM_BOT_TOKEN}}, {{OWNER_TELEGRAM_ID}}
- {{PROJECT_API_KEY}}, {{FOMO_CORE_URL}}
- {{TWENTY_API_KEY}}, {{TWENTY_URL}}

### 6. docker-compose.yml
Single container: openclaw + workspace
Env vars passed from fomo-core provisioning.

## Integration with fomo-core
The provisioning service in fomo-core (dokploy-service.ts) already references:
`GITHUB_REPOSITORY = 'marianoberton/fomo-openclaw-client'`
This repo IS that template. When fomo-core provisions a new client, it:
1. Clones this repo
2. Runs setup.sh with client vars
3. Deploys via Dokploy

## Important
- Make it production-ready
- Spanish prompts where appropriate (clients are Argentine businesses)
- The Manager should feel like a real employee, not a bot
- Commit everything and push to origin/main
