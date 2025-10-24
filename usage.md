# IVR Solution - Usage Guide

Complete step-by-step instructions for deploying and managing the IVR Payment Solution.

## Table of Contents
1. [Prerequisites](#prerequisites)
2. [Initial Setup](#initial-setup)
3. [Configuration](#configuration)
4. [Deployment](#deployment)
5. [Post-Deployment Setup](#post-deployment-setup)
6. [Accessing Services](#accessing-services)
7. [Monitoring](#monitoring)
8. [Troubleshooting](#troubleshooting)

## Prerequisites

### Required Tools
- Terraform 0.14+
- AWS CLI v2
- SSH key pair

### AWS Account Requirements
- Administrative access
- Bedrock model access (request in AWS Console)
- Sufficient service limits

## Initial Setup

bash
# Configure AWS CLI
aws configure
# Verify credentials
aws sts get-caller-identity```

## Configuration

1. Copy and edit variables:
```

bash cp terraform.tfvars.example terraform.tfvars vim terraform.tfvars``` 

2. Key configurations to set:
   - `project_name`
   - `aws_region`
   - `grafana_admin_password` (CHANGE THIS!)
   - `allowed_ip_cidr_blocks`

## Deployment
```

bash
Initialize Terraform
terraform init
Review planned changes
terraform plan
Apply configuration
terraform apply```

Deployment takes approximately 20-30 minutes.

## Post-Deployment Setup

### 1. Amazon Connect
- Access Connect console
- Configure contact flows
- Set up queues and routing profiles
- Claim phone number

### 2. Amazon Lex + Bedrock
- Enable Bedrock integration in Lex console
- Select foundation model (e.g., Claude 3 Sonnet)
- Configure intents and sample utterances
- Build and test bot

### 3. Grafana Dashboard
Access URL from terraform output:
```

bash terraform output grafana_url``` 
- Username: `admin`
- Password: (from terraform.tfvars)

### 4. Prometheus
Accessible via SSH tunnel or internal network.

## Accessing Services

### Grafana
```

bash
Get URL
terraform output grafana_url
Access in browser
open $(terraform output -raw grafana_url)```

### Amazon Connect
- AWS Console > Amazon Connect
- Click instance access URL

## Monitoring

Pre-built dashboards include:
- IVR Solution Overview
- Amazon Connect Metrics
- Lambda Performance
- RDS Monitoring
- EC2 Instance Health

## Troubleshooting

### Bedrock Access Denied
1. Navigate to AWS Bedrock console
2. Request model access
3. Wait for approval

### Grafana Not Accessible
```

bash
Check ALB health
aws elbv2 describe-target-health --target-group-arn
Check ASG instances
aws autoscaling describe-auto-scaling-groups``` 

### Terraform Errors
```bash
# Re-initialize
terraform init -upgrade

# Refresh state
terraform refresh
```
```

Maintenance
Regular Tasks
Daily: Check Grafana dashboards
Weekly: Review CloudWatch alarms
Monthly: Apply security patches
Updates``` bash
# Update infrastructure
git pull
terraform plan
terraform apply
```

Support
For issues or questions, please open an issue in the project repository.```

---

## Summary - Everything You Need to Verify:

✅ **Module Files Created:**
- `modules/bedrock/main.tf`
- `modules/bedrock/variables.tf`
- `modules/bedrock/outputs.tf`
- `modules/observability/main.tf`
- `modules/observability/variables.tf`
- `modules/observability/outputs.tf`
- `modules/observability/user-data-prometheus.sh`
- `modules/observability/user-data-grafana.sh`

✅ **Root Files to Update:**
- `main.tf` - Add bedrock and observability modules
- `variables.tf` - Add new variables for Grafana/Prometheus
- `outputs.tf` - Add outputs for new modules
- `terraform.tfvars` - Add configuration values
- `modules/monitoring/outputs.tf` - Add SNS topic output
- `README.md` - Update overview
- `USAGE.md` - Create new usage guide

After making these updates, run:
```bash
terraform init
terraform validate
terraform plan
```

This will confirm everything is properly configured! Let me know if you see any errors.
```
