variable "bot_name" {
  description = "Name of the Amazon Lex bot"
  type        = string
  default     = "PaymentIVRBot"
}

variable "bot_locale" {
  description = "Locale for the Lex bot"
  type        = string
  default     = "en_US"
}