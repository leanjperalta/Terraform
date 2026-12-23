# App tier as an autoscaled instance pool in cmp-prod-ppac-app. Instances are
# private (snet-prd-ppac-gru-app-01) and covered by the dg-prd-ppac-osmh-01
# dynamic group in main.tf, which matches every instance in the compartment.
module "app_pool" {
  source = "../../modules/instance-pool"

  compartment_id       = var.app_compartment_id
  availability_domains = [for ad in data.oci_identity_availability_domains.this.availability_domains : ad.name]
  subnet_id            = var.app_subnet_id

  instance_configuration_name = "icfg-prod-ppac-app"
  shape                       = "VM.Standard.E5.Flex"
  ocpus                       = 2
  memory_in_gbs               = 8
  image_id                    = var.app_image_id
  ssh_authorized_keys         = var.ssh_authorized_keys
  osmh_profile_id             = var.osmh_profile_id

  instance_pool_name              = "ipool-prod-ppac-app"
  instance_display_name_formatter = "vm-prd-ppac-backend-$${launchCount}"
  instance_hostname_formatter     = "vm-prd-ppac-backend-$${launchCount}"

  # Register pool instances in lb-prd-ppac-app's backend set (envs/network).
  load_balancer = {
    load_balancer_id = var.app_lb_id
    backend_set_name = "bs_lb_2026-1201-1406"
    port             = 80
  }

  # Lifecycle management: pre-termination enabled, 5 min to finish (e.g.
  # drain sessions); boot and block volumes are always deleted afterwards.
  pre_termination = {
    timeout_in_seconds         = 300
    preserve_boot_volume_mode  = "DELETE_ALWAYS"
    preserve_block_volume_mode = "DELETE_ALWAYS"
  }

  # Threshold policy on CPU: +1 instance above 60%, -1 instance below 40%.
  autoscaling_name        = "scal-prd-ppac-app"
  autoscaling_policy_name = "scal-ply-prd-ppac-app"
  scaling_metric          = "CPU_UTILIZATION"
  scale_out_threshold     = 60
  scale_in_threshold      = 40
  min_size                = var.app_pool_min_size
  max_size                = var.app_pool_max_size
  initial_size            = var.app_pool_initial_size

  freeform_tags = {
    environment         = "prd"
    project             = "portalpaciente"
    owner               = var.owner_tag
    data-classification = "phi"
  }
}
