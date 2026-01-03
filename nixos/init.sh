#!/usr/bin/env bash
set -e

# Ensure we are in the right directory
cd /etc/nixos

echo "Initializing NixOS configuration in /etc/nixos..."

# Initialize Git if not already done
if [ ! -d ".git" ]; then
    echo "Initializing git repository..."
    sudo git init
    sudo git config user.email "admin@nixos-tart"
    sudo git config user.name "Admin"
    sudo git add .
    sudo git commit -m "Initial configuration"
else
    echo "Git repository already initialized."
fi

# Apply the configuration
echo "Rebuilding system..."
sudo nixos-rebuild switch --flake .

echo "Done! Your NixOS VM is fully set up."
