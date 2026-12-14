output "vpc_id" {
  description = "Dedicated VPC ID"
  value       = module.vpc.vpc_id
}

output "private_subnet_ids" {
  description = "Private subnet IDs (EKS & RDS)"
  value       = module.vpc.private_subnet_ids
}

output "public_subnet_ids" {
  description = "Public subnet IDs (NLB, NAT GW, Jumpbox)"
  value       = module.vpc.public_subnet_ids
}

output "public_network_acl_id" {
  description = "Public tier Network ACL ID"
  value       = module.vpc.public_network_acl_id
}

output "private_network_acl_id" {
  description = "Private tier Network ACL ID"
  value       = module.vpc.private_network_acl_id
}

output "nat_gateway_ip" {
  description = "NAT Gateway public Elastic IP"
  value       = module.vpc.nat_public_ips
}

output "jumpbox_sg_id" {
  description = "Jumpbox Security Group ID"
  value       = module.security.jumpbox_sg_id
}

output "eks_nodes_sg_id" {
  description = "EKS Worker Nodes Security Group ID"
  value       = module.security.eks_nodes_sg_id
}

output "rds_sg_id" {
  description = "Private RDS Security Group ID"
  value       = module.security.rds_sg_id
}

output "jumpbox_instance_id" {
  description = "EC2 Instance ID of the Jumpbox"
  value       = module.jumpbox.jumpbox_instance_id
}

output "jumpbox_public_ip" {
  description = "Elastic IP address of the Jumpbox"
  value       = module.jumpbox.jumpbox_public_ip
}

output "eks_cluster_name" {
  description = "Provisioned Amazon EKS cluster name"
  value       = module.eks.cluster_name
}

output "eks_cluster_endpoint" {
  description = "Amazon EKS Kubernetes API endpoint URL"
  value       = module.eks.cluster_endpoint
}