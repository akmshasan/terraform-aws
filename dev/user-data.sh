#!/bin/bash
set -e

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

# Get instance information
INSTANCE_ID=$(get_metadata "instance-id")
AZ=$(get_metadata "placement/availability-zone")
REGION=$(get_metadata "placement/region")

# Extract AZ suffix (e.g., us-west-2a -> 2a, us-west-2b -> 2b)
AZ_SUFFIX=$(echo "$AZ" | grep -o '[0-9][a-z]$')

# Tag the instance with AZ-specific name
if [ -n "$INSTANCE_ID" ] && [ -n "$REGION" ] && [ -n "$AZ_SUFFIX" ]; then
  aws ec2 create-tags \
    --region "$REGION" \
    --resources "$INSTANCE_ID" \
    --tags "Key=Name,Value=bastion-$AZ_SUFFIX" \
    2>&1 | logger -t user-data
fi

# Determine default user based on OS
if [ -d "/home/ubuntu" ]; then
  DEFAULT_USER="ubuntu"
elif [ -d "/home/admin" ]; then
  DEFAULT_USER="admin"
else
  DEFAULT_USER="ec2-user"
fi

# Configure SSH authorized keys
%{ for key in authorized_keys ~}
echo "${key}" >> /home/$DEFAULT_USER/.ssh/authorized_keys
%{ endfor ~}

# Set proper permissions
chmod 600 /home/$DEFAULT_USER/.ssh/authorized_keys
chown $DEFAULT_USER:$DEFAULT_USER /home/$DEFAULT_USER/.ssh/authorized_keys
