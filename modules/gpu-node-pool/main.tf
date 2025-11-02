resource "google_container_node_pool" "gpu_pool" {
  name     = var.node_pool_name
  location = var.cluster_location
  cluster  = var.cluster_name

  initial_node_count = var.initial_node_count

  autoscaling {
    min_node_count = var.min_node_count
    max_node_count = var.max_node_count
  }

  node_config {
    machine_type = var.machine_type
    disk_size_gb = var.disk_size_gb
    disk_type    = var.disk_type

    # GPU configuration
    guest_accelerator {
      type  = var.gpu_type
      count = var.gpu_count
      gpu_driver_installation_config {
        gpu_driver_version = var.gpu_driver_version
      }
    }

    # OAuth scopes for node permissions
    oauth_scopes = var.oauth_scopes

    # Service account
    service_account = var.service_account

    # Labels
    labels = merge(
      var.labels,
      {
        "gpu-type" = var.gpu_type
      }
    )

    # Metadata
    metadata = {
      disable-legacy-endpoints = "true"
    }

    # Taints to prevent non-GPU workloads from scheduling
    dynamic "taint" {
      for_each = var.add_gpu_taint ? [1] : []
      content {
        key    = "nvidia.com/gpu"
        value  = "present"
        effect = "NO_SCHEDULE"
      }
    }

    # Workload Identity
    workload_metadata_config {
      mode = "GKE_METADATA"
    }

    # Shielded instance configuration
    shielded_instance_config {
      enable_secure_boot          = var.enable_secure_boot
      enable_integrity_monitoring = var.enable_integrity_monitoring
    }

    tags = var.network_tags
  }

  management {
    auto_repair  = var.auto_repair
    auto_upgrade = var.auto_upgrade
  }

  upgrade_settings {
    max_surge       = var.max_surge
    max_unavailable = var.max_unavailable
    strategy        = var.upgrade_strategy
  }
}
