resource "aws_lexv2models_bot" "ivr_bot" {
  name = var.bot_name

  data_privacy {
    child_directed = false
  }

  idle_session_ttl_in_seconds = 300

  role_arn = aws_iam_role.lex_role.arn
}

resource "aws_iam_role" "lex_role" {
  name = "${var.bot_name}-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lexv2.amazonaws.com"
        }
      }
    ]
  })
}

# Bot Locale
resource "aws_lexv2models_bot_locale" "en" {
  bot_id      = aws_lexv2models_bot.ivr_bot.id
  bot_version = "DRAFT"
  locale_id   = var.bot_locale

  n_lu_intent_confidence_threshold = 0.40

  voice_settings {
    voice_id = "Joanna"
  }
}

# Intent for payment processing
resource "aws_lexv2models_intent" "payment_intent" {
  bot_id      = aws_lexv2models_bot.ivr_bot.id
  bot_version = "DRAFT"
  locale_id   = aws_lexv2models_bot_locale.en.locale_id
  name        = "ProcessPayment"
  description = "Process a payment through the IVR system"

  sample_utterance {
    utterance = "I want to make a payment"
  }

  sample_utterance {
    utterance = "Process my payment"
  }

  sample_utterance {
    utterance = "Pay my bill"
  }

  sample_utterance {
    utterance = "I need to pay"
  }

  fulfillment_code_hook {
    enabled = true
  }
}