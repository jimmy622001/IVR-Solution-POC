# Create IAM role for Polly access
resource "aws_iam_role" "polly_role" {
  name = "polly-tts-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

# Attach policy for Polly access
resource "aws_iam_role_policy" "polly_policy" {
  name = "polly-tts-policy"
  role = aws_iam_role.polly_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "polly:SynthesizeSpeech",
          "polly:DescribeVoices"
        ],
        Effect   = "Allow",
        Resource = "*"
      },
      {
        Action = [
          "s3:PutObject",
          "s3:GetObject",
          "s3:ListBucket"
        ],
        Effect = "Allow",
        Resource = [
          "${var.tts_output_bucket_arn}",
          "${var.tts_output_bucket_arn}/*"
        ]
      }
    ]
  })
}

# Create an S3 bucket for storing TTS outputs if enabled
resource "aws_s3_bucket" "tts_outputs" {
  count = var.create_tts_bucket ? 1 : 0

  bucket = var.tts_bucket_name

  tags = {
    Name        = "Polly TTS Output Bucket"
    Environment = var.environment
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "tts_bucket_encryption" {
  count = var.create_tts_bucket ? 1 : 0

  bucket = aws_s3_bucket.tts_outputs[0].id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}