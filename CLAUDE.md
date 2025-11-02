# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This repository contains Terraform modules for deploying GKE clusters optimized for AI/ML workloads with GPU and TPU support. The architecture follows a modular approach where core infrastructure (networking, GKE cluster) is separated from workload-specific resources (GPU/TPU node pools).

## Key Development Commands

### Terraform Operations
```bash
# Format all Terraform files
terraform fmt -recursive

# Validate configuration
terraform validate

# Plan changes
terraform plan

# Apply changes
terraform apply

# Destroy resources
terraform destroy
```

### Testing
```bash
# Run Terraform tests (when implemented)
terraform test

# Validate examples
cd examples/<example-name>
terraform init
terraform validate
terraform plan
```

### Documentation
```bash
# Generate module documentation (requires terraform-docs)
terraform-docs markdown table --output-file README.md --output-mode inject modules/<module-name>
```

## Architecture Principles

### Module Structure
Each module follows the standard Terraform module pattern:
- `main.tf` - Primary resource definitions
- `variables.tf` - Input variables with descriptions and validation
- `outputs.tf` - Output values for module composition
- `versions.tf` - Provider version constraints
- `README.md` - Module documentation

### Composition Pattern
The modules are designed to be composed together:
1. **networking** module creates VPC and subnets
2. **gke-cluster** module creates the GKE control plane, references networking outputs
3. **gpu-node-pool** and **tpu-node-pool** modules attach to the GKE cluster

### GKE-Specific Considerations

**Node Pool Management:**
- GPU and TPU node pools are separate modules to allow independent scaling
- Use taints and node selectors to ensure workloads land on correct accelerator types
- TPU node pools require specific GKE versions and machine types (e.g., `ct4p-hightpu-4t`)
- GPU node pools need GPU driver installation via DaemonSets or GKE's automated GPU driver installer

**Networking:**
- GKE clusters require proper IP address planning for pods and services (secondary IP ranges)
- TPU workloads may require specific network configurations for optimal performance
- Private GKE clusters are recommended for production with authorized networks

**Resource Quotas:**
- GPUs and TPUs have regional quotas that must be increased via GCP support
- Different TPU versions (v2, v3, v4, v5e) have different availability zones
- GPU types (T4, V100, A100, H100, L4) have different regional availability

### Variable Naming Conventions
- Use descriptive names: `cluster_name`, not `name`
- Boolean flags: `enable_*` or `use_*`
- Resource identifiers: `*_id` or `*_name`
- Network resources: `network_name`, `subnet_name`, `ip_range_*`

### TPU-Specific Details
- TPU VMs are organized by topology (e.g., 2x2, 4x4 for TPU v4)
- TPU node pools require `--enable-tpu` flag on GKE cluster
- TPU workloads use specific reservation strategies for multi-host pods
- TPU software stack requires specific container images with libtpu

### GPU-Specific Details
- NVIDIA GPUs require GPU drivers (DaemonSet or GKE automation)
- Time-slicing can be configured for sharing GPUs among pods
- MIG (Multi-Instance GPU) support for A100 GPUs
- GPU metrics require DCGM exporter for monitoring

## Critical Implementation Notes

**GKE Release Channels:**
- Use REGULAR or RAPID channel for latest GPU/TPU support
- STABLE channel may lag on new accelerator types

**Workload Identity:**
- Required for pods to authenticate with GCP services
- Configure namespace-to-service-account bindings
- Annotate Kubernetes service accounts with GCP service account emails

**Node Affinity and Taints:**
- GPU node pools: `cloud.google.com/gke-accelerator: <gpu-type>`
- TPU node pools: `cloud.google.com/gke-tpu-accelerator: <tpu-type>`
- Apply taints to prevent non-accelerator workloads from scheduling on expensive nodes

## Module Dependencies

The typical dependency graph:
```
networking (VPC, subnets)
    ↓
gke-cluster (control plane)
    ↓
gpu-node-pool / tpu-node-pool (worker nodes)
```

When creating new modules, ensure proper use of `depends_on` and output/variable references to maintain correct resource creation order.

## Testing Approach

- Examples in `examples/` should be deployable and serve as integration tests
- Use minimal resource configurations in examples to reduce costs
- Include destroy operations in any CI/CD pipeline
- Validate Terraform formatting and validation in pre-commit hooks
