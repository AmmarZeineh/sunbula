# Production deployment

The one-server setup (Oracle Cloud or Hetzner). For the free setup without a card (Render +
Supabase), see [`deploy-render.md`](deploy-render.md).

Everything runs on one server with Docker Compose (`deploy/docker-compose.prod.yml`):

```
phone app ─┐                       ┌─ /api/*  → api (NestJS, one instance) → postgres
           ├─ https://DOMAIN → caddy
browser ───┘   (Let's Encrypt)     └─ /*      → admin dashboard (static build inside the caddy image)
```

- **caddy** is the only container with open ports (80, 443). It gets and renews the HTTPS
  certificate itself, serves the dashboard with a strict Content-Security-Policy, and forwards
  `/api/*` to the API, so the dashboard and the API share one origin (no CORS).
- **api** runs migrations first (the `migrate` one-off container), then serves. It must stay a
  single instance and must stay running: the push notification outbox and scheduled jobs run
  inside it, and the login rate limits are counted in its memory.
- **postgres** keeps its data in the `pgdata` Docker volume; `deploy/scripts/backup.sh` dumps it
  nightly.

Any Ubuntu 24.04 server with 2 GB of RAM or more works. The recommended free option is an
Oracle Cloud **Always Free** ARM server; the smallest Hetzner Cloud server (about €4 a month) is the paid
alternative with the same steps from step 3 onward.

## 1. A domain name

The phone app and the dashboard need HTTPS, and HTTPS needs a host name.

