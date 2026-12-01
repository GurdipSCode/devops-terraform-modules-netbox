resource "netbox_region" "this" {
  for_each = var.regions

  name        = each.value.name
  slug        = each.value.slug
  description = each.value.description
}
