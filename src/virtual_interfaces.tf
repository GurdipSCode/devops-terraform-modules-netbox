resource "netbox_interface" "this" {
  for_each = var.virtual_interfaces

  name        = each.value.name
  description = each.value.description
  enabled     = each.value.enabled
  mtu         = each.value.mtu
  mode        = each.value.mode

  virtual_machine_id = netbox_virtual_machine.this[
    each.value.virtual_machine_key
  ].id

  untagged_vlan = each.value.untagged_vlan_key != null ? (
    netbox_vlan.this[each.value.untagged_vlan_key].id
  ) : null

  tagged_vlans = [
    for key in each.value.tagged_vlan_keys :
    netbox_vlan.this[key].id
  ]

  tags = [
    for key in each.value.tag_keys :
    netbox_tag.this[key].slug
  ]
}
