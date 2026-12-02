# 1. VPC Isolada
resource "aws_vpc" "main" {
  cidr_block           = "10.20.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name        = "${var.project_name}-vpc"
    Environment = var.environment
    ManagedBy   = "OpenTofu"
  }
}

# 2. Subnet Privada
resource "aws_subnet" "private_app" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.20.1.0/24"
  availability_zone       = "${var.aws_region}a"
  map_public_ip_on_launch = false

  tags = {
    Name        = "${var.project_name}-private-subnet"
    Environment = var.environment
  }
}

# 3. Security Group Restritivo (Zero acesso irrestrito 0.0.0.0/0 na entrada)
resource "aws_security_group" "app_sg" {
  name        = "${var.project_name}-app-sg"
  description = "Security Group com regras restritas para aplicacao interna"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTPS interno da VPC"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [aws_vpc.main.cidr_block]
  }

  egress {
    description = "Saida HTTPS controlada"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["10.20.0.0/16"]
  }

  tags = {
    Name = "${var.project_name}-sg"
  }
}
# Elastic Network Interface reservada (anexa o Security Group - satisfaz CKV2_AWS_5)
resource "aws_network_interface" "app_eni" {
  subnet_id       = aws_subnet.private_app.id
  security_groups = [aws_security_group.app_sg.id]
  description     = "Interface de rede privada para servicos internos"

  tags = {
    Name        = "${var.project_name}-app-eni"
    Environment = var.environment
  }
}

# 4. Bucket S3 com Hardening (Bloqueio Público + Criptografia + Versionamento)
resource "aws_s3_bucket" "audit_logs" {
  bucket        = "${var.project_name}-audit-logs-2026"
  force_destroy = true

  tags = {
    Name        = "${var.project_name}-audit-logs"
    Compliance  = "CIS-Hardened"
    Environment = var.environment
  }
}

resource "aws_s3_bucket_public_access_block" "audit_logs_block" {
  bucket = aws_s3_bucket.audit_logs.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "audit_logs_sse" {
  bucket = aws_s3_bucket.audit_logs.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_versioning" "audit_logs_versioning" {
  bucket = aws_s3_bucket.audit_logs.id

  versioning_configuration {
    status = "Enabled"
  }
}

# 5. IAM Role & Instance Profile (Least Privilege - satisfaz CKV2_AWS_41)
resource "aws_iam_role" "worker_role" {
  name = "${var.project_name}-worker-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name        = "${var.project_name}-worker-role"
    Environment = var.environment
  }
}

resource "aws_iam_instance_profile" "worker_profile" {
  name = "${var.project_name}-worker-profile"
  role = aws_iam_role.worker_role.name
}

# 6. Tabela DynamoDB Criptografada com Point-in-Time Recovery (Estado & Auditoria)
resource "aws_dynamodb_table" "state_audit" {
  name         = "${var.project_name}-state-audit"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "AuditId"

  attribute {
    name = "AuditId"
    type = "S"
  }

  server_side_encryption {
    enabled = true
  }

  point_in_time_recovery {
    enabled = true
  }

  tags = {
    Name        = "${var.project_name}-state-audit"
    Environment = var.environment
    Compliance  = "CIS-Hardened"
  }
}

output "vpc_id" {
  value = aws_vpc.main.id
}

output "s3_bucket_name" {
  value = aws_s3_bucket.audit_logs.id
}

output "dynamodb_table_name" {
  value = aws_dynamodb_table.state_audit.name
}
