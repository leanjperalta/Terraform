resource "oci_identity_dynamic_group" "this" {
  for_each = var.dynamic_groups

  compartment_id = var.tenancy_ocid
  name           = each.key
  description    = each.value.description
  matching_rule  = each.value.matching_rule
  freeform_tags  = var.freeform_tags
}

resource "oci_identity_policy" "this" {
  for_each = var.policies

  compartment_id = each.value.compartment_id
  name           = each.key
  description    = each.value.description
  statements     = each.value.statements
  freeform_tags  = var.freeform_tags

  # Policies may reference dynamic groups created here by name.
  depends_on = [oci_identity_dynamic_group.this]
}
