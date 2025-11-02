# Your GCP project ID where all resources will be created
# Find this in the GCP Console or via: gcloud config get-value project
# This is required - no default value provided for safety
variable "project_id" {
  description = "The GCP project ID"
  type        = string
}

# GCP region where the cluster and all resources will be deployed
# Choose based on:
# - Proximity to users/data (lower latency)
# - GPU/TPU availability (not all regions have all accelerator types)
# - Cost considerations (pricing varies by region)
# Default: "us-central1" (good GPU availability, moderate cost)
variable "region" {
  description = "The GCP region"
  type        = string
  default     = "us-central1"
}

# Name for the GKE cluster
# Must be unique within your project and region
# Used in resource identification and billing
# Default: "ai-ml-cluster" (descriptive name for AI/ML workloads)
variable "cluster_name" {
  description = "The name of the GKE cluster"
  type        = string
  default     = "ai-ml-cluster"
}

# Name for the VPC network that will be created
# All cluster resources will use this network
# Must be unique within your project
# Default: "ai-ml-network" (matches cluster naming convention)
variable "network_name" {
  description = "The name of the VPC network"
  type        = string
  default     = "ai-ml-network"
}

# Name for the subnet within the VPC
# The GKE cluster nodes will be placed in this subnet
# Must be unique within the network
# Default: "ai-ml-subnet" (matches cluster naming convention)
variable "subnet_name" {
  description = "The name of the subnet"
  type        = string
  default     = "ai-ml-subnet"
}
