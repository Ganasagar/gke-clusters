terraform {
  required_version = ">= 1.5"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

# ===================================
# NETWORKING MODULE
# ===================================
# Creates VPC network with subnets and IP ranges for GKE
#
# This configuration creates a PRIVATE GKE cluster setup:
# - Private nodes (no external IPs on worker nodes)
# - Public endpoint (control plane accessible from authorized IPs only)
# - Cloud NAT enabled for outbound internet access

module "networking" {
  source = "../../modules/networking"

  project_id   = var.project_id
  network_name = var.network_name
  subnet_name  = var.subnet_name
  region       = var.region

  # CIDR ranges for the cluster
  # These are safe defaults that don't overlap:
  # - Nodes:    10.0.0.0/24    (256 IPs for up to ~200 nodes)
  # - Pods:     10.1.0.0/16    (65,536 IPs for pods)
  # - Services: 10.2.0.0/16    (65,536 IPs for Kubernetes services)
  subnet_cidr   = "10.0.0.0/24"
  pods_cidr     = "10.1.0.0/16"
  services_cidr = "10.2.0.0/16"

  # Cloud NAT enables private nodes to access the internet
  # Required for: pulling container images, downloading packages, accessing external APIs
  enable_nat = true
}

# ===================================
# GKE CLUSTER MODULE
# ===================================
# Creates a GKE cluster optimized for AI/ML workloads with GPU support
#
# PRIVATE CLUSTER CONFIGURATION:
# This example creates a partially private cluster (recommended for most use cases):
# ✓ Private nodes (enable_private_nodes = true)
#   - Worker nodes have NO external IP addresses
#   - Nodes are not directly accessible from the internet
#   - Enhanced security posture
#
# ✓ Public endpoint (enable_private_endpoint = false)
#   - Control plane API is accessible via public IP
#   - You can run kubectl from your laptop/CI-CD
#   - Access controlled by master_authorized_networks (configure below)
#
# For FULLY PRIVATE cluster (maximum security):
# Set enable_private_endpoint = true
# Note: Requires VPN or Cloud Interconnect to access the cluster

module "gke_cluster" {
  source = "../../modules/gke-cluster"

  project_id   = var.project_id
  cluster_name = var.cluster_name
  region       = var.region

  network_name = module.networking.network_name
  subnet_name  = module.networking.subnet_name

  pods_ip_range_name     = module.networking.pods_ip_range_name
  services_ip_range_name = module.networking.services_ip_range_name

  # TPU support (disabled for this GPU-only example)
  enable_tpu = false

  # ===================================
  # PRIVATE CLUSTER SETTINGS
  # ===================================

  # Private nodes: Worker nodes have no external IPs (RECOMMENDED: true)
  enable_private_nodes = true

  # Private endpoint: Control plane accessible only via internal IPs
  # false = Public endpoint (kubectl works from anywhere, subject to master_authorized_networks)
  # true = Private endpoint (kubectl only works from VPC, requires VPN/interconnect)
  enable_private_endpoint = false

  # Control plane CIDR (must not overlap with other ranges)
  # Default "172.16.0.0/28" is safe for most configurations
  master_ipv4_cidr_block = "172.16.0.0/28"

  # Authorized networks: WHO can access the control plane API
  # IMPORTANT: Uncomment and configure this for production!
  #
  # Example 1: Allow access from your current IP only
  #   Find your IP: curl ifconfig.me
  # master_authorized_networks = [
  #   { cidr_block = "YOUR_IP_HERE/32", display_name = "My Home" }
  # ]
  #
  # Example 2: Allow access from office network and CI/CD
  # master_authorized_networks = [
  #   { cidr_block = "203.0.113.0/24", display_name = "Office Network" },
  #   { cidr_block = "198.51.100.10/32", display_name = "GitHub Actions" }
  # ]
  #
  # Example 3: Allow from anywhere (NOT RECOMMENDED for production)
  # master_authorized_networks = [
  #   { cidr_block = "0.0.0.0/0", display_name = "Everywhere" }
  # ]

  # Release channel for GKE updates
  release_channel = "REGULAR"

  # ===================================
  # SECURITY: SHIELDED NODES
  # ===================================
  # Shielded nodes protect against boot-level malware and rootkits
  enable_shielded_nodes       = true
  enable_secure_boot          = true
  enable_integrity_monitoring = true

  labels = {
    environment = "dev"
    purpose     = "ai-ml"
  }
}

# GPU node pool with NVIDIA T4 GPUs
module "gpu_node_pool" {
  source = "../../modules/gpu-node-pool"

  node_pool_name   = "gpu-t4-pool"
  cluster_name     = module.gke_cluster.cluster_name
  cluster_location = module.gke_cluster.cluster_location

  machine_type = "n1-standard-4"
  gpu_type     = "nvidia-tesla-t4"
  gpu_count    = 1

  initial_node_count = 0
  min_node_count     = 0
  max_node_count     = 5

  disk_size_gb = 100
  disk_type    = "pd-standard"

  add_gpu_taint = true

  labels = {
    workload = "training"
  }
}
