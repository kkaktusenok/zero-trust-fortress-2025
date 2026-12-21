#!/bin/bash
# Installs Docker and Tailscale, closes the firewall and starts the dashboard.
# Run it from a clone of the repository on a clean Ubuntu 22.04 or 24.04 server.
set -euo pipefail

cd "$(dirname "$0")"

echo "== Updating system packages"
sudo apt-get update
sudo apt-get upgrade -y

echo "== Installing packages"
sudo apt-get install -y ufw curl docker.io docker-compose-v2
sudo systemctl enable --now docker

echo "== Installing Tailscale"
command -v tailscale >/dev/null || curl -fsSL https://tailscale.com/install.sh | sh

echo "== Connecting to Tailscale (open the link if asked)"
sudo tailscale up
TAILSCALE_IP=$(tailscale ip -4)

# The firewall closes public SSH, so go on only when the VPN address exists
if [[ -z "$TAILSCALE_IP" ]]; then
  echo "Tailscale has no IPv4 address. Stopping before the firewall is closed." >&2
  exit 1
fi

echo "== Closing the firewall: only Tailscale can connect"
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow in on tailscale0
sudo ufw --force enable

echo "== Starting services"
echo "TAILSCALE_IP=$TAILSCALE_IP" > services/.env
sudo docker compose --project-directory services up -d

echo
echo "Done. From a device in your tailnet, open:"
echo "  Dashboard: http://$TAILSCALE_IP"
echo "  Glances:   http://$TAILSCALE_IP:61208"
echo "  SSH:       ssh $USER@$TAILSCALE_IP"
