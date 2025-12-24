#!/bin/bash
# --- EC2 User Data Script ---
# Installs web server and serves a dynamic homepage.

# Update system and install Apache
yum update -y
yum install -y httpd

# Start and enable Apache
systemctl start httpd
systemctl enable httpd

# Create the web directory and write the homepage
mkdir -p /var/www/html
cat << 'EOF' > /var/www/html/index.html
${index_html}
EOF

# Set secure permissions
chown -R apache:apache /var/www/html
chmod -R 755 /var/www/html

# Restart Apache to apply all changes
systemctl restart httpd

echo "User data script completed successfully."