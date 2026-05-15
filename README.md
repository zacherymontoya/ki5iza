# KI5IZA.COM — Amateur Radio Station Website

A retro Web 1.0-style personal website for amateur radio station KI5IZA, built with static HTML, CSS, and a small PHP backend for the guestbook and visit counter.

## What This Is

This is the source code for [ki5iza.com](http://ki5iza.com), a personal ham radio website featuring:

- **Home** — Station info, band conditions widget, DX cluster links
- **About** — Operator bio and how I got into ham radio
- **Logbook** — QSO log and DXCC progress tracker
- **QSL Info** — QSL card details and mailing info (LoTW, eQSL, direct, bureau)
- **Equipment** — Shack gear and photos
- **Morse Code** — Interactive text-to-morse translator with CW audio playback
- **Guestbook** — PHP-powered guestbook with flat-file JSON storage
- **Links** — Curated ham radio resources (NM clubs, DX, digital modes, propagation)

The site uses no JavaScript frameworks, no databases, and no build tools. It's intentionally styled like a late-90s ham radio homepage.

## Tech Stack

- HTML 4.01 Transitional
- CSS (single stylesheet)
- PHP (guestbook + visit counter, flat-file storage)
- Bash scripts for deployment and logbook management
- Apache with virtual hosts

## File Structure

```
├── index.html          # Home page
├── about.html          # About the operator
├── logbook.html        # QSO log and DXCC tracker
├── qsl.html            # QSL card / mailing info
├── equipment.html      # Shack equipment
├── contests.html       # Contest results
├── morse.html          # Morse code translator + CW audio player
├── guestbook.html      # Static guestbook fallback
├── guestbook.php       # Guestbook form handler (POST)
├── guestbook_view.php  # Live guestbook display
├── counter.php         # Visit counter (flat-file)
├── links.html          # Ham radio links
├── style.css           # Site-wide stylesheet
├── add_qso.sh          # Script to add QSO entries to logbook.html
├── deploy.sh           # Server deployment script
├── DEPLOYMENT.md       # Detailed deployment guide (DNS, HTTPS, DDNS)
├── NAAS_SUBDOMAIN.md   # Guide for setting up naas.ki5iza.com reverse proxy
└── data/               # Runtime data (gitignored, created by PHP)
    ├── counter.txt
    └── guestbook.json
```

## Prerequisites

- Ubuntu/Debian server with Apache and PHP installed (LAMP stack)
- Domain name pointed at your server's public IP
- Ports 80 and 443 forwarded on your router

## Deployment

### Quick Deploy to Server

1. Clone the repo on your server:
   ```bash
   git clone https://github.com/zacherymontoya/ki5iza.git
   cd ki5iza
   ```

2. Run the deployment script:
   ```bash
   chmod +x deploy.sh
   sudo ./deploy.sh
   ```

   This will:
   - Create `/var/www/ki5iza/html/` with proper directory structure
   - Copy all site files
   - Set ownership to `www-data` and correct permissions
   - Create an Apache virtual host for `ki5iza.com`
   - Enable the site and reload Apache

3. Set up HTTPS with Let's Encrypt:
   ```bash
   sudo apt install certbot python3-certbot-apache -y
   sudo certbot --apache -d ki5iza.com -d www.ki5iza.com
   ```

4. Point your domain's DNS A records (`@` and `www`) to your server's public IP.

For the full deployment guide including dynamic DNS setup for residential connections, see [DEPLOYMENT.md](DEPLOYMENT.md).

### Adding QSO Entries

Use the helper script to add contacts to the logbook:

```bash
chmod +x add_qso.sh
./add_qso.sh
```

It runs interactively or accepts flags: `./add_qso.sh -d 2025-01-15 -t 1430 -c W1AW -b 20m -m FT8 -s -10 -r -12 -x USA -q LoTW`

## Publishing to GitHub

Run these commands from the project directory to push this to GitHub:

```bash
# Initialize the repo
git init
git add .
git commit -m "Initial commit - KI5IZA ham radio website"

# Create the repo on GitHub (requires GitHub CLI, or create manually at github.com)
gh repo create zacherymontoya/ki5iza --public --source=. --remote=origin

# Or if you created the repo manually on GitHub:
git remote add origin https://github.com/zacherymontoya/ki5iza.git

# Push
git branch -M main
git push -u origin main
```

If you don't have the GitHub CLI (`gh`), create the repository at https://github.com/new, name it `ki5iza`, then use the `git remote add` command above.

## Updating the Site

After making changes locally:

```bash
git add .
git commit -m "Description of changes"
git push
```

Then on your server:

```bash
cd /path/to/ki5iza
git pull
sudo ./deploy.sh
```

## Notes

- The `data/` directory is gitignored — it's created at runtime by PHP on the server
- The guestbook stores entries in a JSON file, no database needed
- The visit counter uses a simple flat-file integer
- Fill in `[BRACKETED]` placeholders in the HTML files with your actual info
- Drop shack/antenna photos in an `images/` folder

## License

Personal project. All rights reserved.
