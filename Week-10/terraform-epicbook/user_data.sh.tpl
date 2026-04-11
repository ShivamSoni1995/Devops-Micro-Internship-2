#!/bin/bash
set -euxo pipefail
export DEBIAN_FRONTEND=noninteractive

apt update
apt upgrade -y
apt install nodejs npm git nginx mysql-client -y
systemctl enable nginx
systemctl start nginx

if [ ! -d /home/ubuntu/theepicbook ]; then
  sudo -u ubuntu git clone ${app_repo_url} /home/ubuntu/theepicbook
fi

chown -R ubuntu:ubuntu /home/ubuntu/theepicbook || true
cat >/home/ubuntu/EPICBOOK_NEXT_STEPS.txt <<'EOF'
EpicBook bootstrap is complete.

Suggested next steps:
1. cd /home/ubuntu/theepicbook
2. npm install
3. Update the application database config with the RDS endpoint and credentials from Terraform outputs
4. Import the SQL schema and seed files using mysql-client from this EC2 instance
5. Start the Node app and configure Nginx as a reverse proxy to localhost:8080
EOF
chown ubuntu:ubuntu /home/ubuntu/EPICBOOK_NEXT_STEPS.txt