# The GCP project ID where the GKE cluster will be created
variable "project_id" {
  description = "The GCP project ID"
  type        = string
}

# Name for the GKE cluster - must be unique within the project and region
variable "cluster_name" {
  description = "The name of the GKE cluster"
  type        = string
}

# GCP region where the cluster control plane will be located (e.g., us-central1, us-east1)
variable "region" {
  description = "The region to host the cluster in"
  type        = string
}

# Name of the VPC network - must already exist or be created by the networking module
variable "network_name" {
  description = "The VPC network to host the cluster in"
  type        = string
}

# Name of the subnet within the VPC - must already exist or be created by the networking module
variable "subnet_name" {
  description = "The subnetwork to host the cluster in"
  type        = string
}

# Name of the secondary IP range for pod IP addresses - defined in the subnet configuration
# GKE uses this range to assign IPs to pods
variable "pods_ip_range_name" {
  description = "The name of the secondary IP range for pods"
  type        = string
}

# Name of the secondary IP range for service IP addresses - defined in the subnet configuration
# GKE uses this range to assign cluster IPs to Kubernetes services
variable "services_ip_range_name" {
  description = "The name of the secondary IP range for services"
  type        = string
}

# Whether to enable TPU support on the cluster - required for attaching TPU node pools
# Default: true (enabled to support AI/ML workloads)
variable "enable_tpu" {
  description = "Enable TPU support for the cluster"
  type        = bool
  default     = true
}

# Release channel determines the cadence of cluster updates
# RAPID: Latest features and updates (weekly releases)
# REGULAR: Balanced approach with new features after testing (monthly releases)
# STABLE: Most stable, production-ready releases (quarterly releases)
# Default: "REGULAR" - recommended for most AI/ML workloads
variable "release_channel" {
  description = "The release channel for GKE cluster updates"
  type        = string
  default     = "REGULAR"
  validation {
    condition     = contains(["RAPID", "REGULAR", "STABLE"], var.release_channel)
    error_message = "Release channel must be RAPID, REGULAR, or STABLE."
  }
}

# Whether nodes should have external IP addresses
# true: Nodes are private (no external IPs), use Cloud NAT for internet access - recommended for security
# false: Nodes have external IPs and can directly access the internet
# Default: true (private nodes for enhanced security)
variable "enable_private_nodes" {
  description = "Enable private nodes (nodes without external IP addresses)"
  type        = bool
  default     = true
}

# Whether the GKE control plane endpoint is accessible from the internet
# true: Control plane accessible only via internal IPs (requires VPN/interconnect)
# false: Control plane accessible via external IP (can be restricted with master_authorized_networks)
# Default: false (external endpoint enabled for easier access, restrict with authorized networks)
variable "enable_private_endpoint" {
  description = "Enable private endpoint (master accessible only from internal IPs)"
  type        = bool
  default     = false
}

# CIDR block for the GKE control plane (master)
# This is an internal IP range used for the control plane - must not overlap with other network ranges
# Requires a /28 CIDR block (16 IP addresses)
# Default: "172.16.0.0/28"
variable "master_ipv4_cidr_block" {
  description = "The IP range in CIDR notation for the GKE master"
  type        = string
  default     = "172.16.0.0/28"
}

# List of external CIDR blocks that can access the GKE control plane API
# Used to restrict access to kubectl and other Kubernetes API clients
# Empty list means no restrictions (not recommended for production)
# Example: [{ cidr_block = "203.0.113.0/24", display_name = "Office Network" }]
# Default: [] (no restrictions)
variable "master_authorized_networks" {
  description = "List of CIDR blocks allowed to access the GKE master"
  type = list(object({
    cidr_block   = string
    display_name = string
  }))
  default = []
}

# Which GKE components should send logs to Cloud Logging
# SYSTEM_COMPONENTS: Logs from GKE system components (kubelet, docker, etc.)
# WORKLOADS: Logs from container stdout/stderr
# Default: ["SYSTEM_COMPONENTS", "WORKLOADS"] - comprehensive logging for troubleshooting
variable "logging_components" {
  description = "List of GKE components for which to enable logging"
  type        = list(string)
  default     = ["SYSTEM_COMPONENTS", "WORKLOADS"]
}

# Which GKE components should send metrics to Cloud Monitoring
# SYSTEM_COMPONENTS: Metrics from GKE system components
# Default: ["SYSTEM_COMPONENTS"] - essential cluster monitoring
variable "monitoring_components" {
  description = "List of GKE components for which to enable monitoring"
  type        = list(string)
  default     = ["SYSTEM_COMPONENTS"]
}

# Whether to enable Google Cloud Managed Service for Prometheus
# Provides Prometheus-compatible monitoring with automatic collection and querying
# Useful for monitoring GPU/TPU workloads with custom metrics
# Default: true (enabled for better observability of AI/ML workloads)
variable "enable_managed_prometheus" {
  description = "Enable Google Cloud Managed Service for Prometheus"
  type        = bool
  default     = true
}

# Binary Authorization mode for validating container images before deployment
# DISABLED: No validation (default for development)
# PROJECT_SINGLETON_POLICY_ENFORCE: Enforce project-level policy
# Useful for production to ensure only trusted images are deployed
# Default: "DISABLED"
variable "binary_authorization_mode" {
  description = "Binary Authorization mode for the cluster"
  type        = string
  default     = "DISABLED"
}

# Time of day when GKE can perform maintenance operations (cluster updates, node pool updates)
# Format: HH:MM in UTC timezone
# Choose a time with minimal workload impact (e.g., 3 AM)
# Default: "03:00" (3 AM UTC)
variable "maintenance_start_time" {
  description = "Start time for daily maintenance window (HH:MM format)"
  type        = string
  default     = "03:00"
}

# Key-value labels to apply to the cluster resource
# Used for organization, billing, and resource management
# Example: { environment = "production", team = "ml-team", cost-center = "ai" }
# Default: {} (no labels)
variable "labels" {
  description = "Labels to apply to the cluster"
  type        = map(string)
  default     = {}
}
