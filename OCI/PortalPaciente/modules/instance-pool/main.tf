resource "oci_core_instance_configuration" "this" {
  compartment_id = var.compartment_id
  display_name   = var.instance_configuration_name

  instance_details {
    instance_type = "compute"

    launch_details {
      compartment_id = var.compartment_id
      shape          = var.shape

      shape_config {
        ocpus         = var.ocpus
        memory_in_gbs = var.memory_in_gbs
      }

      # Default boot volume size from the image; Oracle-managed encryption.
      source_details {
        source_type = "image"
        image_id    = var.image_id
      }

      # Private only: the subnet itself comes from the pool's placement config.
      create_vnic_details {
        assign_public_ip = false
        freeform_tags    = var.freeform_tags
      }

      # Oracle Cloud Agent: OS Management Hub plugin. Registration happens when
      # the agent reads the OsmhProfile tag (see freeform_tags below).
      agent_config {
        is_management_disabled = false
        is_monitoring_disabled = false # autoscaling reads these metrics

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
  }

  freeform_tags = var.freeform_tags

  # Instance configurations are immutable: any change replaces it. Create the
  # new one first so the pool can be repointed without being destroyed.
  lifecycle {
    create_before_destroy = true
  }
}

resource "oci_core_instance_pool" "this" {
  compartment_id                  = var.compartment_id
  display_name                    = var.instance_pool_name
  instance_configuration_id       = oci_core_instance_configuration.this.id
  size                            = var.initial_size
  instance_display_name_formatter = var.instance_display_name_formatter
  instance_hostname_formatter     = var.instance_hostname_formatter

  dynamic "placement_configurations" {
    for_each = var.availability_domains
    content {
      availability_domain = placement_configurations.value
      primary_subnet_id   = var.subnet_id
    }
  }

  dynamic "load_balancers" {
    for_each = var.load_balancer == null ? [] : [var.load_balancer]
    content {
      load_balancer_id = load_balancers.value.load_balancer_id
      backend_set_name = load_balancers.value.backend_set_name
      port             = load_balancers.value.port
      vnic_selection   = "PrimaryVnic"
    }
  }

  dynamic "lifecycle_management" {
    for_each = var.pre_termination == null ? [] : [var.pre_termination]
    content {
      lifecycle_actions {
        pre_termination {
          is_enabled = true
          timeout    = lifecycle_management.value.timeout_in_seconds

          on_timeout {
            preserve_boot_volume_mode  = lifecycle_management.value.preserve_boot_volume_mode
            preserve_block_volume_mode = lifecycle_management.value.preserve_block_volume_mode
          }
        }
      }
    }
  }

  freeform_tags = var.freeform_tags

  lifecycle {
    # Autoscaling owns the pool size after creation.
    ignore_changes = [size]
  }
}

resource "oci_autoscaling_auto_scaling_configuration" "this" {
  compartment_id       = var.compartment_id
  display_name         = var.autoscaling_name
  cool_down_in_seconds = var.cool_down_in_seconds
  is_enabled           = true

  auto_scaling_resources {
    id   = oci_core_instance_pool.this.id
    type = "instancePool"
  }

  policies {
    display_name = var.autoscaling_policy_name
    policy_type  = "threshold"

    capacity {
      initial = var.initial_size
      min     = var.min_size
      max     = var.max_size
    }

    rules {
      display_name = "scale-out"
      action {
        type  = "CHANGE_COUNT_BY"
        value = 1
      }
      metric {
        metric_type = var.scaling_metric
        threshold {
          operator = "GT"
          value    = var.scale_out_threshold
        }
      }
    }

    rules {
      display_name = "scale-in"
      action {
        type  = "CHANGE_COUNT_BY"
        value = -1
      }
      metric {
        metric_type = var.scaling_metric
        threshold {
          operator = "LT"
          value    = var.scale_in_threshold
        }
      }
    }
  }

  freeform_tags = var.freeform_tags
}
