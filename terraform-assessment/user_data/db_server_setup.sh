#!/bin/bash

# TechCorp Database Server Setup Script
# Installs PostgreSQL and configures for access

echo "Starting PostgreSQL setup on $(hostname -f)..."

# Update system
yum update -y

# Create techcorp database user with password from Terraform variable
useradd -m -s /bin/bash techcorpdb
echo "techcorpdb:${ssh_db_password}" | chpasswd
usermod -aG wheel techcorpdb


# Allow password authentication for SSH
sed -i 's/^#PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config
sed -i 's/^PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config
systemctl restart sshd

echo "=== SSH Configuration Updated ==="

# Install PostgreSQL (using Amazon Linux 2 recommended method)
amazon-linux-extras install -y postgresql14
yum install -y postgresql-server postgresql-contrib

# Initialize database
postgresql-setup initdb

# Configure PostgreSQL to accept connections from VPC
sed -i "s/#listen_addresses = 'localhost'/listen_addresses = '*'/" /var/lib/pgsql/data/postgresql.conf

# Allow password authentication from the entire VPC
cat >> /var/lib/pgsql/data/pg_hba.conf << EOF

# Allow connections from VPC (10.0.0.0/16) with password
host    all             all             10.0.0.0/16             md5
EOF

# Start and enable PostgreSQL
systemctl enable postgresql
systemctl start postgresql

# Wait a moment for service to start
sleep 4

# Set password for postgres user using variable from Terraform
sudo -u postgres psql << SQL
ALTER USER postgres WITH PASSWORD '${ssh_db_password}';
CREATE DATABASE techcorp_db;
SQL

echo "=== PostgreSQL Setup Completed Successfully ==="
echo "Database Name: techcorp_db"
echo "Username     : postgres"
echo "Password     : ${ssh_db_password}"
echo "Port         : 5432"