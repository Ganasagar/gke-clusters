output "node_pool_name" {
  description = "The name of the GPU node pool"
  value       = google_container_node_pool.gpu_pool.name
}

output "node_pool_id" {
  description = "The ID of the GPU node pool"
  value       = google_container_node_pool.gpu_pool.id
}

output "gpu_type" {
  description = "The GPU type configured for this node pool"
  value       = var.gpu_type
}

output "gpu_count" {
  description = "Number of GPUs per node"
  value       = var.gpu_count
}
