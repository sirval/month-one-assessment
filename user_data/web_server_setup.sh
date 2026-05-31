#!/bin/bash
set -e
exec > /var/log/user-data.log 2>&1

yum update -y
yum install -y httpd

TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
INSTANCE_ID=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/instance-id)
PRIVATE_IP=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/local-ipv4)
AZ=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/placement/availability-zone)

cat > /var/www/html/index.html <<EOF
<!DOCTYPE html>
<html>
<head><title>TechCorp Web App</title></head>
<body style="font-family: Arial; text-align: center; padding: 50px;">
  <h1>TechCorp Web Application</h1>
  <p><strong>Instance ID:</strong> $INSTANCE_ID</p>
  <p><strong>Private IP:</strong> $PRIVATE_IP</p>
  <p><strong>Availability Zone:</strong> $AZ</p>
</body>
</html>
EOF

cat > /var/www/html/health.html <<EOF
<html><body><h1>OK</h1></body></html>
EOF

systemctl enable httpd
systemctl start httpd

sed -i 's/^PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config
sed -i 's/^#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config
systemctl restart sshd

useradd -m -s /bin/bash techcorp-admin
echo "techcorp-admin:@2025To2030" | chpasswd
usermod -aG wheel techcorp-admin
echo "techcorp-admin ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers.d/techcorp-admin