- **Free:** a [DuckDNS](https://www.duckdns.org) subdomain (`sunbula.duckdns.org`). Sign in, create
  the subdomain, and set its IP to the server's public IP (step 2).
- **Paid (about $10 a year, looks professional):** any registrar (Cloudflare, Namecheap, ...).
  Add an `A` record for the host you choose (e.g. `app.sunbula.org`) pointing at the server's IP.
  On Cloudflare keep the record **DNS only** (grey cloud), otherwise Caddy cannot get a certificate.

Whatever name you choose becomes `DOMAIN` below and the phone app's `API_BASE_URL`. Changing it
later means a new app release, so pick one you will keep.

## 2. The server (Oracle Cloud Always Free)

1. Sign up at <https://www.oracle.com/cloud/free/>. A card is needed for identity checks; Always
   Free resources are not charged. The **home region** cannot be changed later: pick the one
   closest to your users (e.g. Frankfurt or a Middle East region).
2. **Compute → Instances → Create instance**:
   - Image: **Canonical Ubuntu 24.04**.
   - Shape: **Ampere → VM.Standard.A1.Flex**, 2 OCPUs and 12 GB RAM (inside the free 4 OCPU /
     24 GB allowance).
   - Networking: create a new VCN with a public subnet, **assign a public IPv4 address**.
   - SSH keys: upload your public key (`~/.ssh/id_ed25519.pub`).
   - Boot volume: the default 50 GB is enough (200 GB in total are free).

   If it says **Out of capacity**, try another availability domain or again later. Upgrading the
   account to *Pay As You Go* usually removes this; Always Free resources stay free.
3. Make the public IP permanent: **Instance → Attached VNICs → IPv4 addresses → edit → Reserved
   public IP**. Otherwise the IP can change and your DNS record would point nowhere.
4. Open the web ports: **Networking → Virtual cloud networks → your VCN → Security Lists →
   Default Security List → Add Ingress Rules**: source `0.0.0.0/0`, TCP, destination ports `80`
   and `443` (two rules, or one rule with `80,443`).
5. Point your domain at the IP (step 1) and connect: `ssh ubuntu@<IP>`.

Oracle may reclaim Always Free servers that sit idle for a week. A server running this stack is
not idle, but check the console now and then.

## 3. Prepare the server

```sh
# A read-only deploy key so the server can clone the private repository.
ssh-keygen -t ed25519 -f ~/.ssh/github_deploy -N ''
cat ~/.ssh/github_deploy.pub
```

Add that key on GitHub: **repository → Settings → Deploy keys → Add deploy key** (leave *write
access* off). Then:

```sh
cat >>~/.ssh/config <<'EOF'
Host github.com
  IdentityFile ~/.ssh/github_deploy
EOF
git clone git@github.com:<owner>/sunbula.git ~/sunbula
cd ~/sunbula
bash deploy/scripts/server-setup.sh   # Docker, firewall, automatic security updates
exit                                  # log out and back in so the docker group applies
```

`server-setup.sh` also opens ports 80/443 in Ubuntu's own firewall. Oracle's images block
everything but SSH there even after step 2.4, which is the most common reason "the site does not
load".

## 4. Configure

```sh
cd ~/sunbula
cp deploy/.env.example deploy/.env
chmod 600 deploy/.env
deploy/scripts/gen-secrets.sh          # prints POSTGRES_PASSWORD, JWT_SECRET, INVITE_PEPPER
nano deploy/.env                       # fill in DOMAIN, ACME_EMAIL and the three secrets
```

Keep a copy of `deploy/.env` in your password manager. Without it, the backups still restore,
but every open invite and transfer code stops working (`INVITE_PEPPER`) and everyone has to sign
in again (`JWT_SECRET`).

**Push notifications:** Firebase console → project `sunbula-63` → Project settings → Service
accounts → *Generate new private key*. Put the JSON on one line into `deploy/.env`:

```sh
printf "FIREBASE_SERVICE_ACCOUNT_JSON='%s'\n" "$(jq -c . < key.json)" >> deploy/.env && rm key.json
```

(Delete the empty `FIREBASE_SERVICE_ACCOUNT_JSON=` line above it.) Without it, the API runs but
only logs pushes.

## 5. Deploy

```sh
deploy/scripts/deploy.sh
```

It pulls the branch, builds both images (the first build takes 5–10 minutes), applies migrations
and starts everything, waiting until the API reports healthy. Check:

```sh
curl https://<DOMAIN>/api/v1/health    # {"status":"ok"}
```

and open `https://<DOMAIN>/` for the dashboard.

## 6. The owner admin

The first platform admin is created from the command line; everyone else comes in by invite.
**The owner runs this personally** and chooses the phone number and password. The leading space
keeps the command (and the password) out of the shell history:

```sh
 docker compose -f deploy/docker-compose.prod.yml exec api \
  node dist/src/cli/create-admin.js --phone <phone> --password '<password>' --name '<name>'
```

## 7. Backups

```sh
sudo mkdir -p /var/backups/sunbula && sudo chown "$USER" /var/backups/sunbula
deploy/scripts/backup.sh                 # try it once
crontab -e                               # then add:
# 30 2 * * * cd $HOME/sunbula && deploy/scripts/backup.sh >> /var/backups/sunbula/backup.log 2>&1
```

Dumps older than `BACKUP_KEEP_DAYS` (14) are deleted. **Copy them off the server too**: a
backup on the same disk does not survive losing the server. The simplest option is to pull them
to your own computer now and then:

```sh
rsync -av ubuntu@<IP>:/var/backups/sunbula/ ~/sunbula-backups/
```

(or use `rclone` to Oracle Object Storage / Google Drive from the cron job).

Restore (replaces all data; asks you to type `RESTORE`):

```sh
deploy/scripts/restore.sh /var/backups/sunbula/sunbula-<timestamp>.dump
```

## 8. The phone app

Build releases against the server:

```sh
cd apps/mobile
flutter build appbundle --release --dart-define=API_BASE_URL=https://<DOMAIN>
```

See `apps/mobile/docs/android-release.md` and `ios-release.md`. The Mushaf font licence must be
settled before any store release (`apps/mobile/README.md`).

## Everyday operations

| Task | Command (from `~/sunbula`) |
| --- | --- |
| Deploy the latest code | `deploy/scripts/deploy.sh` |
| Status | `docker compose -f deploy/docker-compose.prod.yml ps` |
| API logs | `docker compose -f deploy/docker-compose.prod.yml logs -f --tail=200 api` |
| Caddy logs (certificates) | `docker compose -f deploy/docker-compose.prod.yml logs --tail=200 caddy` |
| Restart the API | `docker compose -f deploy/docker-compose.prod.yml restart api` |
| Database shell | `docker compose -f deploy/docker-compose.prod.yml exec postgres psql -U sunbula` |
| Free disk from old images | `docker image prune -f` |

Migrations run on every deploy before the new API starts. If one fails, `deploy.sh` stops with
the error and the new API is not started; fix it and deploy again. Take a backup before deploying
a release with migrations.

## Troubleshooting

- **Site does not load at all:** check the security list (2.4), `sudo iptables -L INPUT -n`
  (80/443 must be ACCEPTed before the REJECT line), and that `dig +short <DOMAIN>` returns the
  server's IP.
- **Certificate errors:** `logs caddy`. Usually DNS not pointing here yet, port 80 closed, or a
  Cloudflare orange cloud. Caddy retries by itself once fixed.
- **`set POSTGRES_PASSWORD in deploy/.env`:** a required value in `deploy/.env` is empty.
- **Everyone gets "too many tries":** the API must see real client IPs; it runs with
  `TRUST_PROXY=1` behind Caddy. Do not put another proxy in front without raising that number.
