variable "subscription_id" {
  description = "Azure subscription ID."
  type        = string

  validation {
    condition     = length(trimspace(var.subscription_id)) > 0
    error_message = "subscription_id must not be empty."
  }
}

variable "resource_group_name" {
  description = "Existing resource group that contains API Management and API Center."
  type        = string
  default     = "rg-azure-mcp-platform-dev"
}

variable "location" {
  description = "Azure region of the existing API Center data plane."
  type        = string
  default     = "westeurope"
}

variable "api_management_name" {
  description = "Existing API Management service name."
  type        = string
  default     = "apim-azure-mcp-platform-dev"
}

variable "api_center_name" {
  description = "Existing API Center service name."
  type        = string
  default     = "apic-azure-mcp-platform-dev"
}

variable "api_center_workspace_name" {
  description = "Existing API Center workspace name."
  type        = string
  default     = "default"
}

variable "api_center_environment_name" {
  description = "Existing API Center environment name for APIM dev."
  type        = string
  default     = "apim-dev"
}

variable "apim_product_id" {
  description = "Existing APIM product ID used for MCP POC subscriptions."
  type        = string
  default     = "mcp-poc"
}

variable "apim_gateway_key_named_value_display_name" {
  description = "Display name of the APIM named value that stores the existing MCP POC subscription key."
  type        = string
  default     = "MCP-POC-gateway-key"
}

variable "tags" {
  description = "Tags to apply where supported."
  type        = map(string)
  default = {
    project     = "azure-mcp-firecrawl-poc"
    environment = "dev"
    managedBy   = "terraform"
  }
}
