# IVR Payment Solution - AWS Infrastructure

This project provides the AWS infrastructure for a secure IVR (Interactive Voice Response) payment solution using Terraform. It combines modern cloud services with support for legacy application components, enhanced with AI capabilities via AWS Bedrock and comprehensive monitoring through Prometheus and Grafana.

## Solution Overview

This infrastructure supports an IVR payment system with the following key components:

### Core IVR Services
1. **Amazon Connect** - Cloud-based contact center service handling voice interactions
2. **Amazon Lex** - Conversational AI service with AWS Bedrock integration for enhanced natural language understanding
3. **Amazon Polly** - Text-to-Speech service for generating lifelike speech
4. **AWS Lambda** - Serverless functions for backend business logic and payment processing
5. **AWS Bedrock** - Foundation models for advanced AI capabilities in Lex conversational flows

### Infrastructure Components
6. **EC2 with Auto Scaling** - Hosting for legacy IVR application components
7. **RDS** - Dedicated database in its own subnet for secure data storage
8. **Application Load Balancer** - Traffic distribution and high availability
9. **VPC** - Isolated network environment with public, private, and database subnets

### Observability Stack
10. **Prometheus** - Metrics collection and monitoring from AWS services and EC2 instances
11. **Grafana** - Visualization dashboards for system metrics and KPIs
12. **CloudWatch** - Native AWS monitoring and log aggregation

### Security & Payment
13. **Payment Integration** - PCI DSS focused infrastructure for secure payment processing
14. **IAM Roles & Policies** - Least privilege access control
15. **Encryption** - At-rest and in-transit encryption for sensitive data

## Key Features

### IVR Capabilities
- **Intelligent Call Routing**: Direct callers to appropriate services using Amazon Connect
- **AI-Enhanced Conversations**: AWS Bedrock provides advanced language understanding to Lex
- **Natural Language Processing**: Understand customer intent with Amazon Lex
- **Dynamic Voice Responses**: Generate natural speech with Amazon Polly
- **Secure Payment Collection**: PCI DSS compliant payment processing

### Technical Features
- **High Availability**: Multi-AZ deployment across availability zones
- **Auto Scaling**: Dynamic scaling for EC2 instances based on call volume
- **Security**: Dedicated VPC, security groups, and encryption
- **Comprehensive Monitoring**: Prometheus + Grafana + CloudWatch for full observability
- **PCI DSS Considerations**: Encrypted data storage, secure transit, and access controls

### Observability Features
- **Real-time Metrics**: Monitor Connect calls, Lambda invocations, RDS performance
- **Custom Dashboards**: Pre-built Grafana dashboards for IVR KPIs
- **CloudWatch Integration**: Prometheus CloudWatch exporter for seamless metric collection
- **Alerting**: Automated notifications for system anomalies
- **Log Aggregation**: Centralized logging for troubleshooting

## Prerequisites

1. AWS account with appropriate permissions
2. Terraform 0.14+ installed
3. AWS CLI configured with credentials
4. SSH key pair for EC2 access
5. Basic understanding of AWS services

## Quick Start

See [USAGE.md](USAGE.md) for detailed setup and configuration instructions.

## Module Structure

### Core AWS Services
- **vpc** - Network foundation with public, private, and database subnets
- **security** - Security groups and network access controls
- **connect** - Amazon Connect instance and contact flows
- **lex** - Amazon Lex bots and intents
- **polly** - Polly IAM roles and S3 storage for audio
- **bedrock** - AWS Bedrock integration for Lex AI capabilities
- **lambda** - Serverless functions for payment and verification

### Infrastructure
- **compute** - Auto Scaling Groups for EC2 instances
- **loadbalancer** - Application Load Balancer configuration
- **database** - RDS database in dedicated subnets
- **storage** - S3 buckets for recordings and assets

### Observability
- **monitoring** - CloudWatch dashboards and alarms
- **observability** - Prometheus and Grafana deployment

### Security & Payment
- **payment** - PCI DSS focused payment infrastructure

## Technology Stack

- **Infrastructure as Code**: Terraform
- **Cloud Provider**: AWS
- **IVR Services**: Amazon Connect, Lex, Polly
- **AI/ML**: AWS Bedrock foundation models
- **Compute**: EC2, Lambda
- **Database**: RDS
- **Storage**: S3
- **Monitoring**: Prometheus, Grafana, CloudWatch
- **Security**: IAM, KMS, Secrets Manager, Security Groups

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## Support

For issues, questions, or contributions, please open an issue in the project repository.