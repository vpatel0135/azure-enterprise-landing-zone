mock_provider "azurerm" {}

variables {
  tenant_id       = "00000000-0000-0000-0000-000000000001"
  subscription_id = "00000000-0000-0000-0000-000000000002"
}

run "disabled_by_default" {
  command = plan

  assert {
    condition     = length(azurerm_resource_group.network) == 0 && length(azurerm_virtual_network.network) == 0 && length(azurerm_network_security_group.network) == 0 && length(azurerm_subnet.network) == 0 && length(azurerm_subnet_network_security_group_association.network) == 0 && length(azurerm_virtual_network_peering.hub_to_demo) == 0 && length(azurerm_virtual_network_peering.demo_to_hub) == 0
    error_message = "The retired showcase must not create Azure connectivity resources by default."
  }

  assert {
    condition     = length(output.virtual_network_ids) == 0 && length(output.peering_inventory) == 0
    error_message = "Disabled connectivity must expose empty inventories."
  }
}

run "uses_non_overlapping_low_cost_topology" {
  command = plan

  variables {
    enable_connectivity_demo = true
  }

  assert {
    condition     = local.networks.hub.vnet_cidr == "10.100.0.0/22" && local.networks.demo.vnet_cidr == "10.100.16.0/20"
    error_message = "Hub and demonstration spoke must use the reviewed non-overlapping address allocations."
  }

  assert {
    condition     = !azurerm_virtual_network_peering.hub_to_demo[0].allow_forwarded_traffic && !azurerm_virtual_network_peering.demo_to_hub[0].allow_forwarded_traffic
    error_message = "The unfiltered lab hub must not enable forwarded traffic."
  }

  assert {
    condition     = !azurerm_virtual_network_peering.hub_to_demo[0].allow_gateway_transit && !azurerm_virtual_network_peering.demo_to_hub[0].use_remote_gateways
    error_message = "Gateway transit must remain disabled while no gateway exists."
  }

  assert {
    condition     = length(azurerm_virtual_network.network) == 2 && azurerm_virtual_network_peering.hub_to_demo[0].name == "peer-hub-to-demo" && azurerm_virtual_network_peering.demo_to_hub[0].name == "peer-demo-to-hub"
    error_message = "The baseline must contain exactly the reviewed hub and spoke networks."
  }

  assert {
    condition     = alltrue([for subnet in azurerm_subnet.network : !subnet.default_outbound_access_enabled])
    error_message = "Subnets must not rely on Azure default outbound access."
  }

  assert {
    condition     = azurerm_network_security_group.network["hub"].name == "nsg-eus2p-conn-01" && azurerm_network_security_group.network["demo"].name == "nsg-eus2n-demo-01"
    error_message = "NSG names must follow the compact region, environment, workload, and instance convention."
  }
}
