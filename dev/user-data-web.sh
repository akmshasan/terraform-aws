#!/bin/bash
# Web Server User Data Script
# Sets up SSH access and installs/configures web server

set -e

# Detect the default user based on the distribution
if [ -d "/home/ubuntu" ]; then
    DEFAULT_USER="ubuntu"
elif [ -d "/home/admin" ]; then
    DEFAULT_USER="admin"
else
    DEFAULT_USER="ec2-user"
fi

# Configure SSH keys for the default user
mkdir -p /home/$DEFAULT_USER/.ssh
cat > /home/$DEFAULT_USER/.ssh/authorized_keys <<'EOF'
${authorized_keys}
EOF

chmod 700 /home/$DEFAULT_USER/.ssh
chmod 600 /home/$DEFAULT_USER/.ssh/authorized_keys
chown -R $DEFAULT_USER:$DEFAULT_USER /home/$DEFAULT_USER/.ssh

# Update system
yum update -y

# Install and configure web server
yum install -y httpd

# Create a simple health check endpoint
cat > /var/www/html/health <<'EOF'
OK
EOF

# Create a sample index page
cat > /var/www/html/index.html <<'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>Web Server</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            max-width: 800px;
            margin: 50px auto;
            padding: 20px;
        }
        .info {
            background: #f0f0f0;
            padding: 15px;
            border-radius: 5px;
            margin: 10px 0;
        }
    </style>
</head>
<body>
    <h1>Web Server Running</h1>
    <div class="info">
        <p><strong>Hostname:</strong> <span id="hostname"></span></p>
        <p><strong>Instance ID:</strong> <span id="instance-id"></span></p>
        <p><strong>Availability Zone:</strong> <span id="az"></span></p>
    </div>
    <script>
        // Fetch instance metadata
        fetch('/instance-info.json')
            .then(response => response.json())
            .then(data => {
                document.getElementById('hostname').textContent = data.hostname;
                document.getElementById('instance-id').textContent = data.instanceId;
                document.getElementById('az').textContent = data.availabilityZone;
            });
    </script>
</body>
</html>
EOF

# Create API endpoint to expose instance metadata
cat > /var/www/html/instance-info.json <<'EOF'
{
    "hostname": "loading...",
    "instanceId": "loading...",
    "availabilityZone": "loading..."
}
EOF

# Script to update instance metadata
cat > /usr/local/bin/update-instance-info.sh <<'SCRIPT'
#!/bin/bash

# Get instance metadata with retries
get_metadata() {
  local path=$1
  local retries=5
  local count=0
  
  while [ $count -lt $retries ]; do
    TOKEN=$(curl -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 21600" 2>/dev/null || echo "")
    if [ -n "$TOKEN" ]; then
      RESULT=$(curl -H "X-aws-ec2-metadata-token: $TOKEN" "http://169.254.169.254/latest/meta-data/$path" 2>/dev/null || echo "")
      if [ -n "$RESULT" ]; then
        echo "$RESULT"
        return 0
      fi
    fi
    count=$((count + 1))
    sleep 2
  done
  return 1
}

INSTANCE_ID=$(get_metadata "instance-id")
AZ=$(get_metadata "placement/availability-zone")
HOSTNAME=$(hostname)

cat > /var/www/html/instance-info.json <<EOF
{
    "hostname": "$HOSTNAME",
    "instanceId": "$INSTANCE_ID",
    "availabilityZone": "$AZ"
}
EOF
SCRIPT

chmod +x /usr/local/bin/update-instance-info.sh

# Run the script to populate instance info
/usr/local/bin/update-instance-info.sh

# Create systemd service to update metadata on boot
cat > /etc/systemd/system/update-instance-info.service <<'SERVICE'
[Unit]
Description=Update instance metadata
After=network.target

[Service]
Type=oneshot
ExecStart=/usr/local/bin/update-instance-info.sh
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
SERVICE

systemctl enable update-instance-info.service

# Start and enable httpd
systemctl start httpd
systemctl enable httpd

# Configure firewall if running
if systemctl is-active --quiet firewalld; then
    firewall-cmd --permanent --add-service=http
    firewall-cmd --reload
fi

echo "Web server setup completed"
