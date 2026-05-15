#!/bin/bash
# =============================================================================
# KI5IZA.COM Deployment Script
# Deploys the ki5iza website to /var/www/ki5iza/html
# Does NOT touch the existing site at /var/www/html
# =============================================================================

set -e

SITE_DIR="/var/www/ki5iza/html"
DATA_DIR="$SITE_DIR/data"
IMAGES_DIR="$SITE_DIR/images"
VHOST_CONF="/etc/apache2/sites-available/ki5iza.conf"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "============================================"
echo "  KI5IZA.COM Deployment Script"
echo "============================================"

# Must run as root
if [ "$EUID" -ne 0 ]; then
    echo "[ERROR] Please run as root: sudo ./deploy.sh"
    exit 1
fi

# --- Step 1: Create directory structure ---
echo "[1/6] Creating site directories..."
mkdir -p "$SITE_DIR"
mkdir -p "$DATA_DIR"
mkdir -p "$IMAGES_DIR"

# --- Step 2: Copy site files ---
echo "[2/6] Copying site files..."
cp "$SCRIPT_DIR"/*.html "$SITE_DIR/"
cp "$SCRIPT_DIR"/*.css  "$SITE_DIR/"
cp "$SCRIPT_DIR"/*.php  "$SITE_DIR/"
cp "$SCRIPT_DIR"/add_qso.sh "$SITE_DIR/"

# Remove contests page - not used
rm -f "$SITE_DIR/contests.html"

# Copy images if any exist
if ls "$SCRIPT_DIR/images/"* 1>/dev/null 2>&1; then
    cp "$SCRIPT_DIR/images/"* "$IMAGES_DIR/"
    echo "       Images copied."
else
    echo "       No images found, skipping. Drop files in ki5iza/images/ and re-run."
fi

# --- Step 3: Set permissions ---
echo "[3/6] Setting permissions..."
chown -R www-data:www-data "$SITE_DIR"
chmod -R 755 "$SITE_DIR"
# Data dir needs write access for guestbook
chmod 750 "$DATA_DIR"
chown www-data:www-data "$DATA_DIR"

# --- Step 4: Create Apache virtual host (only if it doesn't exist) ---
echo "[4/6] Configuring Apache virtual host..."
if [ -f "$VHOST_CONF" ]; then
    echo "       Virtual host config already exists, skipping creation."
else
    cat > "$VHOST_CONF" <<EOF
<VirtualHost *:80>
    ServerName ki5iza.com
    ServerAlias www.ki5iza.com
    DocumentRoot $SITE_DIR

    <Directory $SITE_DIR>
        Options -Indexes +FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>

    ErrorLog \${APACHE_LOG_DIR}/ki5iza_error.log
    CustomLog \${APACHE_LOG_DIR}/ki5iza_access.log combined
</VirtualHost>
EOF
    echo "       Virtual host config created at $VHOST_CONF"
fi

# --- Step 5: Enable site and required Apache modules ---
echo "[5/6] Enabling site and Apache modules..."
a2enmod rewrite > /dev/null 2>&1
a2ensite ki5iza.conf > /dev/null 2>&1

# Verify the existing default site is still enabled
if ! a2query -s 000-default > /dev/null 2>&1; then
    echo "       [WARN] Default site (000-default) was not enabled. Re-enabling..."
    a2ensite 000-default > /dev/null 2>&1
fi

# Test Apache config before reloading
echo "       Testing Apache configuration..."
if ! apache2ctl configtest 2>/dev/null; then
    echo "[ERROR] Apache config test failed. Check the output above."
    exit 1
fi

# --- Step 6: Reload Apache ---
echo "[6/6] Reloading Apache..."
systemctl reload apache2

echo ""
echo "============================================"
echo "  Deployment complete!"
echo "============================================"
echo ""
echo "  Site deployed to : $SITE_DIR"
echo "  Virtual host     : $VHOST_CONF"
echo "  Guestbook data   : $DATA_DIR"
echo "  Images folder    : $IMAGES_DIR"
echo ""
echo "  Next steps:"
echo "  - Point ki5iza.com DNS to this server's public IP"
echo "  - Run certbot for HTTPS: sudo certbot --apache -d ki5iza.com -d www.ki5iza.com"
echo "  - Fill in the [BRACKETED] placeholders in the HTML files"
echo "  - Drop shack/antenna photos into $IMAGES_DIR"
echo ""
