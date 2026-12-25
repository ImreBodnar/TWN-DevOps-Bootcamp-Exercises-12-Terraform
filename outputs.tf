output "cluster_id" {
  description = "EKS cluster id."
  value       = module.twn-e12-eks.cluster_id
}

output "cluster_name" {
  description = "EKS cluster name."
  value       = module.twn-e12-eks.cluster_name
}

output "cluster_endpoint" {
  description = "EKS endpoint."
  value       = module.twn-e12-eks.cluster_endpoint
}