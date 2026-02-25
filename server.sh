#!/bin/bash
# server.sh - Script for the server side (TVPC machine)

# Update package list
sudo apt update

# Install Tor, OpenSSH server, and UFW
sudo apt install -y tor openssh-server ufw

# Configure SSH to listen only on localhost
sudo sed -i 's/#ListenAddress 0.0.0.0/ListenAddress 127.0.0.1/g' /etc/ssh/sshd_config
sudo sed -i 's/#ListenAddress ::/ListenAddress ::1/g' /etc/ssh/sshd_config  # Also restrict IPv6 to loopback

# Restart SSH service
sudo systemctl restart ssh

# Configure Tor for hidden service
sudo tee -a /etc/tor/torrc > /dev/null <<EOT

HiddenServiceDir /var/lib/tor/ssh_hidden_service/
HiddenServicePort 22 127.0.0.1:22
EOT

# Restart Tor service
sudo systemctl restart tor

# Wait a bit for Tor to generate the onion address
sleep 5

# Display the onion address
echo "Your Onion address for SSH is:"
sudo cat /var/lib/tor/ssh_hidden_service/hostname

# Configure UFW: Deny external SSH access (loopback is allowed by default)
sudo ufw delete allow 22  # Remove any existing SSH rule if present
sudo ufw allow from 127.0.0.1 to any port 22  # Explicitly allow from localhost (though usually unnecessary)
sudo ufw allow from ::1 to any port 22  # For IPv6 loopback
sudo ufw reload

echo "Setup complete. Ensure UFW is enabled if needed: sudo ufw enable"
