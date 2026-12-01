resource "netbox_virtual_disk" "this" {
  for_each = var.virtual_disks

  name        = each.value.name
  size_mb     = each.value.size_mb
  description = each.value.description

  virtual_machine_id = netbox_virtual_machine.this[
    each.value.virtual_machine_key
  ].id
}
