variable "cluster_name" {
  description = "Name of the Amazon EKS cluster"
  type        = string
}

variable "cluster_version" {
  description = "Kubernetes version for the EKS control plane"
  type        = string
  default     = "1.32"
}

variable "vpc_id" {
  description = "VPC ID where the EKS cluster will be deployed"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for EKS control plane ENIs and worker nodes"
  type        = list(string)
}

variable "eks_nodes_sg_id" {
  description = "Additional Security Group ID attached to EKS worker nodes"
  type        = string
}

variable "endpoint_public_access_cidrs" {
  description = "List of CIDRs allowed to reach the public EKS Kubernetes API endpoint"
  type        = list(string)
}

variable "jumpbox_role_arn" {
  description = "IAM Role ARN of the Jumpbox to grant cluster-admin access via EKS Access Entries"
  type        = string
}

variable "prod_instance_types" {
  description = "EC2 instance types for the production node group (ARM64 Graviton)"
  type        = list(string)
  default     = ["t4g.small"]
}

variable "prod_node_desired_size" {
  description = "Desired number of nodes in production-np (set to 0 when pausing lab)"
  type        = number
  default     = 1
}

variable "staging_instance_types" {
  description = "EC2 instance types for the staging node group (ARM64 Graviton)"
  type        = list(string)
  default     = ["t4g.small"]
}

variable "staging_node_desired_size" {
  description = "Desired number of nodes in staging-np (set to 0 when pausing lab)"
  type        = number
  default     = 1
}

variable "jumpbox_sg_id" {
  description = "Security group ID of the Jumpbox to allow private EKS API access"
  type        = string
}