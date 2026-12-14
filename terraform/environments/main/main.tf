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

# Days 1–2: Network & Perimeter Security Layers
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

# Day 3: Jumpbox & Amazon EKS Cluster
module "jumpbox" {
  source = "../../modules/jumpbox"

  project_name     = var.project_name
  cluster_name     = var.cluster_name
  public_subnet_id = module.vpc.public_subnet_ids[0]
  jumpbox_sg_id    = module.security.jumpbox_sg_id
  key_name         = var.jumpbox_key_name
}

module "eks" {
  source = "../../modules/eks"

  cluster_name    = var.cluster_name
  cluster_version = var.cluster_version

  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids
  eks_nodes_sg_id    = module.security.eks_nodes_sg_id
  jumpbox_sg_id      = module.security.jumpbox_sg_id

  endpoint_public_access_cidrs = [
    var.admin_cidr,
    "${module.jumpbox.jumpbox_public_ip}/32"
  ]

  jumpbox_role_arn          = module.jumpbox.jumpbox_role_arn
  prod_node_desired_size    = var.prod_node_desired_size
  staging_node_desired_size = var.staging_node_desired_size
}