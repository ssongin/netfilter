# Caddy reverse proxy

Caddy is an optional application that reverse-proxies Cockpit and AdGuard Home
on the same private DNS domain used by AdGuard DNS rewrites:

- `cockpit.netfilter.local` proxies Cockpit at `https://127.0.0.1:9090`.
- `dns.netfilter.local` proxies AdGuard Home at `http://127.0.0.1:8080`.
- `vpn.netfilter.local` proxies the wg-portal UI at `http://127.0.0.1:8888`.

The host DNS rewrites must resolve these names to the Netfilter host. The
default AdGuard role defines these names under `netfilter_adguard_dns_rewrites`.

## Requirements

Select `adguard`, `cockpit`, and `caddy` together. Caddy depends on Docker and
requires Cockpit and AdGuard ports to be reachable on the host:

- AdGuard TCP 8080 (container port 80) and 3000
- Cockpit TCP 9090
- Caddy TCP 80 and 443

Caddy uses Docker host networking so it can reach host-published services.
Caddy's local certificate authority (`tls internal`) is appropriate for private
LAN names. Clients must trust Caddy's local CA; public ACME certificates require
publicly resolvable names and a suitable challenge.

## Configuration

Override the shared DNS suffix and upstreams with inventory variables:

```yaml
netfilter_caddy_domain: netfilter.local
netfilter_caddy_cockpit_domain: cockpit.netfilter.local
netfilter_caddy_adguard_domain: dns.netfilter.local
netfilter_caddy_wireguard_domain: vpn.netfilter.local
netfilter_caddy_cockpit_upstream: https://127.0.0.1:9090
netfilter_caddy_adguard_upstream: http://127.0.0.1:8080
netfilter_caddy_wireguard_upstream: http://127.0.0.1:8888
```

The Cockpit upstream TLS certificate is not publicly trusted by Caddy because
Cockpit commonly uses a host-generated certificate. The Caddy role explicitly
skips upstream certificate verification for this LAN-only proxy. Restrict port
443 and the private DNS names to trusted networks.

AdGuard's Docker Compose configuration publishes host port 8080 to container port
80 so Caddy can retain host port 80. Port 3000 remains available for initial
AdGuard setup.
