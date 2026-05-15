# KI5IZA.COM Deployment Guide

## Prerequisites

- Ubuntu server with LAMP stack installed
- Existing website running at `/var/www/html` (untouched by this process)
- Ports 80 and 443 already forwarded on your router
- Domain registered and access to your DNS settings

---

## 1. Run the Deployment Script

Transfer the `ki5iza/` project folder to your server, then run:

```bash
cd ki5iza
chmod +x deploy.sh
sudo ./deploy.sh
```

The script will:
- Create `/var/www/ki5iza/html/` and subdirectories
- Copy all site files
- Set correct file ownership and permissions
- Create the Apache virtual host config
- Enable the site without touching your existing site at `/var/www/html`
- Reload Apache

---

## 2. Enable HTTPS with Let's Encrypt (Certbot)

Once your domain is pointed at the server (see section 3), run:

```bash
sudo apt install certbot python3-certbot-apache -y
sudo certbot --apache -d ki5iza.com -d www.ki5iza.com
```

Certbot will automatically update your Apache config for HTTPS and set up auto-renewal.

To verify auto-renewal is working:

```bash
sudo certbot renew --dry-run
```

---

## 3. Pointing Your Domain to Your Server on Xfinity

### Find Your Public IP Address

On your server, run:

```bash
curl -s ifconfig.me
```

Write that IP down. Note that Xfinity residential connections use a **dynamic IP**, meaning it can change. See section 4 for how to handle that.

### Configure DNS at Your Domain Registrar

Log into wherever you registered `ki5iza.com` (Namecheap, GoDaddy, Cloudflare, etc.) and add these DNS records:

| Type | Host | Value | TTL |
|------|------|-------|-----|
| A | @ | `YOUR.PUBLIC.IP` | 300 |
| A | www | `YOUR.PUBLIC.IP` | 300 |

- `@` means the root domain (`ki5iza.com`)
- Set TTL low (300 seconds / 5 minutes) while testing so changes propagate faster
- DNS propagation typically takes 5–30 minutes, sometimes up to a few hours

### Verify DNS is Resolving

```bash
nslookup ki5iza.com
```

Or use an online tool like [dnschecker.org](https://dnschecker.org) to check propagation globally.

---

## 4. Handling Xfinity Dynamic IP (Important)

Xfinity residential service does not provide a static IP. Your public IP can change at any time, which would break your site.

**Recommended solution: Use a Dynamic DNS (DDNS) service**

Options:
- [DuckDNS](https://www.duckdns.org) — free, simple
- [No-IP](https://www.noip.com) — free tier available
- [Cloudflare](https://www.cloudflare.com) — free DNS with API for auto-updates

### Option A: DuckDNS (simplest free option)

1. Sign up at [duckdns.org](https://www.duckdns.org) and create a subdomain
2. Install the update script on your server:

```bash
mkdir -p ~/duckdns
cat > ~/duckdns/duck.sh <<'EOF'
echo url="https://www.duckdns.org/update?domains=YOUR_SUBDOMAIN&token=YOUR_TOKEN&ip=" | curl -k -o ~/duckdns/duck.log -K -
EOF
chmod +x ~/duckdns/duck.sh
```

3. Add a cron job to update every 5 minutes:

```bash
crontab -e
```

Add this line:

```
*/5 * * * * ~/duckdns/duck.sh >/dev/null 2>&1
```

### Option B: Cloudflare DDNS (recommended if using Cloudflare for DNS)

1. Move your domain's nameservers to Cloudflare (free)
2. Install `ddclient`:

```bash
sudo apt install ddclient -y
```

3. Configure `/etc/ddclient.conf` with your Cloudflare API token and domain. Cloudflare's docs cover this in detail.

---

## 5. Verify Both Sites Are Working

After deployment and DNS propagation, confirm both sites respond correctly:

```bash
# Your existing site (should still work)
curl -I http://YOUR.PUBLIC.IP

# New ki5iza site (by domain name)
curl -I http://ki5iza.com
```

Apache routes requests based on the `ServerName` in each virtual host config, so both sites will coexist on the same IP without interfering with each other.

---

## 6. Guestbook Setup

The guestbook uses PHP and writes to a local JSON file. The deploy script handles permissions, but verify the data directory is writable:

```bash
ls -la /var/www/ki5iza/html/data/
# Should show: drwxr-x--- www-data www-data
```

If you get a permission error when submitting the guestbook, fix it with:

```bash
sudo chown www-data:www-data /var/www/ki5iza/html/data
sudo chmod 750 /var/www/ki5iza/html/data
```

---

## 7. Fill In Your Info

Open the HTML files and replace all `[BRACKETED]` placeholders with your real information:

| Placeholder | Replace with |
|-------------|-------------|
| `[YOUR NAME]` | Your name or op name |
| `[YEAR]` | Year licensed / current year |
| `[GRID SQUARE]` | Your Maidenhead grid (e.g. EM10) |
| `[CITY, STATE]` | Your QTH |
| `[LICENSE CLASS]` | Technician / General / Extra |
| `[YOUR RIG]` | Your transceiver model |
| `[YOUR ANTENNA]` | Your antenna description |
| `[your@email.com]` | Your contact email |

---

## File Structure Reference

```
/var/www/ki5iza/html/
├── index.html          # Home page
├── about.html          # About the operator
├── logbook.html        # QSO log and DXCC tracker
├── qsl.html            # QSL card info
├── equipment.html      # Shack equipment
├── contests.html       # Contest results
├── morse.html          # Morse code translator + CW player
├── guestbook.html      # Static guestbook (fallback)
├── guestbook_view.php  # Live guestbook (use this one)
├── guestbook.php       # Guestbook form handler
├── style.css           # Site stylesheet
├── data/               # Guestbook JSON storage (writable by www-data)
└── images/             # Drop your shack/antenna photos here
```
