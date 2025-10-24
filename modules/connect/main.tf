resource "aws_connect_instance" "ivr_instance" {
  identity_management_type = "CONNECT_MANAGED"
  inbound_calls_enabled    = true
  outbound_calls_enabled   = true
  instance_alias           = var.connect_instance_name
}

resource "aws_connect_hours_of_operation" "business_hours" {
  instance_id = aws_connect_instance.ivr_instance.id
  name        = "Business Hours"
  time_zone   = var.time_zone

  config {
    day = "MONDAY"

    end_time {
      hours   = 17
      minutes = 0
    }

    start_time {
      hours   = 9
      minutes = 0
    }
  }

  # Add other days as needed
}

resource "aws_connect_contact_flow" "ivr_main_flow" {
  instance_id = aws_connect_instance.ivr_instance.id
  name        = "IVR Payment Main Flow"
  description = "Main contact flow for IVR payment solution"
  type        = "CONTACT_FLOW"
  content     = var.contact_flow_content
}

resource "aws_connect_phone_number" "ivr_phone" {
  count        = var.provision_phone_number ? 1 : 0
  target_arn   = aws_connect_instance.ivr_instance.arn
  country_code = var.phone_country_code
  type         = "DID"
  description  = "Main IVR Payment System Phone Number"
}