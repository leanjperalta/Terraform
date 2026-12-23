resource "oci_core_instance" "this" {
  compartment_id      = var.compartment_id
  availability_domain = var.availability_domain
  display_name        = var.display_name
  shape               = var.shape
  state               = var.state

  shape_config {
    ocpus         = var.ocpus
    memory_in_gbs = var.memory_in_gbs
  }

  # Default boot volume size from the image; Oracle-managed encryption.
  source_details {
    source_type = "image"
    source_id   = var.image_id
  }

  create_vnic_details {
    subnet_id        = var.subnet_id
    display_name     = "${var.display_name}-vnic"
    assign_public_ip = false
  }

  # Oracle Cloud Agent: OS Management Hub plugin. Registration happens when
  # the agent reads the OsmhProfile tag (see freeform_tags below).
  agent_config {
    is_management_disabled = false
    is_monitoring_disabled = false

    plugins_config {
      name          = "OS Management Hub Agent"
      desired_state = var.osmh_profile_id != null ? "ENABLED" : "DISABLED"
    }
  }

  metadata = var.ssh_authorized_keys == null ? {} : {
    ssh_authorized_keys = var.ssh_authorized_keys
  }

  freeform_tags = merge(
    var.freeform_tags,
    var.osmh_profile_id != null ? { OsmhProfile = var.osmh_profile_id } : {},
  )
}
