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

# Primary CIDR range for the subnet - used for node IP addresses
# Example: "10.0.0.0/24" provides 256 IP addresses for GKE nodes
# Ensure this doesn't overlap with other networks or secondary ranges
variable "subnet_cidr" {
  description = "The CIDR range for the subnet"
  type        = string
}

# Secondary CIDR range for GKE pod IP addresses
# GKE assigns pod IPs from this range using alias IPs
# Needs to be large enough for all pods: nodes × max_pods_per_node
# Example: "10.1.0.0/16" provides 65,536 IP addresses for pods
# Must not overlap with subnet_cidr or services_cidr
variable "pods_cidr" {
  description = "The CIDR range for GKE pods"
  type        = string
}

# Secondary CIDR range for GKE service (ClusterIP) addresses
# GKE assigns service IPs from this range for internal load balancing
# Typically smaller than pods range (fewer services than pods)
# Example: "10.2.0.0/16" provides 65,536 IP addresses for services
# Must not overlap with subnet_cidr or pods_cidr
variable "services_cidr" {
  description = "The CIDR range for GKE services"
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
