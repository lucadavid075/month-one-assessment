#!/bin/bash
# TechCorp Web Server Setup Script
# Installs Apache and shows Instance ID
yum update -y
yum install -y httpd

# Start and enable Apache
systemctl start httpd
systemctl enable httpd

echo "=== Apache Installed and Running ==="

# Create techcorp user with password from Terraform variable
useradd -m -s /bin/bash techcorpweb
echo "techcorpweb:${ssh_web_password}" | chpasswd
passwd -u techcorpweb
usermod -aG wheel techcorpweb

echo "=== User 'techcorpweb' Created ==="

# Allow password authentication for SSH
sed -i 's/^#PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config
sed -i 's/^PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config
systemctl restart sshd

echo "=== SSH Configuration Updated ==="

# Get instance ID (IMDSv2 safe)
TOKEN=$(curl -X PUT "http://169.254.169.254/latest/api/token" \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")

INSTANCE_ID=$(curl -H "X-aws-ec2-metadata-token: $TOKEN" \
  -s http://169.254.169.254/latest/meta-data/instance-id)

AZ=$(curl -s http://169.254.169.254/latest/meta-data/placement/availability-zone)
PRIVATE_IP=$(curl -s http://169.254.169.254/latest/meta-data/local-ipv4)
AMI_ID=$(curl -s http://169.254.169.254/latest/meta-data/ami-id)

echo "Instance ID: $INSTANCE_ID"

echo "=== Retrieved Instance ID, Availability Zones, Pivate ID and AMD ID ==="


# Write the index page
cat > /var/www/html/index.html << HTML
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>TechCorp Web Server</title>
  <style>
    body  { font-family: Arial, sans-serif; background: #f0f4f8; display:flex; justify-content:center; padding:40px; }
    .card { background:#fff; border-radius:10px; box-shadow:0 2px 12px rgba(0,0,0,.1); padding:32px 40px; max-width:520px; width:100%; }
    h1    { color:#1a73e8; margin-bottom:4px; }
    .tag  { display:inline-block; background:#e8f0fe; color:#1a73e8; border-radius:4px; font-size:13px; padding:2px 8px; margin-bottom:16px; }
    table { width:100%; border-collapse:collapse; margin-top:12px; }
    th,td { text-align:left; padding:10px 12px; border-bottom:1px solid #e8eaed; font-size:14px; }
    th    { color:#5f6368; font-weight:500; width:40%; }
    td    { color:#202124; font-weight:600; }
    .foot { margin-top:20px; font-size:12px; color:#9aa0a6; text-align:center; }
  </style>
</head>
<body>
  <div class="card">
    <h1>TechCorp Web Server</h1>
    <span class="tag">David Luke Month 1 Assessment</span>
    <table>
      <tr><th>Instance ID</th><td>$INSTANCE_ID</td></tr>
      <tr><th>Availability Zone</th><td>$AZ</td></tr>
      <tr><th>Private IP</th><td>$PRIVATE_IP</td></tr>
      <tr><th>AMI ID</th><td>$AMI_ID</td></tr>
      <tr><th>Server</th><td>Apache httpd on Amazon Linux 2</td></tr>
    </table>
    <p class="foot">Served via Application Load Balancer &bull; Managed by Terraform</p>
  </div>
</body>
</html>
HTML

echo "=== HTML Page Created ==="

# Set proper permissions
chown -R apache:apache /var/www/html
chmod -R 755 /var/www/html

echo "=== Permissions Set ==="

echo "=== Web Server Setup Completed Successfully ==="
echo "Instance ID: $INSTANCE_ID"