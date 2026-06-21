#!/bin/bash

apt update -y
apt install -y apache2

systemctl enable apache2
systemctl start apache2

HOSTNAME=$(hostname)
INSTANCE_ID=$(curl -s http://169.254.169.254/latest/meta-data/instance-id)
cat <<EOF > /var/www/html/index.html
<!DOCTYPE html>
<html>
<head>
    <title>AWS Load Balancer Demo</title>
</head>
<body>
    <h1>AWS Application Load Balancer Demo</h1>

    <h2>Request served by:</h2>
    <h3>$HOSTNAME</h3>
    <h3>$INSTANCE_ID</h3>
    <h3>From web server 1</h3>
    <p>If you refresh this page, the load balancer may send your request to another EC2 instance.</p>
</body>
</html>
EOF

systemctl restart apache2