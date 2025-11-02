output "node_pool_name" {
  description = "The name of the TPU node pool"
  value       = google_container_node_pool.tpu_pool.name
}

output "node_pool_id" {
  description = "The ID of the TPU node pool"
  value       = google_container_node_pool.tpu_pool.id
}

output "tpu_type" {
  description = "The TPU type configured for this node pool"
  value       = var.tpu_type
}

output "machine_type" {
  description = "The machine type for the TPU nodes"
  value       = var.machine_type
}
