resource "azapi_resource" "api_center_firecrawl_mcp" {
  type      = "Microsoft.ApiCenter/services/workspaces/apis@2024-06-01-preview"
  name      = "firecrawl-mcp"
  parent_id = local.api_center_workspace_id

  body = {
    properties = {
      title       = "Firecrawl MCP"
      summary     = "Firecrawl Remote MCP exposed through Azure API Management."
      description = "Third-party remote MCP server for public web search and scraping, registered with the APIM gateway endpoint as the approved runtime URL."
      kind        = "mcp"
      externalDocumentation = [
        {
          title       = "Firecrawl MCP documentation"
          description = "Official Firecrawl MCP server documentation."
          url         = "https://docs.firecrawl.dev/mcp-server"
        },
        {
          title       = "Azure API Management MCP documentation"
          description = "Azure documentation for exposing existing MCP servers through API Management."
          url         = "https://learn.microsoft.com/en-us/azure/api-management/expose-existing-mcp-server"
        }
      ]
      customProperties = {
        integrationPattern = "remote-mcp-through-gateway"
        authType           = "apim-subscription-key-to-keyless-backend"
        riskLevel          = "medium"
        businessPurpose    = "Public web search and scrape through governed MCP access"
        upstreamServer     = "https://mcp.firecrawl.dev/v2/mcp"
        approvedRuntimeUrl = local.firecrawl_gateway_url
        status             = "poc"
      }
    }
  }
}

resource "azapi_resource" "api_center_firecrawl_mcp_version" {
  type      = "Microsoft.ApiCenter/services/workspaces/apis/versions@2024-06-01-preview"
  name      = "version-1"
  parent_id = azapi_resource.api_center_firecrawl_mcp.id

  body = {
    properties = {
      title          = "v1"
      lifecycleStage = "testing"
    }
  }
}

resource "azapi_resource" "api_center_firecrawl_mcp_deployment" {
  type                      = "Microsoft.ApiCenter/services/workspaces/apis/deployments@2024-06-01-preview"
  name                      = "apim-dev"
  parent_id                 = azapi_resource.api_center_firecrawl_mcp.id
  schema_validation_enabled = false

  body = {
    properties = {
      title         = "APIM dev gateway"
      description   = "POC deployment of Firecrawl MCP through Azure API Management."
      environmentId = "${local.api_center_workspace_path}/environments/${var.api_center_environment_name}"
      versionId     = "${local.api_center_workspace_path}/apis/${azapi_resource.api_center_firecrawl_mcp.name}/versions/${azapi_resource.api_center_firecrawl_mcp_version.name}"
      state         = "active"
      server = {
        runtimeUri = [
          local.firecrawl_gateway_url
        ]
      }
      customProperties = {
        authType        = "subscription-key-to-keyless-backend"
        networkExposure = "public-poc"
      }
    }
  }
}
