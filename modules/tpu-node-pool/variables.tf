# Name for the TPU node pool - must be unique within the cluster
variable "node_pool_name" {
  description = "The name of the TPU node pool"
  type        = string
}

# Name of the GKE cluster to attach this node pool to - must already exist with enable_tpu = true
variable "cluster_name" {
  description = "The name of the GKE cluster to attach the node pool to"
  type        = string
}

# Location (region or zone) of the GKE cluster - must match the cluster's location
variable "cluster_location" {
  description = "The location of the GKE cluster"
  type        = string
}

# TPU machine type - determines TPU generation and chip count
# ct4p-hightpu-4t: TPU v4 with 4 chips (single-host pod)
# ct5lp-hightpu-4t: TPU v5e with 4 chips (cost-optimized)
# Format: ct{version}{variant}-hightpu-{chips}t
# Check TPU availability in your region before using
variable "machine_type" {
  description = "The TPU machine type (e.g., ct4p-hightpu-4t, ct5lp-hightpu-4t)"
  type        = string
  validation {
    condition = can(regex("^ct[0-9]+[a-z]*-hightpu-[0-9]+t$", var.machine_type))
    error_message = "Machine type must be a valid TPU machine type (e.g., ct4p-hightpu-4t)."
  }
}

# TPU generation/version for labeling and identification
# v2: 2nd generation (legacy, basic TPUs)
# v3: 3rd generation (good performance, widely available)
# v4: 4th generation (high performance, limited availability)
# v5e: 5th generation edge (cost-optimized, good for training)
# v5p: 5th generation performance (highest performance, limited availability)
variable "tpu_type" {
  description = "The TPU type for labeling (e.g., v2, v3, v4, v5e)"
  type        = string
  validation {
    condition     = contains(["v2", "v3", "v4", "v5e", "v5p"], var.tpu_type)
    error_message = "TPU type must be one of: v2, v3, v4, v5e, v5p."
  }
}

# TPU pod topology configuration for multi-host TPU pods
# Defines the arrangement of TPU chips across hosts
# 2x2x1: 4 chips in a 2x2 grid (single host)
# 2x2x4: 16 chips (4 hosts)
# 4x4x4: 64 chips (16 hosts)
# Required when enable_placement_policy is true
# Empty string for single-host pods
# Default: "" (single-host configuration)
variable "tpu_topology" {
  description = "TPU topology for pod slices (e.g., 2x2x1, 2x2x4, 4x4x4)"
  type        = string
  default     = ""
}

# Whether to enable compact placement policy for TPU pods
# true: Required for multi-host TPU pods to ensure chips are placed close together
# false: For single-host TPU pods or when topology doesn't matter
# Must set tpu_topology when enabled
# Default: false (single-host TPU pods)
variable "enable_placement_policy" {
  description = "Enable placement policy for TPU pods (required for multi-host TPU pods)"
  type        = bool
  default     = false
}

# Number of nodes to create when the node pool is first created
# After creation, autoscaling will adjust the count based on workload demand
# Default: 1 (start with one node)
variable "initial_node_count" {
  description = "Initial number of nodes in the pool"
  type        = number
  default     = 1
}

# Minimum number of nodes for autoscaling
# 0: Can scale to zero when no TPU workloads are running (significant cost savings)
# >0: Maintains minimum capacity for faster pod scheduling
# Default: 0 (scale to zero for cost optimization - TPUs are expensive)
variable "min_node_count" {
  description = "Minimum number of nodes in the pool"
  type        = number
  default     = 0
}

# Maximum number of nodes for autoscaling
# Limits the total number of TPU nodes to prevent unexpected costs
# Consider TPU quotas in your GCP project when setting this value
# TPU quotas are often more limited than GPU quotas
# Default: 10 (reasonable limit for most workloads)
variable "max_node_count" {
  description = "Maximum number of nodes in the pool"
  type        = number
  default     = 10
}

# Size of the persistent disk attached to each node in GB
# Used for container images, logs, checkpoints, and temporary storage
# 100 GB: Sufficient for basic workloads
# 200+ GB: Needed for large models, checkpoints, or datasets
# Default: 100 (adequate for typical TPU training jobs)
variable "disk_size_gb" {
  description = "Size of the disk attached to each node (in GB)"
  type        = number
  default     = 100
}

# Type of persistent disk to use
# pd-standard: HDD-backed, lower cost, slower performance
# pd-ssd: SSD-backed, higher cost, faster performance (recommended for checkpointing)
# pd-balanced: Balanced performance and cost
# Default: "pd-standard" (cost-effective for most workloads)
variable "disk_type" {
  description = "Type of disk (pd-standard or pd-ssd)"
  type        = string
  default     = "pd-standard"
}

