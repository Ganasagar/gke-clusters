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

# ===================================
# PRIVATE CLUSTER CONFIGURATION
# ===================================
# These settings control whether your GKE cluster is private (enhanced security)
# or public (easier access but less secure)

# Whether nodes should have external IP addresses
# RECOMMENDED: true (private nodes) for production environments
#
# true: Nodes are private (no external IPs)
#       - Worker nodes cannot be accessed directly from the internet
#       - Nodes use Cloud NAT for outbound internet access (downloading images, etc.)
#       - More secure as attack surface is reduced
#       - Requires Cloud NAT to be configured in your network
#
# false: Nodes have external IPs
#        - Nodes can be accessed from the internet (if firewall allows)
#        - Nodes have direct internet access
#        - Easier for testing but less secure
#
# Default: true (private nodes for enhanced security)
variable "enable_private_nodes" {
  description = "Enable private nodes (nodes without external IP addresses)"
  type        = bool
  default     = true
}

# Whether the GKE control plane (master) endpoint is accessible from the internet
# RECOMMENDED: false for ease of use, true for maximum security
#
# true: Private endpoint (control plane accessible only from internal IPs)
#       - kubectl commands only work from within your VPC or via VPN/Cloud Interconnect
#       - Maximum security - no public internet access to cluster API
#       - Best for production when you have VPN/interconnect setup
#
# false: Public endpoint (control plane accessible via external IP)
#        - kubectl commands work from anywhere (subject to master_authorized_networks)
#        - Easier for development and CI/CD pipelines
#        - Still secure when combined with master_authorized_networks
#
# Default: false (public endpoint for easier access, secure with authorized networks)
variable "enable_private_endpoint" {
  description = "Enable private endpoint (master accessible only from internal IPs)"
  type        = bool
  default     = false
}

# CIDR block for the GKE control plane (master)
# This is an internal IP range used exclusively for the control plane
#
# REQUIREMENTS:
# - Must be a /28 CIDR block (provides 16 IP addresses)
# - Must NOT overlap with your VPC network ranges, pod ranges, or service ranges
# - Must be in the RFC 1918 private IP space
#
# COMMON SAFE CHOICES:
# - "172.16.0.0/28"    (172.16.0.0 - 172.16.0.15)    - Default, good for most cases
# - "172.16.0.16/28"   (172.16.0.16 - 172.16.0.31)   - If you need multiple clusters
# - "172.16.0.32/28"   (172.16.0.32 - 172.16.0.47)   - For a third cluster
# - "10.0.0.0/28"      (10.0.0.0 - 10.0.0.15)        - If 172.16.0.0 conflicts
# - "192.168.255.240/28" (192.168.255.240 - 192.168.255.255) - Alternative range
#
# Default: "172.16.0.0/28"
variable "master_ipv4_cidr_block" {
  description = "The IP range in CIDR notation for the GKE master (must be /28)"
  type        = string
  default     = "172.16.0.0/28"
}

# List of external CIDR blocks that can access the GKE control plane API
# This is your allowlist for who can run kubectl commands and access the Kubernetes API
#
# IMPORTANT: Empty list means NO restrictions - anyone on the internet can attempt to connect
# (they still need credentials, but this is not recommended for production)
#
# HOW TO USE:
# 1. Find your public IP: curl ifconfig.me
# 2. Add it with /32 suffix for single IP: "203.0.113.45/32"
# 3. Or add your office network range: "203.0.113.0/24"
#
# EXAMPLES:
# Single developer IP:
#   [{ cidr_block = "203.0.113.45/32", display_name = "John's Home IP" }]
#
# Office network:
#   [{ cidr_block = "203.0.113.0/24", display_name = "Office Network" }]
#
# Multiple locations:
#   [
#     { cidr_block = "203.0.113.0/24", display_name = "Office Network" },
#     { cidr_block = "198.51.100.50/32", display_name = "CI/CD Pipeline" },
#     { cidr_block = "192.0.2.0/24", display_name = "VPN Users" }
#   ]
#
# COMMON CIDR SIZES:
# /32 = 1 IP address (single machine)
# /24 = 256 IP addresses (small office network)
# /16 = 65,536 IP addresses (large corporate network)
#
# Default: [] (no restrictions - NOT recommended for production)
variable "master_authorized_networks" {
  description = "List of CIDR blocks allowed to access the GKE master API"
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

# Whether to enable Shielded GKE Nodes on the cluster
# Shielded GKE Nodes provide strong cryptographic identity for nodes and protect against boot-level malware
# Default: true (enabled for enhanced security)
variable "enable_shielded_nodes" {
  description = "Enable Shielded GKE Nodes feature"
  type        = bool
  default     = true
}

# Whether to enable Secure Boot for Shielded Nodes
# Secure Boot verifies the digital signature of all boot components to ensure only trusted software runs
# Requires enable_shielded_nodes to be true
# Default: true (enabled for enhanced security)
variable "enable_secure_boot" {
  description = "Enable Secure Boot for Shielded Nodes"
  type        = bool
  default     = true
}

# Whether to enable Integrity Monitoring for Shielded Nodes
# Integrity Monitoring monitors the runtime boot integrity of nodes and detects boot-level tampering
# Requires enable_shielded_nodes to be true
# Default: true (enabled for enhanced security)
variable "enable_integrity_monitoring" {
  description = "Enable Integrity Monitoring for Shielded Nodes"
  type        = bool
  default     = true
}
