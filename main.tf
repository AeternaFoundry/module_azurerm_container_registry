resource "azurerm_container_registry" "container_registries" {
  for_each = var.container_registries

  location                                     = each.value.location
  name                                         = each.value.name
  resource_group_name                          = each.value.resource_group_name
  sku                                          = each.value.sku
  role_assignment_mode                         = each.value.role_assignment_mode
  retention_policy_in_days                     = each.value.retention_policy_in_days
  quarantine_policy_enabled                    = each.value.quarantine_policy_enabled
  public_network_access_enabled                = each.value.public_network_access_enabled
  network_rule_bypass_option                   = each.value.network_rule_bypass_option
  export_policy_enabled                        = each.value.export_policy_enabled
  tags                                         = each.value.tags
  data_endpoint_enabled                        = each.value.data_endpoint_enabled
  azuread_authentication_as_arm_policy_enabled = each.value.azuread_authentication_as_arm_policy_enabled
  anonymous_pull_enabled                       = each.value.anonymous_pull_enabled
  admin_enabled                                = each.value.admin_enabled
  network_rule_bypass_for_tasks_enabled        = each.value.network_rule_bypass_for_tasks_enabled
  zone_redundancy_enabled                      = each.value.zone_redundancy_enabled

  dynamic "encryption" {
    for_each = each.value.encryption != null ? each.value.encryption : []
    content {
      identity_client_id = encryption.value.identity_client_id
      key_vault_key_id   = encryption.value.key_vault_key_id
    }
  }

  dynamic "georeplications" {
    for_each = each.value.georeplications != null ? each.value.georeplications : []
    content {
      global_endpoint_routing_enabled = georeplications.value.global_endpoint_routing_enabled
      location                        = georeplications.value.location
      tags                            = georeplications.value.tags
      zone_redundancy_enabled         = georeplications.value.zone_redundancy_enabled
    }
  }

  dynamic "identity" {
    for_each = each.value.identity != null ? [each.value.identity] : []
    content {
      identity_ids = identity.value.identity_ids
      type         = identity.value.type
    }
  }

  dynamic "network_rule_set" {
    for_each = each.value.network_rule_set != null ? each.value.network_rule_set : []
    content {
      default_action = network_rule_set.value.default_action
      dynamic "ip_rule" {
        for_each = network_rule_set.value.ip_rule != null ? network_rule_set.value.ip_rule : []
        content {
          action   = ip_rule.value.action
          ip_range = ip_rule.value.ip_range
        }
      }
    }
  }

  dynamic "timeouts" {
    for_each = each.value.timeouts != null ? [each.value.timeouts] : []
    content {
      create = timeouts.value.create
      delete = timeouts.value.delete
      read   = timeouts.value.read
      update = timeouts.value.update
    }
  }
}

