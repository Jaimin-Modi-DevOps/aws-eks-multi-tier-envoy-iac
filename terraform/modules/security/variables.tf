variable "project_name" {
  description = "Project prefix for Security Group naming"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where Security Groups will be created"
  type        = string
}

variable "vpc_cidr_block" {
  description = "VPC CIDR block for internal NLB-to-node and intra-cluster traffic"
  type        = string
}

variable "admin_cidr" {
  description = "Your workstation public IP in /32 CIDR format (e.g., 203.0.113.25/32)"
  type        = string

  validation {
    condition     = can(cidrhost(var.admin_cidr, 0)) && var.admin_cidr != "0.0.0.0/0"
    error_message = "admin_cidr must be a valid CIDR block and cannot be 0.0.0.0/0."
  }
}