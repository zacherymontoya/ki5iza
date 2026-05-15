# Setting Up naas.ki5iza.com as a Reverse Proxy

This guide covers routing `naas.ki5iza.com` to a local app running on `localhost:3000` using Apache.

---

## 1. Add the DNS Record

At your domain registrar, add an A record for the subdomain:

| Type | Host | Value | TTL |
|------|------|-------|-----|
| A | naas | `YOUR.PUBLIC.IP` | 300 |

Find your public IP with:

```bash
curl -s ifconfig.me
```

---

## 2. Enable Apache Proxy Modules

```bash
sudo a2enmod proxy proxy_http proxy_wstunnel
sudo systemctl reload apache2
```

`proxy_wstunnel` handles WebSocket connections if your app uses them.

---

## 3. Create the Virtual Host Config

```bash
sudo nano /etc/apache2/sites-available/naas.ki5iza.conf
```

```apache
<VirtualHost *:80>
    ServerName naas.ki5iza.com

    ProxyPreserveHost On
    ProxyPass / http://localhost:3000/
    ProxyPassReverse / http://localhost:3000/

    ErrorLog ${APACHE_LOG_DIR}/naas_error.log
    CustomLog ${APACHE_LOG_DIR}/naas_access.log combined
</VirtualHost>
```

---

## 4. Enable the Site and Reload Apache

```bash
sudo a2ensite naas.ki5iza.conf
sudo apache2ctl configtest
sudo systemctl reload apache2
```

---

## 5. Add HTTPS with Certbot

Once DNS has propagated (usually 5–30 minutes):

```bash
sudo certbot --apache -d naas.ki5iza.com
```

Certbot will automatically update the vhost config for HTTPS and set up auto-renewal.

---

## 6. Keep Your App Running

Apache proxies to whatever is on port 3000, so that process needs to stay alive. Use a process manager so it survives reboots.

**pm2 (Node.js apps):**

```bash
npm install -g pm2
pm2 start your_app.js
pm2 save
pm2 startup
```

**systemd (any app):**

Create `/etc/systemd/system/naas.service`:

```ini
[Unit]
Description=NaaS App
After=network.target

[Service]
WorkingDirectory=/path/to/your/app
ExecStart=/usr/bin/node server.js
Restart=always
User=www-data

[Install]
WantedBy=multi-user.target
```

Then enable it:

```bash
sudo systemctl enable naas
sudo systemctl start naas
```

---

## Verify It's Working

```bash
# Check Apache is proxying correctly
curl -I http://naas.ki5iza.com

# Check your app is actually running on 3000
curl -I http://localhost:3000
```
