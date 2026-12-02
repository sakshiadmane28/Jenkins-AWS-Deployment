#!/bin/bash
# This script sets up a fresh Ubuntu EC2 server with:
#   - Nginx   (the web server that shows the website)
#   - Java    (Jenkins needs it)
#   - Jenkins (the CI/CD tool)
# Paste it into "User data" when launching the EC2 server. It runs automatically as root.

# Stop the script if any command fails
set -e

# 1. Add 1 GB of swap memory, so Jenkins does not run out of memory on a small server
fallocate -l 1G /swapfile
chmod 600 /swapfile
mkswap /swapfile
swapon /swapfile
echo '/swapfile none swap sw 0 0' >> /etc/fstab

# 2. Install Nginx, Java 21, Git and wget
apt-get update -y
apt-get install -y nginx fontconfig openjdk-21-jre git wget curl

# 3. Install Jenkins (official steps from jenkins.io)
mkdir -p /etc/apt/keyrings
wget -O /etc/apt/keyrings/jenkins-keyring.asc https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key
echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" > /etc/apt/sources.list.d/jenkins.list
apt-get update -y
apt-get install -y jenkins

# 4. Let Jenkins write into the website folder
chown -R jenkins:jenkins /var/www/html

# 5. Start Nginx and Jenkins, and start them again after every reboot
systemctl enable --now nginx
systemctl enable --now jenkins

echo "Setup finished!"
