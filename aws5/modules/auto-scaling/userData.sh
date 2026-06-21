#!/bin/bash

apt-get update -y
apt-get install apache2 -y

TOKEN=$(curl -X PUT "http://169.254.169.254/latest/api/token" \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 21600" -s)

INSTANCE_ID=$(curl -H "X-aws-ec2-metadata-token: $TOKEN" -s \
  http://169.254.169.254/latest/meta-data/instance-id)

# Root page
echo "<h1>Instance ID: $INSTANCE_ID</h1>" > /var/www/html/index.html

# API page
mkdir -p /var/www/html/api

cat > /var/www/html/api/index.html <<EOF
<!DOCTYPE html>
<html>
<body>
    <h1>Backend Server</h1>
    <h2>Instance ID: $INSTANCE_ID</h2>
</body>
</html>
EOF

systemctl enable apache2
systemctl start apache2
