---
name: tailscale-deployment
description: Instructions for exposing locally hosted applications privately (`tailscale serve`) or publicly (`tailscale funnel`) over Tailscale with automatic HTTPS. Use when accessing local apps on mobile/PWA or sharing services without port forwarding.
---

# Tailscale Deployment

Expose local applications over a Tailnet or the public internet without opening router ports.

## Choosing a Method

| Need | Method | Exposure |
| :--- | :--- | :--- |
| Private web app / PWA on your devices | `tailscale serve` | Tailnet only (HTTPS) |
| Public link / webhooks / non-Tailscale users | `tailscale funnel` | Public internet (HTTPS) |
| Specific external Tailscale user | Node Share + ACLs/Grants, or Tailscale Services | Invited user / service policy |
| Non-HTTP TCP/UDP or raw socket | Bind directly to Tailscale IP (`tailscale ip -4`) | Tailnet only |

## 1. Preflight

Verify the host is connected and inspect its Tailnet address:

```bash
tailscale status
tailscale ip -4
```

In the [Tailscale Admin Console](https://login.tailscale.com/admin/dns):
- **MagicDNS** and **HTTPS Certificates** must be enabled for `tailscale serve` and `tailscale funnel`.
- **Funnel** requires the `funnel` node attribute in your tailnet policy file.

## 2. Private HTTPS with `tailscale serve` (Default)

Keep the application bound to `127.0.0.1:<port>` (no `0.0.0.0` binding, no LAN exposure). Proxy it over HTTPS with automatic TLS certificates:

```bash
tailscale serve --bg 3000
```

Common flags:
- `--https=<port>`: Listen on a specific HTTPS port (default `443`).
- `--set-path=<path>`: Mount under a sub-path (e.g., `--set-path=/app`).
- `--yes`: Skip interactive prompts in scripts.

Verify and tear down:

```bash
tailscale serve status
tailscale serve reset
```

Access from any device on your Tailnet at `https://<machine>.<tailnet>.ts.net`.

## 3. Public HTTPS with `tailscale funnel`

> [!WARNING]
> `tailscale funnel` exposes the local port to the entire public internet. Ensure the app handles untrusted traffic and authentication.

```bash
tailscale funnel --bg 3000
tailscale funnel status
tailscale funnel reset
```

## 4. Docker

- **Host Tailscale + Loopback Port (Recommended)**: Publish only to loopback in `docker-compose.yml`, then run `tailscale serve --bg 3001` on the host. Avoid `"3001:3001"`, which binds `0.0.0.0` and bypasses `ufw` via Docker's `iptables` rules.
  ```yaml
  ports:
    - "127.0.0.1:3001:3001"
  ```
- **Sidecar Container**: Attach a `tailscale/tailscale` container with `network_mode: service:tailscale` on the app container and `TS_SERVE_CONFIG` mounted via directory (e.g., `- ./config:/config`) so the app listens on `127.0.0.1` inside the shared namespace.

## 5. Direct Binding Fallback (Non-HTTP / UDP)

For raw TCP/UDP services where `tailscale serve` does not apply, bind specifically to the host's Tailscale IP instead of `0.0.0.0` to avoid exposing the service on local Wi-Fi/LAN:

```bash
tailscale ip -4
# Example: bind server to 100.x.y.z:<port>
```

## 6. Mobile & PWA Setup

PWAs require a Secure Context (HTTPS) for Service Workers, standalone installation, and APIs such as camera, clipboard, or push notifications. Plain `http://<ip>:<port>` fails on non-localhost hosts.

1. Expose the app with `tailscale serve --bg <port>` (or `tailscale funnel`).
2. Ensure Tailscale is connected on the mobile device (for `serve`).
3. Open `https://<machine>.<tailnet>.ts.net` in Safari (iOS) or Chrome (Android).
4. Use **Add to Home Screen** / **Install app**.

## 7. Sharing with Others

- **Non-Tailscale recipients**: Use `tailscale funnel`.
- **External Tailscale users (Node Share)**: Share the machine in the [Machines admin page](https://login.tailscale.com/admin/machines) (**Share...** → recipient email). Node sharing exposes the whole machine unless restricted with tailnet ACLs/Grants.
- **Service-scoped / host-independent access**: Use **Tailscale Services** to assign a stable MagicDNS name and TailVIP decoupled from a single host, with per-service ACLs.

## Troubleshooting

- **Invalid Host / Blocked Origin (`*.ts.net`)**: Dev servers often reject proxied `Host` or `Origin` headers. Allow `.ts.net` in framework settings (e.g., Vite `server.allowedHosts`, Next.js `allowedDevOrigins`, Django `ALLOWED_HOSTS`).
- **Firewall Blocking Tailnet Traffic**: Linux `ufw` with default-deny blocks inbound packets on `tailscale0` unless explicitly permitted:
  ```bash
  sudo ufw allow in on tailscale0
  # Or restrict to a specific port:
  sudo ufw allow in on tailscale0 to any port 3000
  ```
- **502 Bad Gateway / Connection Refused**: Confirm the app is listening on `127.0.0.1:<port>` and matches the `tailscale serve status` target.
- **Timeout**: Confirm Tailscale is connected on both host and client (`tailscale status`).
