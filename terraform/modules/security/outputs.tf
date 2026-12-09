output "jumpbox_sg_id" {
  description = "Security Group ID for the Jumpbox instance"
  value       = aws_security_group.jumpbox.id
}

output "eks_nodes_sg_id" {
  description = "Security Group ID for EKS worker nodes"
  value       = aws_security_group.eks_nodes.id
}

output "rds_sg_id" {
  description = "Security Group ID for private RDS PostgreSQL"
  value       = aws_security_group.rds.id
}