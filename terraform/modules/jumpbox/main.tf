# Latest Ubuntu 24.04 LTS ARM64 AMI in the active region
data "aws_ami" "ubuntu_arm64" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-arm64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

# IAM Role for Jumpbox (SSM Session Manager + EKS DescribeCluster)
resource "aws_iam_role" "jumpbox" {
  name = "${var.project_name}-jumpbox-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.jumpbox.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy" "eks_describe" {
  name = "${var.project_name}-jumpbox-eks-describe"
  role = aws_iam_role.jumpbox.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "eks:DescribeCluster",
          "eks:ListClusters"
        ]
        Resource = "arn:aws:eks:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:cluster/${var.cluster_name}"
      }
    ]
  })
}

resource "aws_iam_instance_profile" "jumpbox" {
  name = "${var.project_name}-jumpbox-profile"
  role = aws_iam_role.jumpbox.name
}

# Jumpbox EC2 Instance
resource "aws_instance" "jumpbox" {
  ami                         = data.aws_ami.ubuntu_arm64.id
  instance_type               = var.instance_type
  subnet_id                   = var.public_subnet_id
  vpc_security_group_ids      = [var.jumpbox_sg_id]
  key_name                    = var.key_name
  iam_instance_profile        = aws_iam_instance_profile.jumpbox.name
  associate_public_ip_address = true

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required" # Enforce IMDSv2
    http_put_response_hop_limit = 1
  }

  root_block_device {
    volume_type           = "gp3"
    volume_size           = 20
    encrypted             = true
    delete_on_termination = true
  }

  tags = {
    Name = "${var.project_name}-jumpbox"
    Role = "jumpbox"
  }
}

# Dedicated Elastic IP (allows whitelisting Jumpbox IP in EKS public endpoint CIDRs)
resource "aws_eip" "jumpbox" {
  instance = aws_instance.jumpbox.id
  domain   = "vpc"

  tags = {
    Name = "${var.project_name}-jumpbox-eip"
  }
}