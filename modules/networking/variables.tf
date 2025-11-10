# The GCP project ID where the VPC network will be created
variable "project_id" {
  description = "The GCP project ID"
  type        = string
}

# Name for the VPC network - must be unique within the project
variable "network_name" {
  description = "The name of the VPC network"
  type        = string
}

# Name for the subnet within the VPC - must be unique within the network
variable "subnet_name" {
  description = "The name of the subnet"
  type        = string
}

# GCP region where the subnet will be created (e.g., us-central1, us-east1)
# Must match the region where GKE cluster will be deployed
variable "region" {
  description = "The region for the subnet"
  type        = string
}

# ===================================
# NETWORK IP ADDRESSING (CIDR RANGES)
# ===================================
# These CIDR ranges define the IP addressing for your GKE cluster
# CRITICAL: These ranges must NOT overlap with each other or existing networks
#
# RECOMMENDED CONFIGURATION FOR BEGINNERS:
# - subnet_cidr:   "10.0.0.0/24"     (256 IPs for nodes)
# - pods_cidr:     "10.1.0.0/16"     (65,536 IPs for pods)
# - services_cidr: "10.2.0.0/16"     (65,536 IPs for services)
#
# This provides a clean, non-overlapping setup suitable for most clusters

# Primary CIDR range for the subnet - used for GKE node IP addresses
# This is where your worker nodes (VMs running containers) get their IPs from
#
# SIZING GUIDE:
# - /24 = 256 IPs (good for clusters with up to ~200 nodes)
# - /22 = 1,024 IPs (good for clusters with up to ~900 nodes)
# - /20 = 4,096 IPs (good for large clusters with up to ~3,800 nodes)
#
# EXAMPLE CONFIGURATIONS:
# Small cluster (up to 50 nodes):
#   "10.0.0.0/24" (provides 256 IPs, 10.0.0.0 - 10.0.0.255)
#
# Medium cluster (up to 500 nodes):
#   "10.0.0.0/22" (provides 1,024 IPs, 10.0.0.0 - 10.0.3.255)
#
# Large cluster (up to 2000 nodes):
#   "10.0.0.0/20" (provides 4,096 IPs, 10.0.0.0 - 10.0.15.255)
#
# Multiple clusters in same VPC (use different subnets):
#   Cluster 1: "10.0.0.0/24"
#   Cluster 2: "10.0.1.0/24"
#   Cluster 3: "10.0.2.0/24"
#
# MUST NOT overlap with pods_cidr, services_cidr, or master_ipv4_cidr_block
variable "subnet_cidr" {
  description = "The CIDR range for the subnet (node IPs)"
  type        = string
}

# Secondary CIDR range for GKE pod IP addresses
# Every container (pod) in your cluster gets an IP from this range
#
# SIZING GUIDE:
# Calculate: (number of nodes) × (max pods per node) = total pod IPs needed
# Default max pods per node: 110
#
# EXAMPLE CALCULATIONS:
# 10 nodes × 110 pods = 1,100 pod IPs needed → Use /21 (2,048 IPs) or larger
# 50 nodes × 110 pods = 5,500 pod IPs needed → Use /19 (8,192 IPs) or larger
# 100 nodes × 110 pods = 11,000 pod IPs needed → Use /18 (16,384 IPs) or larger
#
# RECOMMENDED CONFIGURATIONS:
# Small cluster (10-20 nodes):
#   "10.1.0.0/16" (provides 65,536 IPs, 10.1.0.0 - 10.1.255.255)
#   Supports up to ~596 nodes with 110 pods each
#
# Medium cluster (50-100 nodes):
#   "10.1.0.0/16" (provides 65,536 IPs)
#   Still sufficient for medium workloads
#
# Large cluster (200+ nodes):
#   "10.1.0.0/15" (provides 131,072 IPs, 10.1.0.0 - 10.2.255.255)
#   Supports up to ~1,192 nodes with 110 pods each
#
# Multiple clusters (different ranges):
#   Cluster 1 pods: "10.1.0.0/16"
#   Cluster 2 pods: "10.3.0.0/16"
#   Cluster 3 pods: "10.5.0.0/16"
#
# MUST NOT overlap with subnet_cidr or services_cidr
variable "pods_cidr" {
  description = "The CIDR range for GKE pods (container IPs)"
  type        = string
}

