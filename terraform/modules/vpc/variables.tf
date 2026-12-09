variable "project_name" {
  description = "Project prefix for VPC resource naming"
  type        = string
}

variable "cluster_name" {
  description = "EKS cluster name used for AWS Load Balancer subnet discovery tags"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the dedicated VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "azs" {
  description = "Availability Zones in eu-north-1 (minimum 2 required for EKS)"
  type        = list(string)
  default     = ["eu-north-1a", "eu-north-1b"]
}

variable "private_subnets" {
  description = "Private subnet CIDRs for EKS worker nodes and private RDS"
  type        = list(string)
  default     = ["10.0.0.0/24", "10.0.1.0/24"]
}

variable "public_subnets" {
  description = "Public subnet CIDRs for Envoy NLB, NAT Gateway, and Jumpbox"
  type        = list(string)
  default     = ["10.0.3.0/24", "10.0.4.0/24"]
}

variable "enable_flow_logs" {
  description = "Enable VPC Flow Logs to CloudWatch for network traffic auditing"
  type        = bool
  default     = true
}

variable "flow_log_retention_days" {
  description = "CloudWatch Log Group retention in days for VPC Flow Logs"
  type        = number
  default     = 7
}