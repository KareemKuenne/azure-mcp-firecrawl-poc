data "azurerm_client_config" "current" {}

data "azurerm_api_management" "gateway" {
  name                = var.api_management_name
  resource_group_name = var.resource_group_name
}

locals {
  firecrawl_api_name        = "firecrawl-mcp"
  firecrawl_gateway_path    = "firecrawl-mcp"
  firecrawl_backend_base    = "https://mcp.firecrawl.dev/v2"
  firecrawl_gateway_url     = "${data.azurerm_api_management.gateway.gateway_url}/${local.firecrawl_gateway_path}/mcp"
  api_center_id             = "/subscriptions/${var.subscription_id}/resourceGroups/${var.resource_group_name}/providers/Microsoft.ApiCenter/services/${var.api_center_name}"
  api_center_workspace_id   = "${local.api_center_id}/workspaces/${var.api_center_workspace_name}"
  api_center_workspace_path = "/workspaces/${var.api_center_workspace_name}"
}