# Secondary CIDR range for GKE service (ClusterIP) addresses
# Kubernetes Services get ClusterIP addresses from this range for internal load balancing
#
# SIZING GUIDE:
# Typically you need far fewer service IPs than pod IPs
# Most clusters have hundreds to thousands of services
#
# RECOMMENDED CONFIGURATIONS:
# Small cluster (up to 1,000 services):
#   "10.2.0.0/20" (provides 4,096 IPs, 10.2.0.0 - 10.2.15.255)
#
# Medium cluster (up to 10,000 services):
#   "10.2.0.0/16" (provides 65,536 IPs, 10.2.0.0 - 10.2.255.255)
#   This is a safe default for most clusters
#
# Large cluster (up to 50,000 services):
#   "10.2.0.0/15" (provides 131,072 IPs, 10.2.0.0 - 10.3.255.255)
#
# Multiple clusters (different ranges):
#   Cluster 1 services: "10.2.0.0/16"
#   Cluster 2 services: "10.4.0.0/16"
#   Cluster 3 services: "10.6.0.0/16"
#
# NOTE: Services are virtual IPs (not real network interfaces)
# It's better to over-allocate here as it doesn't consume real resources
#
# MUST NOT overlap with subnet_cidr or pods_cidr
variable "services_cidr" {
  description = "The CIDR range for GKE services (ClusterIP addresses)"
  type        = string
}

# Name identifier for the secondary IP range used for pods
# Referenced by GKE cluster configuration
# Default: "pods" (standard naming convention)
variable "pods_ip_range_name" {
  description = "The name of the secondary IP range for pods"
  type        = string
  default     = "pods"
}

# Name identifier for the secondary IP range used for services
# Referenced by GKE cluster configuration
# Default: "services" (standard naming convention)
variable "services_ip_range_name" {
  description = "The name of the secondary IP range for services"
  type        = string
  default     = "services"
}

# VPC routing mode determines how routes are shared
# REGIONAL: Routes are only available within the region (lower cost, better isolation)
# GLOBAL: Routes are available across all regions (higher cost, better multi-region connectivity)
# Default: "REGIONAL" (sufficient for single-region GKE clusters, lower cost)
variable "routing_mode" {
  description = "The network routing mode (REGIONAL or GLOBAL)"
  type        = string
  default     = "REGIONAL"
}

# Whether to enable Private Google Access on the subnet
# Allows private nodes to access Google APIs (Storage, BigQuery, etc.) without external IPs
# Required for GKE private nodes to pull container images from GCR/Artifact Registry
# Default: true (essential for private GKE clusters)
variable "enable_private_google_access" {
  description = "Enable private Google access for the subnet"
  type        = bool
  default     = true
}

# Whether to create a Cloud NAT for outbound internet access
# Enables private nodes to access the internet (for pulling images from Docker Hub, PyPI, etc.)
# NAT provides outbound connectivity without exposing nodes to inbound traffic
# Default: true (required for private nodes to access external resources)
variable "enable_nat" {
  description = "Enable Cloud NAT for the network"
  type        = bool
  default     = true
}

# Whether to enable logging for Cloud NAT
# Logs translation events and errors for debugging connectivity issues
# Can generate significant log volume and costs
# Default: false (disabled to reduce costs, enable for troubleshooting)
variable "nat_log_enable" {
  description = "Enable NAT logging"
  type        = bool
  default     = false
}

# Filter level for NAT logs when nat_log_enable is true
# ERRORS_ONLY: Only log NAT errors (minimal logging)
# TRANSLATIONS_ONLY: Log successful translations (moderate logging)
# ALL: Log all NAT events (verbose logging, high costs)
# Default: "ERRORS_ONLY" (minimal logging for error detection)
variable "nat_log_filter" {
  description = "NAT log filter (ERRORS_ONLY, TRANSLATIONS_ONLY, ALL)"
  type        = string
  default     = "ERRORS_ONLY"
}

# Time interval for aggregating VPC flow logs
# INTERVAL_5_SEC: 5 second aggregation (more detailed, higher costs)
# INTERVAL_30_SEC, INTERVAL_1_MIN, INTERVAL_5_MIN, etc. (less detail, lower costs)
# Default: "INTERVAL_5_SEC" (good balance for network monitoring)
variable "flow_logs_interval" {
  description = "Flow logs aggregation interval"
  type        = string
  default     = "INTERVAL_5_SEC"
}

# Sampling rate for VPC flow logs (fraction of traffic to log)
# 0.0: No flow logs (minimum cost)
# 0.5: Sample 50% of traffic (balanced cost/visibility)
# 1.0: Log all traffic (maximum visibility, highest cost)
# Default: 0.5 (50% sampling for cost-effective monitoring)
variable "flow_logs_sampling" {
  description = "Flow logs sampling rate (0.0 - 1.0)"
  type        = number
  default     = 0.5
}

# Metadata fields to include in VPC flow logs
# INCLUDE_ALL_METADATA: All available metadata (comprehensive, higher costs)
# EXCLUDE_ALL_METADATA: Minimal metadata (lower costs)
# CUSTOM_METADATA: Specify custom fields
# Default: "INCLUDE_ALL_METADATA" (comprehensive logging for troubleshooting)
variable "flow_logs_metadata" {
  description = "Flow logs metadata"
  type        = string
  default     = "INCLUDE_ALL_METADATA"
}
