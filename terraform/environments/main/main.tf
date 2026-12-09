terraform {
  required_version = ">= 1.8.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.70"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }

  # Replace <YOUR_BOOTSTRAP_BUCKET_NAME> with the output from terraform/bootstrap
  backend "s3" {
    bucket         = "fastapi-eks-platform-tfstate-bc3d20b0"
    key            = "environments/main/terraform.tfstate"
    region         = "eu-north-1"
    dynamodb_table = "fastapi-eks-platform-tflocks"
    encrypt        = true
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = "multi-tenant"
      ManagedBy   = "Terraform"
    }
  }
}

# Day 1: Network & Perimeter Security Layers
module "vpc" {
  source = "../../modules/vpc"

  project_name    = var.project_name
  cluster_name    = var.cluster_name
  vpc_cidr        = var.vpc_cidr
  azs             = var.azs
  private_subnets = var.private_subnets
  public_subnets  = var.public_subnets
}

module "security" {
  source = "../../modules/security"

  project_name   = var.project_name
  vpc_id         = module.vpc.vpc_id
  vpc_cidr_block = module.vpc.vpc_cidr_block
  admin_cidr     = var.admin_cidr
}

# Days 3–6 modules (jumpbox, eks, rds, dns_tls) will be appended below next