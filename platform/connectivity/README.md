# Connectivity layer

This reference root is **disabled by default** (`enable_connectivity_demo = false`), following the December 2026 decision to retain infrastructure-as-code without running unused showcase resources. An explicit opt-in (`enable_connectivity_demo = true`) deploys the historical East US 2 low-cost `connected-spoke` demonstration:

- hub resource group and `10.100.0.0/22` VNet;
- non-production demonstration resource group and `10.100.16.0/20` spoke VNet;
- one subnet and network security group per VNet; and
- explicit bidirectional peering with forwarded traffic and gateway transit disabled.

The public website will use the separate `isolated-online` profile and is not connected to this hub unless a private dependency is later justified.

Azure Firewall, VPN/ExpressRoute gateway, NAT Gateway, DNS Private Resolver, DDoS Network Protection, Virtual WAN, public IP addresses, and private endpoints are not deployed. The baseline has no fixed hourly network appliance charge; VNet peering can incur usage-based data-transfer charges if traffic is sent.

### Retirement and optional redeployment

Keep the existing `connectivity` state container and `connectivity.tfstate` backend. For retirement, verify both VNets have no active workload attachments, then run a normal refreshed and state-locked Terraform plan with `enable_connectivity_demo = false`. Review that the only deletes are the two demo resource groups, their VNets, NSGs, subnets, subnet associations, and two peerings; do not apply any additions, updates, replacements, or other deletes. Apply the exact saved plan using authorized Azure access, then verify both groups are absent and a fresh default plan has no changes. Never delete the shared Terraform state storage, management resources, or workload groups.

For a future isolated lab, copy the example backend and variable files to their ignored local equivalents, explicitly set `enable_connectivity_demo = true`, initialize, review the plan, and apply only with renewed authorization.
