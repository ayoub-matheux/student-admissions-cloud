#!/bin/bash
set -Eeuo pipefail

LOG_FILE="/var/log/student-app-install.log"
exec > >(tee -a "$LOG_FILE") 2>&1

trap 'echo "ERREUR ligne $LINENO : code $?"' ERR

echo "===== STUDENT APP DEPLOYMENT START ====="

# 1. Update package repositories with retries
for attempt in {1..5}; do
    if apt-get update; then
        break
    fi

    if [ "$attempt" -eq 5 ]; then
        echo "ERROR: apt-get update failed after 5 attempts"
        exit 1
    fi

    echo "APT update failed. Retry in 15 seconds..."
    sleep 15
done

# 2. Install dependencies
DEBIAN_FRONTEND=noninteractive apt-get install -y \
    nodejs npm unzip wget mysql-server

# 3. Download application
cd /home/ubuntu

wget -O code.zip \
"https://aws-tc-largeobjects.s3.us-west-2.amazonaws.com/CUR-TF-200-ACCAP1-1-91571/1-lab-capstone-project-1/code.zip"

# 4. Extract application
unzip -o code.zip -x "resources/codebase_partner/node_modules/*"

APP_DIR="/home/ubuntu/resources/codebase_partner"

# 5. Install Node.js dependencies
cd "$APP_DIR"
npm install aws aws-sdk

# 6. Configure MySQL
systemctl enable mysql
systemctl start mysql

mysql -u root <<'SQL'
CREATE USER IF NOT EXISTS 'nodeapp'@'localhost'
IDENTIFIED WITH mysql_native_password BY 'student12';

ALTER USER 'nodeapp'@'localhost'
IDENTIFIED WITH mysql_native_password BY 'student12';

CREATE DATABASE IF NOT EXISTS STUDENTS;

GRANT ALL PRIVILEGES ON STUDENTS.* TO 'nodeapp'@'localhost';

USE STUDENTS;

CREATE TABLE IF NOT EXISTS students (
    id INT NOT NULL AUTO_INCREMENT,
    name VARCHAR(255) NOT NULL,
    address VARCHAR(255) NOT NULL,
    city VARCHAR(255) NOT NULL,
    state VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL,
    phone VARCHAR(100) NOT NULL,
    PRIMARY KEY (id)
);
SQL

# 7. Set application ownership
chown -R ubuntu:ubuntu /home/ubuntu/resources

# 8. Create systemd service
cat > /etc/systemd/system/student-app.service <<'EOF'
[Unit]
Description=Student Admissions Node.js Application
After=network.target mysql.service
Requires=mysql.service

[Service]
Type=simple
User=ubuntu
Group=ubuntu
WorkingDirectory=/home/ubuntu/resources/codebase_partner

Environment=APP_DB_HOST=127.0.0.1
Environment=APP_DB_USER=nodeapp
Environment=APP_DB_PASSWORD=student12
Environment=APP_DB_NAME=STUDENTS
Environment=APP_PORT=80

AmbientCapabilities=CAP_NET_BIND_SERVICE
CapabilityBoundingSet=CAP_NET_BIND_SERVICE

ExecStart=/usr/bin/npm start

Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

# 9. Enable and start application
systemctl daemon-reload
systemctl enable student-app
systemctl start student-app

echo "===== STUDENT APP DEPLOYMENT COMPLETED ====="
