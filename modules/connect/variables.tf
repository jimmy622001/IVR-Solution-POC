variable "connect_instance_name" {
  description = "Name for the Amazon Connect instance"
  type        = string
  default     = "ivr-payment-system"
}

variable "time_zone" {
  description = "Default timezone for the Connect instance"
  type        = string
  default     = "Europe/London"
}

variable "contact_flow_content" {
  description = "JSON content for the Connect contact flow"
  type        = string
}

variable "provision_phone_number" {
  description = "Whether to provision a phone number"
  type        = bool
  default     = false
}

variable "phone_country_code" {
  description = "Country code for the phone number"
  type        = string
  default     = "GB"
}