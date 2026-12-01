resource "netbox_virtual_machine" "this" {
  for_each = var.virtual_machines

  name        = each.value.name
  status      = each.value.status
  description = each.value.description
  comments    = each.value.comments

  vcpus        = each.value.vcpus
  memory_mb    = each.value.memory_mb
  disk_size_mb = each.value.disk_size_mb

  cluster_id = each.value.cluster_key != null ? (
    netbox_cluster.this[each.value.cluster_key].id
  ) : null

  site_id = each.value.site_key != null ? (
    netbox_site.this[each.value.site_key].id
  ) : null

  device_id = each.value.device_key != null ? (
    netbox_device.this[each.value.device_key].id
  ) : null

  platform_id = each.value.platform_key != null ? (
    netbox_platform.this[each.value.platform_key].id
  ) : null

  role_id = each.value.device_role_key != null ? (
    netbox_device_role.this[each.value.device_role_key].id
  ) : null

  tenant_id = each.value.tenant_key != null ? (
    netbox_tenant.this[each.value.tenant_key].id
  ) : null

  local_context_data = each.value.local_context_data

  custom_fields = each.value.custom_fields

  tags = [
    for key in each.value.tag_keys :
    netbox_tag.this[key].slug
  ]
}
