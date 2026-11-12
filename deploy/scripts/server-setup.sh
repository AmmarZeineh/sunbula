#!/usr/bin/env bash
# One-time setup of a fresh Ubuntu 24.04 server (Oracle Cloud Always Free, Hetzner, ...):
# installs Docker, opens ports 80 and 443 in the host firewall, and turns on automatic
# security updates. Run as the default sudo user: bash deploy/scripts/server-setup.sh
set -euo pipefail

sudo apt-get update
sudo apt-get install -y ca-certificates curl git jq openssl unattended-upgrades

# Docker Engine and the compose plugin from Docker's own repository.
if ! command -v docker >/dev/null; then
  sudo install -m 0755 -d /etc/apt/keyrings
  sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
  sudo chmod a+r /etc/apt/keyrings/docker.asc
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] \
https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" |
    sudo tee /etc/apt/sources.list.d/docker.list >/dev/null
  sudo apt-get update
  sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
fi
sudo usermod -aG docker "$USER"

# Oracle's Ubuntu images ship iptables rules that reject everything except SSH, even after the
# cloud firewall (security list) allows it. Allow HTTP/HTTPS before the REJECT rule and persist.
if sudo iptables -L INPUT -n | grep -q REJECT; then
  for port in 80 443; do
    sudo iptables -C INPUT -p tcp --dport "$port" -j ACCEPT 2>/dev/null ||
      sudo iptables -I INPUT 5 -p tcp --dport "$port" -m state --state NEW -j ACCEPT
  done
  sudo iptables -C INPUT -p udp --dport 443 -j ACCEPT 2>/dev/null ||
    sudo iptables -I INPUT 5 -p udp --dport 443 -j ACCEPT
  sudo DEBIAN_FRONTEND=noninteractive apt-get install -y iptables-persistent
  sudo netfilter-persistent save
fi

sudo dpkg-reconfigure -f noninteractive unattended-upgrades

# Docker logs grow without bound by default; cap them.
if [[ ! -f /etc/docker/daemon.json ]]; then
  echo '{"log-driver":"json-file","log-opts":{"max-size":"20m","max-file":"5"}}' |
    sudo tee /etc/docker/daemon.json >/dev/null
  sudo systemctl restart docker
fi

echo
echo "Done. Log out and back in (so the docker group applies), then continue with docs/deploy.md."
