resource "netbox_ip_address" "this" {
  for_each = var.ip_addresses

  ip_address  = each.value.address
  status      = each.value.status
  dns_name    = each.value.dns_name
  description = each.value.description

  vrf_id = each.value.vrf_key != null ? (
    netbox_vrf.this[each.value.vrf_key].id
  ) : null

  tenant_id = each.value.tenant_key != null ? (
    netbox_tenant.this[each.value.tenant_key].id
  ) : null

  device_interface_id = each.value.interface_key != null ? (
    netbox_device_interface.this[each.value.interface_key].id
  ) : null

  virtual_machine_interface_id = each.value.virtual_interface_key != null ? (
    netbox_interface.this[each.value.virtual_interface_key].id
  ) : null
}
