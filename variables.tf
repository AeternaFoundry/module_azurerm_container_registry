variable "container_registries" {
  description = <<EOT
Map of container_registries, attributes below
Required:
    - location
    - name
    - resource_group_name
    - sku
Optional:
    - admin_enabled
    - anonymous_pull_enabled
    - azuread_authentication_as_arm_policy_enabled
    - data_endpoint_enabled
    - export_policy_enabled
    - network_rule_bypass_for_tasks_enabled
    - network_rule_bypass_option
    - public_network_access_enabled
    - quarantine_policy_enabled
    - retention_policy_in_days
    - role_assignment_mode
    - tags
    - zone_redundancy_enabled
    - encryption (block):
        - identity_client_id (optional)
        - key_vault_key_id (optional)
    - georeplications (block):
        - global_endpoint_routing_enabled (required)
        - location (required)
        - tags (optional)
        - zone_redundancy_enabled (optional)
    - identity (block):
        - identity_ids (optional)
        - type (required)
    - network_rule_set (block):
        - default_action (optional)
        - ip_rule (optional, block):
            - action (optional)
            - ip_range (optional)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    location                                     = string
    name                                         = string
    resource_group_name                          = string
    sku                                          = string
    admin_enabled                                = optional(bool)
    anonymous_pull_enabled                       = optional(bool)
    azuread_authentication_as_arm_policy_enabled = optional(bool)
    data_endpoint_enabled                        = optional(bool)
    export_policy_enabled                        = optional(bool)
    network_rule_bypass_for_tasks_enabled        = optional(bool)
    network_rule_bypass_option                   = optional(string)
    public_network_access_enabled                = optional(bool)
    quarantine_policy_enabled                    = optional(bool)
    retention_policy_in_days                     = optional(number)
    role_assignment_mode                         = optional(string)
    tags                                         = optional(map(string))
    zone_redundancy_enabled                      = optional(bool)
    encryption = optional(list(object({
      identity_client_id = optional(string)
      key_vault_key_id   = optional(string)
    })))
    georeplications = optional(list(object({
      global_endpoint_routing_enabled = bool
      location                        = string
      tags                            = optional(map(string))
      zone_redundancy_enabled         = optional(bool)
    })))
    identity = optional(object({
      identity_ids = optional(set(string))
      type         = string
    }))
    network_rule_set = optional(list(object({
      default_action = optional(string)
      ip_rule = optional(list(object({
        action   = optional(string)
        ip_range = optional(string)
      })))
    })))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.container_registries : (
        (can(regex("^[a-zA-Z0-9]+$", v.name))) && (length(v.name) >= 5 && length(v.name) <= 50)
      )
    ])
    error_message = "all of: alpha numeric characters only are allowed; must be between 5 and 50 characters"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registries : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registries : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registries : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registries : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registries : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registries : (
        contains(["Basic", "Standard", "Premium"], v.sku)
      )
    ])
    error_message = "must be one of: \"Basic\", \"Standard\", \"Premium\""
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registries : (
        v.georeplications == null || alltrue([for item in v.georeplications : (length(trimspace(item.location)) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registries : (
        v.georeplications == null || alltrue([for item in v.georeplications : (item.tags == null || (length(item.tags) <= 50))])
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registries : (
        v.identity == null || (contains(["UserAssigned", "SystemAssigned", "SystemAssigned, UserAssigned"], v.identity.type))
      )
    ])
    error_message = "must be one of: \"UserAssigned\", \"SystemAssigned\", \"SystemAssigned, UserAssigned\""
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registries : (
        v.identity == null || (v.identity.identity_ids == null || (alltrue([for x in v.identity.identity_ids : can(regex("^(/[^/]+/[^/]+)+$", x))])))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registries : (
        v.encryption == null || alltrue([for item in v.encryption : (item.identity_client_id == null || (can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", item.identity_client_id))))])
      )
    ])
    error_message = "must be a valid UUID"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registries : (
        v.network_rule_set == null || alltrue([for item in v.network_rule_set : (item.default_action == null || (contains(["Allow", "Deny"], item.default_action)))])
      )
    ])
    error_message = "must be one of: \"Allow\", \"Deny\""
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registries : (
        v.network_rule_set == null || alltrue([for item in v.network_rule_set : (item.ip_rule == null || alltrue([for item in item.ip_rule : (item.action == null || (contains(["Allow"], item.action)))]))])
      )
    ])
    error_message = "must be one of: \"Allow\""
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registries : (
        v.network_rule_set == null || alltrue([for item in v.network_rule_set : (item.ip_rule == null || alltrue([for item in item.ip_rule : (item.ip_range == null || (can(regex("^([0-9]{1,3}\\.){3}[0-9]{1,3}(/([0-9]|[1-2][0-9]|3[0-2]))?$", item.ip_range))))]))])
      )
    ])
    error_message = "must start with IPV4 address and/or slash, number of bits (0-32) as prefix. Example: 127.0.0.1/8"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registries : (
        v.retention_policy_in_days == null || (v.retention_policy_in_days >= 0 && v.retention_policy_in_days <= 365)
      )
    ])
    error_message = "must be between 0 and 365"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registries : (
        v.network_rule_bypass_option == null || (contains(["AzureServices", "None"], v.network_rule_bypass_option))
      )
    ])
    error_message = "must be one of: \"AzureServices\", \"None\""
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registries : (
        v.role_assignment_mode == null || (contains(["AbacRepositoryPermissions", "LegacyRegistryPermissions"], v.role_assignment_mode))
      )
    ])
    error_message = "must be one of: \"AbacRepositoryPermissions\", \"LegacyRegistryPermissions\""
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registries : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 8 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

