resource "azapi_resource" "firecrawl_mcp_api" {
  type      = "Microsoft.ApiManagement/service/apis@2024-05-01"
  name      = local.firecrawl_api_name
  parent_id = data.azurerm_api_management.gateway.id

  body = {
    properties = {
      apiType              = "mcp"
      displayName          = "Firecrawl MCP"
      description          = "Governed proxy for the Firecrawl Remote MCP server in keyless mode."
      path                 = local.firecrawl_gateway_path
      protocols            = ["https"]
      serviceUrl           = local.firecrawl_backend_base
      subscriptionRequired = false
      subscriptionKeyParameterNames = {
        header = "Ocp-Apim-Subscription-Key"
        query  = "subscription-key"
      }
    }
  }
}

resource "azurerm_api_management_api_operation" "firecrawl_mcp_post" {
  operation_id        = "mcp-post"
  api_name            = azapi_resource.firecrawl_mcp_api.name
  api_management_name = var.api_management_name
  resource_group_name = var.resource_group_name
  display_name        = "MCP message"
  method              = "POST"
  url_template        = "/mcp"
  description         = "Forwards Streamable HTTP MCP client messages to Firecrawl Remote MCP."

  request {
    representation {
      content_type = "application/json"
    }
  }

  response {
    status_code = 200
    description = "MCP response stream."
  }

  depends_on = [azapi_resource.firecrawl_mcp_api]
}

resource "azurerm_api_management_api_operation" "firecrawl_mcp_get" {
  operation_id        = "mcp-get"
  api_name            = azapi_resource.firecrawl_mcp_api.name
  api_management_name = var.api_management_name
  resource_group_name = var.resource_group_name
  display_name        = "MCP stream"
  method              = "GET"
  url_template        = "/mcp"
  description         = "Forwards Streamable HTTP MCP stream requests to Firecrawl Remote MCP."

  response {
    status_code = 200
    description = "MCP stream response."
  }

  depends_on = [azapi_resource.firecrawl_mcp_api]
}

resource "azurerm_api_management_product_api" "firecrawl_mcp" {
  product_id          = var.apim_product_id
  api_name            = azapi_resource.firecrawl_mcp_api.name
  api_management_name = var.api_management_name
  resource_group_name = var.resource_group_name

  depends_on = [azapi_resource.firecrawl_mcp_api]
}

resource "azurerm_api_management_api_policy" "firecrawl_mcp" {
  api_name            = azapi_resource.firecrawl_mcp_api.name
  api_management_name = var.api_management_name
  resource_group_name = var.resource_group_name

  xml_content = <<XML
<policies>
  <inbound>
    <base />
    <choose>
      <when condition="@(context.Request.Headers.GetValueOrDefault(&quot;Ocp-Apim-Subscription-Key&quot;, &quot;&quot;) != &quot;{{${var.apim_gateway_key_named_value_display_name}}}&quot;)">
        <return-response>
          <set-status code="401" reason="Unauthorized" />
          <set-header name="Content-Type" exists-action="override">
            <value>application/json</value>
          </set-header>
          <set-body>{"statusCode":401,"message":"Access denied due to invalid or missing MCP gateway subscription key."}</set-body>
        </return-response>
      </when>
    </choose>
    <rate-limit-by-key calls="10" renewal-period="60" counter-key="@(context.Request.Headers.GetValueOrDefault(&quot;Ocp-Apim-Subscription-Key&quot;, context.Request.IpAddress))" remaining-calls-variable-name="remainingCalls" />
    <trace source="Azure MCP Firecrawl POC" severity="information">
      <message>Firecrawl MCP request</message>
      <metadata name="agent-id" value="@(context.Request.Headers.GetValueOrDefault(&quot;agent-id&quot;, &quot;n/a&quot;))" />
    </trace>
  </inbound>
  <backend>
    <base />
  </backend>
  <outbound>
    <base />
  </outbound>
  <on-error>
    <base />
  </on-error>
</policies>
XML

  depends_on = [azapi_resource.firecrawl_mcp_api]
}
