#!/bin/bash
# User data script for Prometheus installation

set -e

# Update system
yum update -y

# Install dependencies
yum install -y wget tar

# Create prometheus user
useradd --no-create-home --shell /bin/false prometheus

# Create directories
mkdir -p /etc/prometheus
mkdir -p /var/lib/prometheus

# Download and install Prometheus
cd /tmp
wget https://github.com/prometheus/prometheus/releases/download/v2.48.0/prometheus-2.48.0.linux-amd64.tar.gz
tar -xvf prometheus-2.48.0.linux-amd64.tar.gz
cd prometheus-2.48.0.linux-amd64

# Copy binaries
cp prometheus /usr/local/bin/
cp promtool /usr/local/bin/

# Copy console libraries
cp -r consoles /etc/prometheus
cp -r console_libraries /etc/prometheus

# Set ownership
chown -R prometheus:prometheus /etc/prometheus /var/lib/prometheus
chown prometheus:prometheus /usr/local/bin/prometheus
chown prometheus:prometheus /usr/local/bin/promtool

# Create Prometheus configuration
cat << 'EOF' > /etc/prometheus/prometheus.yml
global:
  scrape_interval: 15s
  evaluation_interval: 15s

scrape_configs:
  - job_name: 'prometheus'
    static_configs:
      - targets: ['localhost:9090']

  - job_name: 'cloudwatch'
    static_configs:
      - targets: ['localhost:9106']

  - job_name: 'node_exporter'
    ec2_sd_configs:
      - region: ${aws_region}
        port: 9100
    relabel_configs:
      - source_labels: [__meta_ec2_tag_Name]
        target_label: instance_name
      - source_labels: [__meta_ec2_instance_id]
        target_label: instance_id
EOF

chown prometheus:prometheus /etc/prometheus/prometheus.yml

# Create systemd service
cat << EOF > /etc/systemd/system/prometheus.service
[Unit]
Description=Prometheus
Wants=network-online.target
After=network-online.target

[Service]
User=prometheus
Group=prometheus
Type=simple
ExecStart=/usr/local/bin/prometheus \
    --config.file=/etc/prometheus/prometheus.yml \
    --storage.tsdb.path=/var/lib/prometheus/ \
    --web.console.templates=/etc/prometheus/consoles \
    --web.console.libraries=/etc/prometheus/console_libraries

[Install]
WantedBy=multi-user.target
EOF

# Install CloudWatch exporter for Prometheus
cd /tmp
wget https://github.com/prometheus/cloudwatch_exporter/releases/download/v0.15.5/cloudwatch_exporter-0.15.5.jar
mkdir -p /opt/cloudwatch_exporter
mv cloudwatch_exporter-0.15.5.jar /opt/cloudwatch_exporter/

# Create CloudWatch exporter config
cat << EOF > /opt/cloudwatch_exporter/config.yml
region: ${aws_region}
metrics:
  - aws_namespace: AWS/Connect
    aws_metric_name: CallsPerInterval
    aws_dimensions:
      - InstanceId
    aws_statistics:
      - Sum
  - aws_namespace: AWS/Lambda
    aws_metric_name: Invocations
    aws_statistics:
      - Sum
  - aws_namespace: AWS/RDS
    aws_metric_name: CPUUtilization
    aws_statistics:
      - Average
EOF

# Install Java for CloudWatch exporter
amazon-linux-extras install java-openjdk11 -y

# Create CloudWatch exporter service
cat << EOF > /etc/systemd/system/cloudwatch-exporter.service
[Unit]
Description=CloudWatch Exporter
After=network.target

[Service]
Type=simple
ExecStart=/usr/bin/java -jar /opt/cloudwatch_exporter/cloudwatch_exporter-0.15.5.jar 9106 /opt/cloudwatch_exporter/config.yml
Restart=always

[Install]
WantedBy=multi-user.target
EOF

# Install Node Exporter
cd /tmp
wget https://github.com/prometheus/node_exporter/releases/download/v1.7.0/node_exporter-1.7.0.linux-amd64.tar.gz
tar -xvf node_exporter-1.7.0.linux-amd64.tar.gz
cp node_exporter-1.7.0.linux-amd64/node_exporter /usr/local/bin/

cat << EOF > /etc/systemd/system/node-exporter.service
[Unit]
Description=Node Exporter
After=network.target

[Service]
Type=simple
ExecStart=/usr/local/bin/node_exporter
Restart=always

[Install]
WantedBy=multi-user.target
EOF

# Start services
systemctl daemon-reload
systemctl enable prometheus
systemctl start prometheus
systemctl enable cloudwatch-exporter
systemctl start cloudwatch-exporter
systemctl enable node-exporter
systemctl start node-exporter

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
            "file_path": "/var/log/messages",
            "log_group_name": "/aws/observability/${project_name}/prometheus",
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