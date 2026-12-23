data "oci_identity_availability_domains" "this" {
  compartment_id = var.tenancy_ocid
}

module "app_instance" {
  source = "../../modules/compute"

  compartment_id      = var.app_compartment_id
  availability_domain = data.oci_identity_availability_domains.this.availability_domains[0].name
  display_name        = "inst-prd-ppac-gru-app-01"

  shape         = "VM.Standard.E5.Flex"
  ocpus         = 2
  memory_in_gbs = 8

  image_id  = var.app_image_id
  subnet_id = var.app_subnet_id

  # Desired state after creation.
  state = "RUNNING"

  ssh_authorized_keys = var.ssh_authorized_keys

  # OS Management Hub (patching/compliance). Requires the IAM below and the
  # service gateway route on the app subnet (envs/network).
  osmh_profile_id = var.osmh_profile_id

  freeform_tags = {
    environment         = "prd"
    project             = "portalpaciente"
    owner               = var.owner_tag
    data-classification = "phi"
  }
}

# OS Management Hub IAM: a dynamic group matching instances in this env's app
# compartment, plus a policy attached to (and scoped to) that compartment.
module "osmh_iam" {
  source = "../../modules/iam"

  tenancy_ocid = var.tenancy_ocid

  dynamic_groups = {
    "dg-prd-ppac-osmh-01" = {
      description   = "PortalPaciente prd: instances in cmp-prod-ppac-app managed by OS Management Hub."
      matching_rule = "ANY {instance.compartment.id = '${var.app_compartment_id}'}"
    }
  }

  policies = {
    "pol-prd-ppac-osmh-01" = {
      compartment_id = var.app_compartment_id
      description    = "PortalPaciente prd: lets OSMH-managed instances in cmp-prod-ppac-app access OS Management Hub."
      statements = [
        "Allow dynamic-group dg-prd-ppac-osmh-01 to {OSMH_MANAGED_INSTANCE_ACCESS} in compartment id ${var.app_compartment_id} where request.principal.id = target.managed-instance.id",
      ]
    }
  }

  freeform_tags = {
    environment = "prd"
    project     = "portalpaciente"
    owner       = var.owner_tag
  }
}
