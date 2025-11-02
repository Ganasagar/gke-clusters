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

# Network for GKE cluster
module "networking" {
  source = "../../modules/networking"

  project_id   = var.project_id
  network_name = var.network_name
  subnet_name  = var.subnet_name
  region       = var.region

  subnet_cidr   = "10.0.0.0/24"
  pods_cidr     = "10.1.0.0/16"
  services_cidr = "10.2.0.0/16"

  enable_nat = true
}

# GKE cluster
module "gke_cluster" {
  source = "../../modules/gke-cluster"

  project_id  = var.project_id
  cluster_name = var.cluster_name
  region      = var.region

  network_name = module.networking.network_name
  subnet_name  = module.networking.subnet_name

  pods_ip_range_name     = module.networking.pods_ip_range_name
  services_ip_range_name = module.networking.services_ip_range_name

  enable_tpu            = false
  enable_private_nodes  = true
  enable_private_endpoint = false
  release_channel       = "REGULAR"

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
