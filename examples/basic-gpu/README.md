# Basic GPU Example

This example creates a **private GKE cluster** with a GPU node pool using NVIDIA T4 GPUs.

## What is a Private Cluster?

This example demonstrates a **partially private cluster** (recommended for most use cases):
- **Private nodes**: Worker nodes have no external IP addresses, cannot be accessed from the internet
- **Public endpoint**: Control plane API accessible via public IP (can use kubectl from your laptop)
- **Cloud NAT**: Allows private nodes to download images and access external APIs
- **Shielded nodes**: Enhanced security with secure boot and integrity monitoring

For a **fully private cluster** (maximum security), set `enable_private_endpoint = true` in the GKE module, but note this requires VPN or Cloud Interconnect for kubectl access.

## Resources Created

- VPC network with subnet and Cloud NAT (for private node internet access)
- GKE cluster (regional, private nodes, shielded nodes enabled)
- GPU node pool with T4 GPUs (autoscaling 0-5 nodes)

## Network Configuration (CIDR Ranges)

This example uses the following non-overlapping CIDR ranges:

| Resource | CIDR Range | IPs Available | Purpose |
|----------|------------|---------------|---------|
| Node subnet | `10.0.0.0/24` | 256 | GKE worker node IP addresses |
| Pods | `10.1.0.0/16` | 65,536 | Container (pod) IP addresses |
| Services | `10.2.0.0/16` | 65,536 | Kubernetes Service ClusterIPs |
| Control plane | `172.16.0.0/28` | 16 | GKE control plane internal IPs |

**For multiple clusters**: Use different ranges (e.g., Cluster 2: `10.0.1.0/24`, `10.3.0.0/16`, `10.4.0.0/16`)

## Usage

1. Copy the example tfvars file:
```bash
cp terraform.tfvars.example terraform.tfvars
```

2. Edit `terraform.tfvars` with your project ID and preferences

3. **(Optional but RECOMMENDED for production)** Configure authorized networks in `main.tf`:
```bash
# Find your public IP
curl ifconfig.me

# Then uncomment and update the master_authorized_networks section in main.tf
# with your IP address (add /32 suffix for single IP)
```

4. Initialize and apply:
```bash
terraform init
terraform plan
terraform apply
```

5. Get cluster credentials:
```bash
gcloud container clusters get-credentials ai-ml-cluster --region us-central1 --project YOUR_PROJECT_ID
```

5. Deploy a GPU workload:
```bash
kubectl apply -f - <<EOF
apiVersion: v1
kind: Pod
metadata:
  name: gpu-test
spec:
  restartPolicy: OnFailure
  nodeSelector:
    cloud.google.com/gke-accelerator: nvidia-tesla-t4
  tolerations:
  - key: nvidia.com/gpu
    operator: Equal
    value: present
    effect: NoSchedule
  containers:
  - name: cuda-container
    image: nvcr.io/nvidia/k8s/cuda-sample:vectoradd-cuda11.2.1
    resources:
      limits:
        nvidia.com/gpu: 1
EOF
```

## Private Cluster Options

### Current Configuration (Partially Private - Recommended)
```hcl
enable_private_nodes    = true   # Nodes have no external IPs
enable_private_endpoint = false  # Control plane accessible via public IP
```
**Pros**: Secure nodes, easy kubectl access from anywhere
**Cons**: Control plane exposed to internet (mitigate with master_authorized_networks)

### Fully Private Cluster (Maximum Security)
```hcl
enable_private_nodes    = true   # Nodes have no external IPs
enable_private_endpoint = true   # Control plane accessible only via internal IPs
```
**Pros**: Maximum security, no public endpoints
**Cons**: Requires VPN or Cloud Interconnect for kubectl access

### Public Cluster (Not Recommended)
```hcl
enable_private_nodes    = false  # Nodes have external IPs
enable_private_endpoint = false  # Control plane accessible via public IP
```
**Pros**: Easy access, simple setup
**Cons**: Reduced security, higher attack surface

## Security Features Enabled

This example enables the following security features:

1. **Shielded Nodes**: Protection against boot-level malware
   - `enable_shielded_nodes = true`
   - `enable_secure_boot = true`
   - `enable_integrity_monitoring = true`

2. **Private Nodes**: No external IP addresses on worker nodes

3. **Workload Identity**: Secure authentication for pods accessing GCP services

4. **Cloud NAT**: Controlled outbound internet access

5. **Binary Authorization**: (Available but disabled by default - set `binary_authorization_mode = "PROJECT_SINGLETON_POLICY_ENFORCE"` to enable)

## Troubleshooting

### Cannot connect to cluster
If you get connection errors, check:
1. Your IP is in `master_authorized_networks` (if configured)
2. If using fully private endpoint, ensure you're connected via VPN

### Nodes cannot pull images
If pods show `ImagePullBackOff`:
1. Verify Cloud NAT is enabled (`enable_nat = true`)
2. Check Private Google Access is enabled (`enable_private_google_access = true`)

### Need to access nodes directly
With private nodes, you cannot SSH directly. Options:
1. Use `kubectl debug` command
2. Set up IAP (Identity-Aware Proxy) tunneling
3. Use a bastion host in the same VPC

## Clean Up

```bash
terraform destroy
```
