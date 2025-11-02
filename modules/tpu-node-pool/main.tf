resource "google_container_node_pool" "tpu_pool" {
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

    # OAuth scopes for node permissions
    oauth_scopes = var.oauth_scopes

    # Service account
    service_account = var.service_account

    # Labels
    labels = merge(
      var.labels,
      {
        "tpu-type" = var.tpu_type
      }
    )

    # Metadata
    metadata = {
      disable-legacy-endpoints = "true"
    }

    # Taints to prevent non-TPU workloads from scheduling
    dynamic "taint" {
      for_each = var.add_tpu_taint ? [1] : []
      content {
        key    = "cloud.google.com/gke-tpu"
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

  # Placement policy for TPU pod slices
  dynamic "placement_policy" {
    for_each = var.enable_placement_policy ? [1] : []
    content {
      type         = "COMPACT"
      tpu_topology = var.tpu_topology
    }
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
