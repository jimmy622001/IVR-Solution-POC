resource "aws_iam_role" "lambda_role" {
  name = "ivr-payment-lambda-role"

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

resource "aws_iam_policy" "lambda_policy" {
  name        = "ivr-payment-lambda-policy"
  description = "Policy for IVR payment Lambda functions"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ],
        Resource = "arn:aws:logs:*:*:*",
        Effect   = "Allow"
      },
      {
        Action = [
          "connect:*"
        ],
        Resource = var.connect_instance_arn,
        Effect   = "Allow"
      },
      {
        Action = [
          "lex:*"
        ],
        Resource = var.lex_bot_arn,
        Effect   = "Allow"
      },
      {
        Action = [
          "secretsmanager:GetSecretValue"
        ],
        Resource = aws_secretsmanager_secret.payment_secrets.arn,
        Effect   = "Allow"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_policy_attachment" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = aws_iam_policy.lambda_policy.arn
}

# Create payment processing Lambda function
resource "aws_lambda_function" "process_payment" {
  function_name = "ivr-process-payment"
  role          = aws_iam_role.lambda_role.arn
  handler       = "index.handler"
  runtime       = "nodejs18.x"
  timeout       = 30

  filename         = var.lambda_zip_path == "" ? data.archive_file.dummy_lambda_zip[0].output_path : var.lambda_zip_path
  source_code_hash = var.lambda_zip_path == "" ? data.archive_file.dummy_lambda_zip[0].output_base64sha256 : filebase64sha256(var.lambda_zip_path)

  environment {
    variables = {
      PAYMENT_GATEWAY_URL = var.payment_gateway_url
      SECRETS_ARN         = aws_secretsmanager_secret.payment_secrets.arn
    }
  }
}

# Create Lambda for IVR verification
resource "aws_lambda_function" "verify_caller" {
  function_name = "ivr-verify-caller"
  role          = aws_iam_role.lambda_role.arn
  handler       = "index.handler"
  runtime       = "nodejs18.x"
  timeout       = 30

  filename         = var.lambda_zip_path == "" ? data.archive_file.dummy_lambda_zip[0].output_path : var.lambda_zip_path
  source_code_hash = var.lambda_zip_path == "" ? data.archive_file.dummy_lambda_zip[0].output_base64sha256 : filebase64sha256(var.lambda_zip_path)

  environment {
    variables = {
      DB_SECRET_ARN = aws_secretsmanager_secret.db_secrets.arn
    }
  }
}

# Create secrets for payment processing
resource "aws_secretsmanager_secret" "payment_secrets" {
  name        = "ivr-payment-gateway-secrets"
  description = "Credentials and keys for payment gateway integration"
}

resource "aws_secretsmanager_secret_version" "payment_secrets_version" {
  secret_id = aws_secretsmanager_secret.payment_secrets.id
  secret_string = jsonencode({
    apiKey      = "dummy-key-replace-in-console"
    apiEndpoint = var.payment_gateway_url
    merchantId  = "dummy-merchant-id-replace-in-console"
  })
}

# Create secrets for database access
resource "aws_secretsmanager_secret" "db_secrets" {
  name        = "ivr-database-secrets"
  description = "Database credentials for IVR application"
}

resource "aws_secretsmanager_secret_version" "db_secrets_version" {
  secret_id = aws_secretsmanager_secret.db_secrets.id
  secret_string = jsonencode({
    username = var.db_username
    password = "dummy-password-replace-in-console"
    host     = var.db_host
    port     = var.db_port
    dbname   = var.db_name
  })
}

# Create dummy zip for Lambda if no file provided
data "archive_file" "dummy_lambda_zip" {
  count = var.lambda_zip_path == "" ? 1 : 0

  type        = "zip"
  output_path = "${path.module}/lambda_function_payload.zip"

  source {
    content  = <<EOF
exports.handler = async (event) => {
  console.log('Event:', JSON.stringify(event));
  return {
    statusCode: 200,
    body: JSON.stringify('Replace with actual implementation'),
  };
};
EOF
    filename = "index.js"
  }
}