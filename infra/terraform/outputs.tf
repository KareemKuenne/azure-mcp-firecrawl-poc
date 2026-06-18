output "firecrawl_mcp_gateway_url" {
  description = "APIM gateway URL for the Firecrawl MCP server."
  value       = local.firecrawl_gateway_url
}

output "firecrawl_mcp_direct_vendor_url" {
  description = "Direct Firecrawl keyless MCP URL. This should not be the approved enterprise runtime URL."
  value       = "https://mcp.firecrawl.dev/v2/mcp"
}

output "api_center_firecrawl_api_name" {
  description = "API Center inventory entry name for Firecrawl MCP."
  value       = azapi_resource.api_center_firecrawl_mcp.name
}
