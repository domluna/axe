---
name: tailscale-deployment
description: Instructions for exposing locally hosted applications to other devices using Tailscale. Use this when a user wants to access their app on mobile or share it with others securely without port forwarding.
---

# Tailscale Deployment Skill

This skill provides a standardized workflow for exposing local applications over a Tailscale network (Tailnet).

## Prerequisites

- Tailscale installed and authenticated on the host machine.
- Tailscale installed on the target device (e.g., mobile phone).

## 1. Application Configuration

To be accessible over the Tailnet, the application must be configured to listen on all network interfaces, not just `localhost`.

- **Web Servers (Node.js, Go, Python, etc.)**: Ensure the server binds to `0.0.0.0` instead of `127.0.0.1`.
  - *Example (Node.js)*: `app.listen(port, "0.0.0.0", ...)`
  - *Example (Go)*: `http.ListenAndServe(":8080", ...)` (automatically binds to all interfaces if only port is specified)
- **Docker**: Map the container port to the host port in `docker-compose.yml`.
  ```yaml
  ports:
    - "3001:3001"
  ```

## 2. Identifying the Host

The host machine's identity on the Tailnet is used for access.

- **Machine Name**: Use the Tailscale Machine Name (e.g., `my-desktop`) if MagicDNS is enabled.
- **Tailscale IP**: Use the 100.x.y.z IP address assigned by Tailscale.

## 3. Accessing the Application

From any device on the same Tailnet:
1. Open a browser.
2. Navigate to `http://[machine-name-or-ip]:[port]`.

## 4. Mobile Setup (PWA)

For web applications optimized for mobile (PWAs):
1. Access the app via Tailscale on Safari (iOS) or Chrome (Android).
2. Use the **"Add to Home Screen"** feature to install the app as a standalone application.
3. Ensure Tailscale is "Connected" on the mobile device whenever the app is used.

## 5. Sharing with Others

To grant access to someone outside your Tailscale account:
1. Log in to the [Tailscale Admin Console](https://login.tailscale.com/admin/machines).
2. Locate the host machine and select **"Share..."**.
3. Enter the recipient's email.
4. The recipient must accept the invite and be connected to Tailscale to access the app via your machine's name/IP.

## Troubleshooting

- **Connection Refused**: Verify the app is listening on `0.0.0.0` and the port is correct.
- **Timeout**: Ensure Tailscale is connected on both the host and the client device.
- **Firewall**: Check if the host OS firewall (e.g., `ufw`, `iptables`) is blocking the port. Tailscale typically bypasses this for Tailnet traffic, but local settings may vary.
