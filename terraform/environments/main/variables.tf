variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "eu-north-1"
}

variable "project_name" {
  description = "Project prefix applied to all AWS resources"
  type        = string
  default     = "fastapi-eks-platform"
}

variable "cluster_name" {
  description = "Amazon EKS cluster name"
  type        = string
  default     = "fastapi-eks-cluster"
}

variable "cluster_version" {
  description = "Kubernetes version for EKS"
  type        = string
  default     = "1.32"
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.0.0.0/16"
}

variable "azs" {
  description = "Availability Zones"
  type        = list(string)
  default     = ["eu-north-1a", "eu-north-1b"]
}

variable "private_subnets" {
  description = "Private subnet CIDR blocks"
  type        = list(string)
  default     = ["10.0.0.0/24", "10.0.1.0/24"]
}

variable "public_subnets" {
  description = "Public subnet CIDR blocks"
  type        = list(string)
  default     = ["10.0.3.0/24", "10.0.4.0/24"]
}

variable "admin_cidr" {
  description = "Your current public IP in /32 CIDR format"
  type        = string
}

variable "jumpbox_key_name" {
  description = "Name of your EC2 SSH key pair in eu-north-1"
  type        = string
  default     = "personal-eks-jumpbox"
}

variable "jumpbox_ssh_key_path" {
  description = "Local path to your SSH private key written into Ansible inventory"
  type        = string
  default     = "~/.ssh/personal-eks-jumpbox.pem"
}

variable "domain_name" {
  description = "Root domain name for Route 53 & Envoy HTTPRoutes (used in inventory & Day 5)"
  type        = string
  default     = "example.com"
}

variable "prod_node_desired_size" {
  description = "Desired nodes in production-np (set 0 to pause compute)"
  type        = number
  default     = 1
}

variable "staging_node_desired_size" {
  description = "Desired nodes in staging-np (set 0 to pause compute)"
  type        = number
  default     = 1
}