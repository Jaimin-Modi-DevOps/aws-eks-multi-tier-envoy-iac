variable "project_name" {
  description = "Project prefix for Jumpbox resource naming"
  type        = string
}

variable "cluster_name" {
  description = "EKS cluster name used in IAM describe policy"
  type        = string
}

variable "public_subnet_id" {
  description = "Public subnet ID where the Jumpbox EC2 instance will launch"
  type        = string
}

variable "jumpbox_sg_id" {
  description = "Security Group ID restricting SSH access to admin_cidr"
  type        = string
}

variable "key_name" {
  description = "Existing EC2 Key Pair name in eu-north-1 (e.g., personal-eks-jumpbox)"
  type        = string
}

variable "instance_type" {
  description = "ARM64 Graviton instance type for Jumpbox"
  type        = string
  default     = "t4g.micro"
}