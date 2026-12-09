# NOVA is a shared platform identity, not an application identity.
# Grant only subscription control-plane Reader; federation is a separate approval.
resource "azurerm_user_assigned_identity" "nova" {
  name                = "id-eus2p-nova-01"
  resource_group_name = azurerm_resource_group.management.name
  location            = azurerm_resource_group.management.location
  tags                = merge(var.tags, local.required_tags)

  lifecycle {
    prevent_destroy = true
  }
}

resource "azurerm_role_assignment" "nova_subscription_reader" {
  scope                            = "/subscriptions/${var.subscription_id}"
  role_definition_name             = "Reader"
  principal_id                     = azurerm_user_assigned_identity.nova.principal_id
  principal_type                   = "ServicePrincipal"
  skip_service_principal_aad_check = true
}
