# Zero-Trust Fortress: private homelab behind Tailscale

A setup script and Docker Compose stack for a server whose dashboard and SSH are reachable only from your own Tailscale network.

## What it does

- **Tailscale** (WireGuard-based VPN) is the only way in.
- **ufw** denies all other incoming connections, including public SSH.
- **Traefik** routes requests to the containers and listens on the Tailscale address only. Ports published by Docker bypass ufw, so the address binding matters.
- **Homepage** shows the dashboard, and **Glances** provides CPU, memory, disk and network metrics.

## Requirements

- A clean Ubuntu 22.04 or 24.04 server with sudo
- A Tailscale account, with Tailscale running on your own computer

## Install

```bash
git clone https://github.com/kkaktusenok/zero-trust-fortress-2025.git
cd zero-trust-fortress-2025
./install.sh
```

> **Warning:** the script closes public SSH. Keep the current session open until `ssh user@<tailscale-ip>` works from your computer, and make sure your provider offers a recovery console.

The script prints the dashboard address when it finishes.

## Check it

From a machine outside your tailnet, no TCP port should answer:

```bash
nmap -Pn <public-ip>
```

## Limitations

- The dashboard has no login of its own: anyone in your tailnet can open it.
- Traefik and Glances can read the Docker socket, so treat the containers as trusted.
- Traffic is plain HTTP inside the encrypted Tailscale tunnel.

## Roadmap

- [ ] Authelia with two-factor login
- [ ] CrowdSec intrusion prevention
- [ ] Telegram alerts
- [ ] Encrypted backups

## License

MIT
