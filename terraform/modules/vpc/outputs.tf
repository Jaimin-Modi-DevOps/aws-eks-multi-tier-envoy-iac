output "vpc_id" {
  description = "ID of the provisioned VPC"
  value       = module.vpc.vpc_id
}

output "vpc_cidr_block" {
  description = "CIDR block of the provisioned VPC"
  value       = module.vpc.vpc_cidr_block
}

output "private_subnet_ids" {
  description = "List of private subnet IDs"
  value       = module.vpc.private_subnets
}

output "public_subnet_ids" {
  description = "List of public subnet IDs"
  value       = module.vpc.public_subnets
}

output "nat_public_ips" {
  description = "Elastic IP(s) assigned to the NAT Gateway"
  value       = module.vpc.nat_public_ips
}

output "public_network_acl_id" {
  description = "Stateless Network ACL ID for public subnets"
  value       = module.vpc.public_network_acl_id
}

output "private_network_acl_id" {
  description = "Stateless Network ACL ID for private subnets"
  value       = module.vpc.private_network_acl_id
}