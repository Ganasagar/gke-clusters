# Name for the GPU node pool - must be unique within the cluster
variable "node_pool_name" {
  description = "The name of the GPU node pool"
  type        = string
}

# Name of the GKE cluster to attach this node pool to - must already exist
variable "cluster_name" {
  description = "The name of the GKE cluster to attach the node pool to"
  type        = string
}

# Location (region or zone) of the GKE cluster - must match the cluster's location
variable "cluster_location" {
  description = "The location of the GKE cluster"
  type        = string
}

# Compute Engine machine type for GPU nodes
# Must be compatible with the selected GPU type
# n1-standard-4: 4 vCPUs, 15 GB RAM (good for T4, P4)
# n1-standard-8: 8 vCPUs, 30 GB RAM (good for V100, multiple T4s)
# a2-highgpu-1g: 12 vCPUs, 85 GB RAM, optimized for A100
# g2-standard-4: 4 vCPUs, 16 GB RAM, optimized for L4
# Default: "n1-standard-4" (cost-effective for single GPU workloads)
variable "machine_type" {
  description = "The machine type for GPU nodes (e.g., n1-standard-4, n1-standard-8)"
  type        = string
  default     = "n1-standard-4"
}

# Type of NVIDIA GPU to attach to each node
# nvidia-tesla-t4: Cost-effective, good for inference (16 GB)
# nvidia-tesla-v100: High performance training (16 GB)
# nvidia-tesla-a100: Latest generation, excellent for large models (40 GB)
# nvidia-a100-80gb: A100 with 80 GB memory for very large models
# nvidia-l4: Cost-effective, good for inference and light training (24 GB)
# nvidia-h100-80gb: Highest performance, latest generation (80 GB)
variable "gpu_type" {
  description = "The GPU type (e.g., nvidia-tesla-t4, nvidia-tesla-v100, nvidia-tesla-a100, nvidia-l4)"
  type        = string
  validation {
    condition = contains([
      "nvidia-tesla-t4",
      "nvidia-tesla-v100",
      "nvidia-tesla-p4",
      "nvidia-tesla-p100",
      "nvidia-tesla-a100",
      "nvidia-a100-80gb",
      "nvidia-l4",
      "nvidia-h100-80gb"
    ], var.gpu_type)
    error_message = "GPU type must be a valid NVIDIA GPU available on GCP."
  }
}

# Number of GPUs to attach to each node
# Allows multiple GPUs per node for distributed training or parallel inference
# Must be compatible with the machine type (e.g., a2-highgpu-1g supports 1 A100)
# Default: 1 (single GPU per node)
variable "gpu_count" {
  description = "Number of GPUs per node"
  type        = number
  default     = 1
  validation {
    condition     = var.gpu_count > 0 && var.gpu_count <= 8
    error_message = "GPU count must be between 1 and 8."
  }
}

# Version of NVIDIA GPU drivers to install
# DEFAULT: Stable, tested version recommended by Google
# LATEST: Most recent driver version (may have newer features but less tested)
# Default: "DEFAULT" (recommended for stability)
variable "gpu_driver_version" {
  description = "GPU driver version (LATEST or DEFAULT)"
  type        = string
  default     = "DEFAULT"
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
# 0: Can scale to zero when no GPU workloads are running (cost savings)
# >0: Maintains minimum capacity for faster pod scheduling
# Default: 0 (scale to zero for cost optimization)
variable "min_node_count" {
  description = "Minimum number of nodes in the pool"
  type        = number
  default     = 0
}

# Maximum number of nodes for autoscaling
# Limits the total number of GPU nodes to prevent unexpected costs
# Consider GPU quotas in your GCP project when setting this value
# Default: 10 (reasonable limit for most workloads)
variable "max_node_count" {
  description = "Maximum number of nodes in the pool"
  type        = number
  default     = 10
}

# Size of the persistent disk attached to each node in GB
# Used for container images, logs, and temporary storage
# 100 GB: Sufficient for most workloads
# 200+ GB: Needed for large container images or datasets
# Default: 100 (adequate for typical AI/ML containers)
variable "disk_size_gb" {
  description = "Size of the disk attached to each node (in GB)"
  type        = number
  default     = 100
}

# Type of persistent disk to use
# pd-standard: HDD-backed, lower cost, slower performance
# pd-ssd: SSD-backed, higher cost, faster performance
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
# Default: null (uses default service account)
variable "service_account" {
  description = "Service account to use for nodes (defaults to default compute service account if not specified)"
  type        = string
  default     = null
}

# OAuth scopes that define what Google Cloud APIs the nodes can access
# cloud-platform: Full access to all GCP services (broad, use with appropriate IAM)
# More restrictive scopes can be used with custom service accounts
# Default: ["https://www.googleapis.com/auth/cloud-platform"] (full access, restrict via IAM)
variable "oauth_scopes" {
  description = "OAuth scopes for node service account"
  type        = list(string)
  default = [
    "https://www.googleapis.com/auth/cloud-platform"
  ]
}

# Whether to add a taint to prevent non-GPU workloads from scheduling on these expensive nodes
# true: Adds nvidia.com/gpu=present:NoSchedule taint (recommended to avoid wasted resources)
# false: Allows any workload to schedule on GPU nodes
# Pods must tolerate the taint and request GPUs to schedule on these nodes
# Default: true (prevents accidental scheduling of CPU-only workloads on GPU nodes)
variable "add_gpu_taint" {
  description = "Add nvidia.com/gpu taint to prevent non-GPU workloads from scheduling"
  type        = bool
  default     = true
}

# Key-value labels to apply to the node pool
# Used for organization, cost allocation, and workload targeting
# Example: { workload = "training", gpu-type = "t4" }
# Default: {} (no additional labels beyond auto-generated ones)
variable "labels" {
  description = "Labels to apply to the node pool"
  type        = map(string)
  default     = {}
}

# Network tags to apply to nodes for firewall rules
# Used to control network access via VPC firewall rules
# Example: ["allow-ssh", "gpu-nodes"]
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
# false: Manual control over node version upgrades
# Default: true (recommended to stay current with updates)
variable "auto_upgrade" {
  description = "Enable auto-upgrade for nodes"
  type        = bool
  default     = true
}

# Maximum number of additional nodes created during an upgrade
# Controls the speed of upgrades at the cost of temporary over-provisioning
# 1: Creates 1 extra node at a time during upgrade (balanced)
# Higher: Faster upgrades but more temporary resources
# Default: 1 (conservative upgrade speed)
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
