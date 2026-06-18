# Azure MCP Firecrawl POC

This repository is a proof of concept for exposing the Firecrawl Remote MCP server through an Azure API Management gateway and registering it in Azure API Center.

It extends the Azure MCP Platform reference architecture with a third-party remote MCP server.

## Table Of Contents

- [About This Repository](#about-this-repository)
  - [Goal](#goal)
  - [Scope](#scope)
  - [Out Of Scope](#out-of-scope)
- [Current Status](#current-status)
- [Architecture](#architecture)
  - [Runtime Flow](#runtime-flow)
  - [Registry Flow](#registry-flow)
- [Authentication Model](#authentication-model)
- [Repository Structure](#repository-structure)
- [Prerequisites](#prerequisites)
- [Deploy](#deploy)
- [Test](#test)
- [Governance Notes](#governance-notes)
- [Limitations](#limitations)
- [References](#references)

## About This Repository

Firecrawl provides an MCP server for searching, scraping, crawling, extracting, and interacting with web content.

This POC starts with the Firecrawl keyless remote MCP endpoint:

```text
https://mcp.firecrawl.dev/v2/mcp
```

The enterprise-facing endpoint should be the APIM gateway endpoint, not the direct Firecrawl endpoint:

```text
VS Code / GitHub Copilot
  -> Azure API Management
  -> Firecrawl Remote MCP
```

### Goal

The goal is to prove that a third-party remote MCP server can be:

1. Published through Azure API Management as an MCP API.
2. Registered in Azure API Center as an approved remote MCP server.
3. Consumed by VS Code/GitHub Copilot through the APIM endpoint.
4. Governed through gateway policy, rate limiting, logging, and registry metadata.

### Scope

This POC includes:

- Terraform for APIM Firecrawl MCP API registration.
- Terraform for API Center Firecrawl MCP inventory metadata.
- APIM policy-managed subscription-key check.
- Keyless Firecrawl remote MCP backend for the first test.
- VS Code MCP configuration template.
- Manual smoke-test instructions.

### Out Of Scope

This POC does not include:

- A Firecrawl paid API key.
- Backend key storage in Key Vault.
- Entra ID/OAuth for the client.
- Production-grade domain allowlisting.
- Tool-level filtering.
- Private networking.

## Current Status

| Area | Status | Notes |
| --- | --- | --- |
| Terraform scaffold | Complete | Targets an existing Azure MCP Platform APIM/API Center |
| Firecrawl keyless backend | Ready | Uses `https://mcp.firecrawl.dev/v2/mcp` |
| Firecrawl API key mode | Planned | Requires Firecrawl API key |
| APIM policy | Complete | Reuses the existing platform subscription-key named value |
| API Center metadata | Complete | Registers APIM endpoint as the approved runtime URL |
| MCP initialize test | Complete | APIM returned `200` and Firecrawl `firecrawl-fastmcp` server info |
| MCP tools/list test | Complete | Firecrawl tools were discovered through APIM |

## Architecture

### Runtime Flow

```mermaid
sequenceDiagram
    actor Developer
    participant VSCode as VS Code / GitHub Copilot
    participant APIM as Azure API Management
    participant Firecrawl as Firecrawl Remote MCP

    Developer->>VSCode: Ask for public web search or scrape
    VSCode->>APIM: MCP request with gateway subscription key
    APIM->>APIM: Validate key and apply rate limit
    APIM->>Firecrawl: Forward MCP request to keyless Firecrawl endpoint
    Firecrawl-->>APIM: MCP response stream
    APIM-->>VSCode: MCP response stream
    VSCode-->>Developer: Tool result and explanation
```

### Registry Flow

```mermaid
flowchart LR
    apic["Azure API Center<br/>MCP Registry"]
    apim["Azure API Management<br/>Approved Firecrawl MCP endpoint"]
    firecrawl["Firecrawl Remote MCP<br/>Direct vendor endpoint"]
    host["VS Code / GitHub Copilot"]

    apic -->|"publishes approved runtime URL"| host
    host -->|"uses only registry URL"| apim
    apim -->|"forwards valid traffic"| firecrawl
```

The registry entry should point to APIM. The direct Firecrawl endpoint should not be the enterprise-approved runtime URL unless bypassing APIM is an explicit decision.

## Authentication Model

There are two authentication layers to distinguish:

| Layer | POC Handling | Future Handling |
| --- | --- | --- |
| Client to APIM | Existing MCP POC subscription key | Entra ID/OAuth or stronger gateway auth |
| APIM to Firecrawl | Keyless Firecrawl endpoint | Firecrawl API key stored centrally |

Firecrawl keyless mode is useful for initial connectivity validation, but it is limited and rate-limited. A complete enterprise POC should use a Firecrawl API key stored centrally, not on developer workstations.

## Repository Structure

```text
.
├── README.md
├── AGENTS.md
├── .gitignore
├── .vscode/
│   └── mcp.example.json
└── infra/terraform/
    ├── api_center_inventory.tf
    ├── apim_firecrawl.tf
    ├── environments/
    │   └── dev/
    │       └── terraform.tfvars.example
    ├── locals.tf
    ├── outputs.tf
    ├── providers.tf
    ├── variables.tf
    └── versions.tf
```

## Prerequisites

- Existing Azure MCP Platform APIM and API Center deployment.
- Azure CLI authenticated to the target subscription.
- Terraform installed.
- The existing APIM product and subscription-key named value from the core platform POC.

Default expected existing resources:

| Resource | Default |
| --- | --- |
| Resource group | `rg-azure-mcp-platform-dev` |
| APIM | `apim-azure-mcp-platform-dev` |
| API Center | `apic-azure-mcp-platform-dev` |
| API Center workspace | `default` |
| API Center environment | `apim-dev` |
| APIM product | `mcp-poc` |
| APIM named value | `MCP-POC-gateway-key` |

## Deploy

```bash
cd infra/terraform
terraform init
cp environments/dev/terraform.tfvars.example environments/dev/terraform.tfvars
```

Update `environments/dev/terraform.tfvars` with your Azure subscription ID, then run:

```bash
terraform plan -var-file=environments/dev/terraform.tfvars
terraform apply -var-file=environments/dev/terraform.tfvars
```

The Terraform code creates only the Firecrawl extension resources. It does not create a new APIM instance or a new API Center instance.

## Test

After deployment, get the gateway URL:

```bash
terraform output -raw firecrawl_mcp_gateway_url
```

Then configure VS Code MCP using `.vscode/mcp.example.json` as a template and provide the existing MCP POC subscription key when prompted.

For a direct smoke test, send an MCP `initialize` request through APIM:

```bash
curl -i -X POST "https://<apim-name>.azure-api.net/firecrawl-mcp/mcp" \
  -H "Content-Type: application/json" \
  -H "Accept: application/json, text/event-stream" \
  -H "Ocp-Apim-Subscription-Key: <gateway-key>" \
  --data '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"firecrawl-poc-smoke-test","version":"0.1.0"}}}'
```

Expected result:

- HTTP success from APIM.
- `text/event-stream` response.
- MCP initialization response or session metadata from Firecrawl.

Validated result in the reference POC environment:

| Check | Result |
| --- | --- |
| `initialize` | HTTP `200`, `text/event-stream`, Firecrawl server info |
| `tools/list` | HTTP `200`, Firecrawl tool discovery returned through APIM |

Use the current APIM subscription key from Azure or from your active Terraform state. A stale local Terraform output can fail at the APIM policy layer with `401`.

## Governance Notes

| Area | POC Decision |
| --- | --- |
| Registry URL | API Center should publish the APIM endpoint |
| Direct vendor endpoint | Not the approved enterprise runtime URL |
| Backend auth | Keyless for initial validation |
| Tool risk | Start with public web search/scrape only |
| Risk controls | Rate limit and log through APIM |
| Later hardening | Firecrawl API key, domain allowlist, tool filtering, OAuth client auth |

## Limitations

- Firecrawl keyless mode exposes only a limited set of tools and is rate-limited.
- APIM policy does not currently filter individual Firecrawl tools.
- The POC does not yet prevent users from configuring the direct Firecrawl endpoint outside managed clients.
- Full enforcement depends on GitHub/VS Code MCP registry-only policy.

## References

| Topic | Source |
| --- | --- |
| Firecrawl MCP Server | https://docs.firecrawl.dev/mcp-server |
| Azure API Management existing MCP server | https://learn.microsoft.com/en-us/azure/api-management/expose-existing-mcp-server |
| Azure API Center MCP registry | https://learn.microsoft.com/en-us/azure/api-center/register-discover-mcp-server |
| VS Code MCP servers | https://code.visualstudio.com/docs/agent-customization/mcp-servers |
| GitHub Copilot MCP server access | https://docs.github.com/en/copilot/how-tos/administer-copilot/manage-mcp-usage/configure-mcp-server-access |
