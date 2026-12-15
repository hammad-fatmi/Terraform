#!/bin/bash
# Runs once when the server first boots
dnf install -y nginx
echo "Hello from $(hostname)" > /usr/share/nginx/html/index.html
systemctl enable --now nginx
