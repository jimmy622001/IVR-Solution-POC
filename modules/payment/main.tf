# Create PCI DSS compliant network security group
resource "aws_security_group" "payment_sg" {
  name        = "payment-processing-sg"
  description = "Security group for PCI DSS compliant payment processing"
  vpc_id      = var.vpc_id

  # Restrict inbound traffic to only secure sources
  ingress {
    from_port       = 443
    to_port         = 443
    protocol        = "tcp"
    security_groups = var.allowed_security_group_ids
    description     = "HTTPS access from trusted sources"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow outbound traffic"
  }

  tags = {
    Name = "payment-processing-sg"
    PCI  = "true"
  }
}

# Create encryption key for payment data
resource "aws_kms_key" "payment_encryption_key" {
  description             = "KMS key for payment data encryption"
  deletion_window_in_days = 30
  enable_key_rotation     = true

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "Enable IAM User Permissions"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${var.aws_account_id}:root"
        }
        Action   = "kms:*"
        Resource = "*"
      },
      {
        Sid    = "Allow Lambda to use the key"
        Effect = "Allow"
        Principal = {
          AWS = var.lambda_role_arn
        }
        Action = [
          "kms:Encrypt",
          "kms:Decrypt",
          "kms:ReEncrypt*",
          "kms:GenerateDataKey*",
          "kms:DescribeKey"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_kms_alias" "payment_key_alias" {
  name          = "alias/payment-encryption-key"
  target_key_id = aws_kms_key.payment_encryption_key.key_id
}

# S3 bucket for payment logs (encrypted)
resource "aws_s3_bucket" "payment_logs" {
  bucket = "ivr-payment-logs-${var.environment}-${var.aws_account_id}"

  tags = {
    Name        = "IVR Payment Logs"
    Environment = var.environment
    PCI         = "true"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "payment_logs_encryption" {
  bucket = aws_s3_bucket.payment_logs.bucket

  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = aws_kms_key.payment_encryption_key.arn
      sse_algorithm     = "aws:kms"
    }
  }
}

# Define bucket policy to enforce encryption and secure access
resource "aws_s3_bucket_policy" "payment_logs_policy" {
  bucket = aws_s3_bucket.payment_logs.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "DenyUnencryptedObjectUploads"
        Effect    = "Deny"
        Principal = "*"
        Action    = "s3:PutObject"
        Resource  = "${aws_s3_bucket.payment_logs.arn}/*"
        Condition = {
          StringNotEquals = {
            "s3:x-amz-server-side-encryption" = "aws:kms"
          }
        }
      },
      {
        Sid       = "DenyUnsecureConnections"
        Effect    = "Deny"
        Principal = "*"
        Action    = "s3:*"
        Resource  = "${aws_s3_bucket.payment_logs.arn}/*"
        Condition = {
          Bool = {
            "aws:SecureTransport" = "false"
          }
        }
      }
    ]
  })
}