# Google Cloud service account to use for node identity
# null: Uses the default Compute Engine service account
# Custom SA: Recommended for production with least-privilege IAM permissions
# Needs access to Cloud Storage for checkpoints and TPU-specific APIs
# Default: null (uses default service account)
variable "service_account" {
  description = "Service account to use for nodes (defaults to default compute service account if not specified)"
  type        = string
  default     = null
}

# OAuth scopes that define what Google Cloud APIs the nodes can access
# cloud-platform: Full access to all GCP services (broad, use with appropriate IAM)
# TPU workloads typically need access to Cloud Storage for datasets and checkpoints
# Default: ["https://www.googleapis.com/auth/cloud-platform"] (full access, restrict via IAM)
variable "oauth_scopes" {
  description = "OAuth scopes for node service account"
  type        = list(string)
  default = [
    "https://www.googleapis.com/auth/cloud-platform"
  ]
}

# Whether to add a taint to prevent non-TPU workloads from scheduling on these expensive nodes
# true: Adds cloud.google.com/gke-tpu=present:NoSchedule taint (strongly recommended)
# false: Allows any workload to schedule on TPU nodes
# Pods must tolerate the taint to schedule on these nodes
# Default: true (prevents accidental scheduling of CPU-only workloads on very expensive TPU nodes)
variable "add_tpu_taint" {
  description = "Add cloud.google.com/gke-tpu taint to prevent non-TPU workloads from scheduling"
  type        = bool
  default     = true
}

# Key-value labels to apply to the node pool
# Used for organization, cost allocation, and workload targeting
# Example: { workload = "llm-training", tpu-version = "v4" }
# Default: {} (no additional labels beyond auto-generated ones)
variable "labels" {
  description = "Labels to apply to the node pool"
  type        = map(string)
  default     = {}
}

# Network tags to apply to nodes for firewall rules
# Used to control network access via VPC firewall rules
# Example: ["allow-ssh", "tpu-nodes"]
# Default: [] (no additional network tags)
variable "network_tags" {
  description = "Network tags to apply to nodes"
  type        = list(string)
  default     = []
}

# Whether GKE should automatically repair unhealthy nodes
# true: Automatically recreates failed nodes (recommended for production)
# false: Manual intervention required for node failures
# Default: true (automatic recovery for better reliability)
variable "auto_repair" {
  description = "Enable auto-repair for nodes"
  type        = bool
  default     = true
}

# Whether GKE should automatically upgrade nodes to match the cluster version
# true: Keeps nodes up-to-date with security patches and features
# false: Manual control over node version upgrades (consider for TPU version compatibility)
# Default: true (recommended to stay current with updates)
variable "auto_upgrade" {
  description = "Enable auto-upgrade for nodes"
  type        = bool
  default     = true
}

# Maximum number of additional nodes created during an upgrade
# Controls the speed of upgrades at the cost of temporary over-provisioning
# 1: Creates 1 extra node at a time during upgrade (balanced)
# Higher: Faster upgrades but more temporary resources (expensive for TPUs)
# Default: 1 (conservative upgrade speed to minimize costs)
variable "max_surge" {
  description = "Maximum number of nodes that can be created beyond the current size during upgrade"
  type        = number
  default     = 1
}

# Maximum number of nodes that can be unavailable during an upgrade
# 0: Ensures no downtime during upgrades (all nodes remain available)
# >0: Allows some nodes to be down simultaneously for faster upgrades
# Default: 0 (zero downtime upgrades)
variable "max_unavailable" {
  description = "Maximum number of nodes that can be unavailable during upgrade"
  type        = number
  default     = 0
}

# Strategy for upgrading nodes in the pool
# SURGE: Creates new nodes before draining old ones (default, safer)
# BLUE_GREEN: Creates entire new pool before draining old pool (requires more quota)
# Default: "SURGE" (standard rolling upgrade)
variable "upgrade_strategy" {
  description = "Strategy for node pool upgrade (SURGE or BLUE_GREEN)"
  type        = string
  default     = "SURGE"
}

# Whether to enable secure boot on nodes
# Ensures nodes boot with verified, trusted software
# Recommended for security-sensitive workloads
# Default: true (enhanced security)
variable "enable_secure_boot" {
  description = "Enable secure boot for nodes"
  type        = bool
  default     = true
}

# Whether to enable integrity monitoring on nodes
# Monitors boot integrity and alerts on unauthorized changes
# Recommended for production workloads
# Default: true (enhanced security monitoring)
variable "enable_integrity_monitoring" {
  description = "Enable integrity monitoring for nodes"
  type        = bool
  default     = true
}
