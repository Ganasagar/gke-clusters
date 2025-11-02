# TPU Land

Terraform modules for deploying Google Kubernetes Engine (GKE) clusters optimized for AI/ML workloads with GPU and TPU support.

## Overview

This repository contains reusable Terraform modules for provisioning GKE clusters configured for running AI/ML applications. The modules handle the complexities of GPU and TPU node pool configuration, networking, and GKE-specific optimizations.

## Modules

- **gke-cluster**: Core GKE cluster with AI/ML optimizations
- **gpu-node-pool**: GPU-accelerated node pools (NVIDIA T4, V100, A100, etc.)
- **tpu-node-pool**: TPU node pools (TPU v2, v3, v4, v5e, etc.)
- **networking**: VPC and subnet configuration for GKE
- **workload-identity**: Workload Identity setup for secure pod-to-GCP authentication

## Prerequisites

- Terraform >= 1.5
- Google Cloud SDK
- GCP Project with required APIs enabled:
  - Kubernetes Engine API
  - Compute Engine API
  - Cloud Resource Manager API

## Quick Start

```bash
# Authenticate with GCP
gcloud auth application-default login

# Initialize Terraform
terraform init

# Plan deployment
terraform plan

# Apply configuration
terraform apply
```

## Project Structure

```
.
├── modules/              # Reusable Terraform modules
│   ├── gke-cluster/     # GKE cluster module
│   ├── gpu-node-pool/   # GPU node pool module
│   ├── tpu-node-pool/   # TPU node pool module
│   └── networking/      # VPC/subnet module
├── examples/            # Example configurations
│   ├── basic-gpu/       # Simple GPU cluster
│   ├── tpu-training/    # TPU training cluster
│   └── multi-accelerator/ # Mixed GPU/TPU cluster
└── tests/               # Terraform tests
```

## License

MIT
