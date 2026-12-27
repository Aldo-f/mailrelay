# AGENTS.md — 06-apps-mailrelay

## OVERVIEW
Internal SMTP relay for the Pi home-lab. Runs as a k3s Deployment (`crazymax/msmtpd`). No Docker network needed — k3s ClusterIP handles service discovery. Other pods send mail via the `mailrelay` ClusterIP Service on port 25. No public web UI. Docker daemon is disabled.

## STRUCTURE
```
06-apps-mailrelay/
├── install.sh                         # kubectl apply — deploys to k3s
├── .env.example                       # template; copy to .env and fill credentials
├── README.md                           # usage docs (how other pods use it)
└── .gitignore                          # excludes .env
```
k3s manifests live at `08-infra-k3s/manifests/service-definitions/mailrelay/`.

## WHERE TO LOOK
| Task | Location |
|------|----------|
| Edit k3s manifest | `08-infra-k3s/manifests/service-definitions/mailrelay/` |
| Deploy / refresh | `06-apps-mailrelay/install.sh` (runs `kubectl apply`) |
| SMTP credentials | `.env` (gitignored) |
| Check health | `kubectl get pods -l app=mailrelay` |

## CONVENTIONS
- **k3s Deployment** — `crazymax/msmtpd`. No Docker Compose, no Docker network.
- **Service discovery** — k3s ClusterIP Service `mailrelay` on port 25; other pods use `host=mailrelay, port=25`.
- **No Traefik route** — internal-only service, no IngressRoute needed.
- **DuckDNS** — cron job at `/home/aldo/dev/01-core-infra/duckdns-update.sh` (every 5 min).
- **Deploy** — `install.sh` runs `kubectl apply -f`; Docker daemon is disabled.

## ANTI-PATTERNS
- ❌ Use Docker Compose or `docker` commands — Docker daemon is disabled.
- ❌ Create a Docker `external: true` network — k3s ClusterIP handles discovery.
- ❌ Commit `.env` — SMTP credentials live there.

## COMMANDS
```bash
# Deploy the relay
cd ~/dev/06-apps-mailrelay && ./install.sh

# Check status
kubectl get pods -l app=mailrelay
kubectl logs -l app=mailrelay -f
kubectl logs -l app=mailrelay | grep smtpstatus

# Restart after .env change
kubectl delete pods -l app=mailrelay
```

## How other pods use it

Point any SMTP library at `host=mailrelay, port=25` (no auth needed). The k3s ClusterIP DNS resolves `mailrelay` to the relay pod.

For WordPress-style sendmail compatibility, install msmtp and copy an msmtprc:
```dockerfile
RUN apt-get update && apt-get install -y msmtp
COPY msmtprc /etc/msmtprc
RUN ln -sf /usr/bin/msmtp /usr/sbin/sendmail
```

With `/etc/msmtprc`:
```
account default
host mailrelay
port 25
tls off
from your-app@localhost
logfile -
```

## Credentials

Gmail SMTP credentials live in `.env` — **never commit that file**.
To rotate password or change provider: edit `.env`, then `kubectl delete pods -l app=mailrelay` to restart.
