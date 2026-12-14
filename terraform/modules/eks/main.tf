module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 20.31"

  cluster_name    = var.cluster_name
  cluster_version = var.cluster_version

  vpc_id     = var.vpc_id
  subnet_ids = var.private_subnet_ids

  # Enable both private VPC API access and IP-restricted public API access
  cluster_endpoint_private_access      = true
  cluster_endpoint_public_access       = true
  cluster_endpoint_public_access_cidrs = var.endpoint_public_access_cidrs

  # Grants cluster-admin permissions to the IAM user/role running Terraform
  enable_cluster_creator_admin_permissions = true

  # Grant Jumpbox IAM role cluster-admin permissions via EKS Access Entries
  access_entries = {
    jumpbox = {
      principal_arn = var.jumpbox_role_arn

      policy_associations = {
        admin = {
          policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
          access_scope = {
            type = "cluster"
          }
        }
      }
    }
  }

  # Core EKS Managed Add-ons
  cluster_addons = {
    coredns = {
      most_recent = true
    }
    kube-proxy = {
      most_recent = true
    }
    vpc-cni = {
      most_recent = true
    }
    eks-pod-identity-agent = {
      addon_version = "v1.4.1-eksbuild.3"
    }
  }

  cluster_security_group_additional_rules = {
    ingress_jumpbox_443 = {
      description              = "Allow Jumpbox private HTTPS access to EKS API"
      protocol                 = "tcp"
      from_port                = 443
      to_port                  = 443
      type                     = "ingress"
      source_security_group_id = var.jumpbox_sg_id
    }
  }

  # Attach custom tiered Security Group to all managed node groups
  node_security_group_additional_rules = {
    ingress_vpc_all = {
      description = "Allow NLB health checks and forwarded traffic from VPC CIDR"
      protocol    = "-1"
      from_port   = 0
      to_port     = 0
      type        = "ingress"
      cidr_blocks = ["10.0.0.0/16"]
    }
  }

  eks_managed_node_group_defaults = {
    ami_type               = "AL2023_ARM_64_STANDARD"
    vpc_security_group_ids = [var.eks_nodes_sg_id]
    disk_size              = 30
  }

  # Isolated Node Groups for Production vs. Staging workloads
  eks_managed_node_groups = {
    production = {
      name           = "production-np"
      instance_types = var.prod_instance_types

      min_size     = 0
      max_size     = 2
      desired_size = var.prod_node_desired_size

      labels = {
        "node.pool"   = "production-np"
        "environment" = "production"
      }
    }


    staging = {
      name           = "staging-np"
      instance_types = var.staging_instance_types

      min_size     = 0
      max_size     = 2
      desired_size = var.staging_node_desired_size

      labels = {
        "node.pool"   = "staging-np"
        "environment" = "staging"
      }
    }
  }
}

