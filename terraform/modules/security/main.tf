# 1. Jumpbox Security Group (Restricted SSH from Admin IP only)
resource "aws_security_group" "jumpbox" {
  name        = "${var.project_name}-jumpbox-sg"
  description = "Restrict SSH to admin IP; outbound allowed for SSM, kubectl, and psql"
  vpc_id      = var.vpc_id

  ingress {
    description = "SSH from Admin Workstation IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr]
  }

  egress {
    description = "Allow outbound internet and VPC traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-jumpbox-sg"
  }
}

# 2. EKS Worker Nodes Security Group
resource "aws_security_group" "eks_nodes" {
  name        = "${var.project_name}-eks-nodes-sg"
  description = "Allow Envoy NLB target traffic and intra-cluster node communication"
  vpc_id      = var.vpc_id

  ingress {
    description = "Traffic from VPC (NLB health checks, forwarded HTTP/HTTPS, intra-cluster)"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = [var.vpc_cidr_block]
  }

  egress {
    description = "Allow outbound traffic for image pulls, AWS APIs, and NAT egress"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-eks-nodes-sg"
  }
}

# 3. Private RDS PostgreSQL Security Group
resource "aws_security_group" "rds" {
  name        = "${var.project_name}-rds-sg"
  description = "Allow PostgreSQL (5432) strictly from EKS worker nodes and Jumpbox"
  vpc_id      = var.vpc_id

  ingress {
    description     = "PostgreSQL from EKS FastAPI pods"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.eks_nodes.id]
  }

  ingress {
    description     = "PostgreSQL from Jumpbox for Alembic migrations and psql"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.jumpbox.id]
  }

  egress {
    description = "Allow outbound VPC traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-rds-sg"
  }
}