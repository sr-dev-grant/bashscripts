#!/bin/bash

# Configuration - CHANGE THESE
NEW_USER="USER"
# If you leave this empty, the script will prompt you for a password
NEW_PASS='REDACTED'

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
  echo "Please run as root (or using sudo)"
  exit
fi

# 1. Update system
echo "Updating package lists..."
apt update -y

# 2. Install sudo if not present
echo "Ensuring sudo is installed..."
apt install sudo -y

# 3. Create the new user
echo "Creating user: $NEW_USER"
useradd -m -s /bin/bash "$NEW_USER"

# 4. Set the password
if [ -z "$NEW_PASS" ]; then
    echo "Setting password for $NEW_USER..."
    passwd "$NEW_USER"
else
    echo "$NEW_USER:$NEW_PASS" | chpasswd
fi

# 5. Add to sudo group
echo "Granting sudo privileges..."
usermod -aG sudo "$NEW_USER"

# 6. Lockdown Root
echo "Locking root password..."
passwd -l root

# 7. Secure SSH Configuration
# Disables root login via SSH (the most common attack vector)
echo "Configuring SSH..."
sed -i 's/^#PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config
sed -i 's/^PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config

# Restart SSH to apply changes
systemctl restart ssh

echo "-------------------------------------------------------"
echo "Setup Complete!"
echo "User '$NEW_USER' created and added to sudoers."
echo "Root password locked and SSH root login disabled."
echo "CRITICAL: Test your login in a NEW terminal before closing this one!"
echo "-------------------------------------------------------"
