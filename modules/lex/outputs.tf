output "bot_id" {
  description = "ID of the Amazon Lex bot"
  value       = aws_lexv2models_bot.ivr_bot.id
}