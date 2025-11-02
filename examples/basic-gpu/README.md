# Basic GPU Example

This example creates a GKE cluster with a GPU node pool using NVIDIA T4 GPUs.

## Resources Created

- VPC network with subnet and Cloud NAT
- GKE cluster (regional, private nodes)
- GPU node pool with T4 GPUs (autoscaling 0-5 nodes)

## Usage

1. Copy the example tfvars file:
```bash
cp terraform.tfvars.example terraform.tfvars
```

2. Edit `terraform.tfvars` with your project ID and preferences

3. Initialize and apply:
```bash
terraform init
terraform plan
terraform apply
```

4. Get cluster credentials:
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

## Clean Up

```bash
terraform destroy
```
