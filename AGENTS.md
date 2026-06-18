# Codex Working Conventions

This repository is a focused proof of concept for exposing Firecrawl Remote MCP through Azure API Management and Azure API Center.

Keep the repository focused on:

- Firecrawl Remote MCP as a third-party remote MCP server.
- Azure API Management as the runtime gateway.
- Azure API Center as the MCP registry.
- Keyless Firecrawl validation first.
- Later Firecrawl API-key backend authentication.
- Clear public documentation that can help others reproduce the POC.

Do not add unrelated personal enablement material.

## Documentation Style

- Write documentation in English.
- Keep `README.md` as the main narrative entry point.
- Clearly separate confirmed behavior, assumptions, and POC validation steps.
- Explain why the registry points to APIM rather than the direct Firecrawl endpoint.

## Terraform Style

- Keep Terraform under `infra/terraform`.
- Target the existing Azure MCP Platform APIM/API Center unless the scope explicitly changes.
- Do not commit Terraform state files, plan files, or secrets.
- Run `terraform fmt` and `terraform validate` before committing changes.
