#!/bin/bash
set -e

# Install necessary packages
apt-get update
apt-get install -y \
    apt-transport-https \
    ca-certificates \
    curl \
    gnupg \
    lsb-release \
    amazon-cloudwatch-agent \
    awscli \
    unzip \
    jq

# Install the CloudWatch agent
wget https://s3.amazonaws.com/amazoncloudwatch-agent/ubuntu/amd64/latest/amazon-cloudwatch-agent.deb
dpkg -i amazon-cloudwatch-agent.deb
rm amazon-cloudwatch-agent.deb

# Configure the CloudWatch agent
cat > /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json <<EOF
{
  "agent": {
    "metrics_collection_interval": 60,
    "run_as_user": "root"
  },
  "logs": {
    "logs_collected": {
      "files": {
        "collect_list": [
          {
            "file_path": "/var/log/syslog",
            "log_group_name": "/${project_name}/syslog",
            "log_stream_name": "{instance_id}"
          },
          {
            "file_path": "/var/log/ivr/application.log",
            "log_group_name": "/${project_name}/application",
            "log_stream_name": "{instance_id}"
          }
        ]
      }
    }
  },
  "metrics": {
    "namespace": "${project_name}",
    "metrics_collected": {
      "cpu": {
        "resources": [
          "*"
        ],
        "measurement": [
          "cpu_usage_idle",
          "cpu_usage_iowait",
          "cpu_usage_user",
          "cpu_usage_system"
        ],
        "totalcpu": true
      },
      "disk": {
        "resources": [
          "/"
        ],
        "measurement": [
          "used_percent",
          "inodes_free"
        ]
      },
      "diskio": {
        "resources": [
          "*"
        ],
        "measurement": [
          "io_time"
        ]
      },
      "mem": {
        "measurement": [
          "mem_used_percent"
        ]
      },
      "swap": {
        "measurement": [
          "swap_used_percent"
        ]
      }
    }
  }
}
EOF

# Start the CloudWatch agent
systemctl enable amazon-cloudwatch-agent
systemctl start amazon-cloudwatch-agent

# Create directories for application
mkdir -p /opt/ivr-app
mkdir -p /var/log/ivr

# Create a simple environment file to store database connection info
cat > /opt/ivr-app/env.conf <<EOF
DB_HOST=${db_host}
DB_NAME=${db_name}
DB_USER=${db_username}
DB_PASS=${db_password}
EOF

# Secure the environment file
chmod 600 /opt/ivr-app/env.conf

# Create a simple healthcheck file
cat > /opt/ivr-app/healthcheck.sh <<EOF
#!/bin/bash
# Simple health check script
echo "OK" > /var/www/html/health.html
EOF

chmod +x /opt/ivr-app/healthcheck.sh

# For IVR-specific setup (placeholder, as actual implementation depends on specific IVR software)
# This would typically include:
# 1. Download and installation of specific IVR software
# 2. Configuration of SIP/RTP settings
# 3. Setup of voice prompts and IVR flow
# 4. Payment gateway integration
# 5. PCI DSS compliance measures

# Example for a typical IVR application
echo "Setting up IVR application..."

# Install Apache for web interface
apt-get install -y apache2
systemctl enable apache2
systemctl start apache2

cat > /var/www/html/index.html <<EOF
<!DOCTYPE html>
<html>
<head>
    <title>${project_name} IVR System</title>
</head>
<body>
    <h1>${project_name} IVR System</h1>
    <p>This is a placeholder for the IVR management interface.</p>
</body>
</html>
EOF

# Set up cron job for health check
echo "*/5 * * * * /opt/ivr-app/healthcheck.sh" | crontab -

# Signal successful completion
echo "IVR server setup complete!"