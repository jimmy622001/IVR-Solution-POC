#!/bin/bash
# User data script for Grafana installation

set -e

# Update system
yum update -y

# Add Grafana repository
cat << EOF > /etc/yum.repos.d/grafana.repo
[grafana]
name=grafana
baseurl=https://rpm.grafana.com
repo_gpgcheck=1
enabled=1
gpgcheck=1
gpgkey=https://rpm.grafana.com/gpg.key
sslverify=1
sslcacert=/etc/pki/tls/certs/ca-bundle.crt
EOF

# Install Grafana
yum install -y grafana

# Configure Grafana
cat << EOF > /etc/grafana/grafana.ini
[server]
http_port = 3000
domain = localhost

[security]
admin_user = admin
admin_password = ${admin_password}

[auth.anonymous]
enabled = false

[dashboards]
default_home_dashboard_path = /var/lib/grafana/dashboards/ivr-overview.json
EOF

# Create datasource configuration for Prometheus
mkdir -p /etc/grafana/provisioning/datasources
cat << EOF > /etc/grafana/provisioning/datasources/prometheus.yml
apiVersion: 1

datasources:
  - name: Prometheus
    type: prometheus
    access: proxy
    url: ${prometheus_url}
    isDefault: true
    editable: true
  - name: CloudWatch
    type: cloudwatch
    jsonData:
      authType: default
      defaultRegion: ${aws_region}
EOF

# Create dashboard provisioning configuration
mkdir -p /etc/grafana/provisioning/dashboards
cat << EOF > /etc/grafana/provisioning/dashboards/dashboards.yml
apiVersion: 1

providers:
  - name: 'IVR Dashboards'
    orgId: 1
    folder: 'IVR Solution'
    type: file
    disableDeletion: false
    updateIntervalSeconds: 10
    allowUiUpdates: true
    options:
      path: /var/lib/grafana/dashboards
EOF

# Create dashboards directory
mkdir -p /var/lib/grafana/dashboards

# Create IVR overview dashboard
cat << 'DASH_EOF' > /var/lib/grafana/dashboards/ivr-overview.json
{
  "dashboard": {
    "title": "IVR Solution Overview",
    "tags": ["ivr", "connect", "lex"],
    "timezone": "browser",
    "panels": [
      {
        "title": "Amazon Connect - Calls Per Interval",
        "type": "graph",
        "gridPos": {"x": 0, "y": 0, "w": 12, "h": 8},
        "targets": [
          {
            "expr": "aws_connect_calls_per_interval_sum",
            "legendFormat": "Calls"
          }
        ]
      },
      {
        "title": "Lambda Invocations",
        "type": "graph",
        "gridPos": {"x": 12, "y": 0, "w": 12, "h": 8},
        "targets": [
          {
            "expr": "aws_lambda_invocations_sum",
            "legendFormat": "{{function_name}}"
          }
        ]
      },
      {
        "title": "RDS CPU Utilization",
        "type": "graph",
        "gridPos": {"x": 0, "y": 8, "w": 12, "h": 8},
        "targets": [
          {
            "expr": "aws_rds_cpuutilization_average",
            "legendFormat": "CPU %"
          }
        ]
      },
      {
        "title": "EC2 Instance Health",
        "type": "stat",
        "gridPos": {"x": 12, "y": 8, "w": 12, "h": 8},
        "targets": [
          {
            "expr": "up{job='node_exporter'}",
            "legendFormat": "{{instance_name}}"
          }
        ]
      }
    ]
  }
}
DASH_EOF

# Set permissions
chown -R grafana:grafana /etc/grafana
chown -R grafana:grafana /var/lib/grafana

# Install CloudWatch agent for logs
wget https://s3.amazonaws.com/amazoncloudwatch-agent/amazon_linux/amd64/latest/amazon-cloudwatch-agent.rpm
rpm -U ./amazon-cloudwatch-agent.rpm

# Configure CloudWatch agent
cat << EOF > /opt/aws/amazon-cloudwatch-agent/etc/config.json
{
  "logs": {
    "logs_collected": {
      "files": {
        "collect_list": [
          {
            "file_path": "/var/log/grafana/grafana.log",
            "log_group_name": "/aws/observability/${project_name}/grafana",
            "log_stream_name": "{instance_id}"
          }
        ]
      }
    }
  }
}
EOF

/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
    -a fetch-config \
    -m ec2 \
    -s \
    -c file:/opt/aws/amazon-cloudwatch-agent/etc/config.json

# Start Grafana
systemctl daemon-reload
systemctl enable grafana-server
systemctl start grafana-server