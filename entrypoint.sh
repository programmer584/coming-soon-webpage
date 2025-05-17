#!/bin/sh
set -e # Exit immediately if a command exits with a non-zero status.

# Create Nginx webroot and GeoIP directory
mkdir -p /usr/share/nginx/html /usr/share/GeoIP /usr/share/nginx/html_errors

# --- GeoIP Database Download ---
# You need a MaxMind account and license key for GeoLite2 databases.
# Sign up at: https://www.maxmind.com/en/geolite2/signup
# Create a license key at: https://www.maxmind.com/en/accounts/current/license-key
GEOIP_DB_PATH="/usr/share/GeoIP/GeoLite2-Country.mmdb"

if [ -n "$GEOIP_ACCOUNT_ID" ] && [ -n "$GEOIP_LICENSE_KEY" ]; then
    echo "Attempting to download GeoLite2-Country database..."
    GEOIP_DOWNLOAD_URL="https://download.maxmind.com/app/geoip_download?edition_id=GeoLite2-Country&license_key=${GEOIP_LICENSE_KEY}&suffix=tar.gz"
    
    # Download and extract the database
    # Using curl with -L to follow redirects, -s for silent, -o to specify output file
    if curl -L -s -o /tmp/geoip.tar.gz "$GEOIP_DOWNLOAD_URL"; then
        # Extract (we expect a structure like GeoLite2-Country_YYYYMMDD/GeoLite2-Country.mmdb)
        # Using tar with -xzf to extract, -C to change directory, --strip-components=1 to remove the top-level folder
        if tar -xzf /tmp/geoip.tar.gz -C /usr/share/GeoIP --strip-components=1 GeoLite2-Country_*/GeoLite2-Country.mmdb; then
            echo "GeoLite2-Country database downloaded and extracted successfully to $GEOIP_DB_PATH."
        else
            echo "ERROR: Failed to extract GeoLite2-Country database. Using placeholder if it exists."
            # Fallback: if extraction fails but an old DB is there, Nginx might still use it.
            # If no DB, GeoIP will likely fail gracefully or Nginx won't start properly if config relies on it.
        fi
        rm -f /tmp/geoip.tar.gz
    else
        echo "ERROR: Failed to download GeoLite2-Country database. Check GEOIP_ACCOUNT_ID and GEOIP_LICENSE_KEY."
    fi
else
    echo "GEOIP_ACCOUNT_ID or GEOIP_LICENSE_KEY not set. Skipping GeoIP database download."
    echo "Country restriction will not work without the database."
    # If the database is not downloaded, we should ensure Nginx doesn't try to use it
    # Or provide a dummy/empty file if Nginx requires it to exist.
    # For now, Nginx will log an error if the file is missing but 'auto_reload' might handle it.
    # If ALLOWED_COUNTRY_ISO_CODE is "ALL", Nginx config won't use GeoIP checks anyway.
fi

# --- Substitute environment variables in Nginx config ---
# Define which variables are exposed to envsubst for the Nginx config
# Important: only expose variables that nginx.conf.template actually uses.
export ALLOWED_COUNTRY_ISO_CODE
envsubst '$ALLOWED_COUNTRY_ISO_CODE' < /app_templates/nginx.conf.template > /etc/nginx/nginx.conf

# --- Substitute environment variables in HTML and CSS ---
# Expose all relevant ENV vars for HTML/CSS templating
export PAGE_TITLE MAIN_HEADING SUB_HEADING CONTACT_EMAIL SHOW_CONTACT_EMAIL FOOTER_TEXT LAUNCH_DATE
export BACKGROUND_COLOR TEXT_COLOR HEADING_COLOR LINK_COLOR COUNTDOWN_COLOR

envsubst < /app_templates/index.template.html > /usr/share/nginx/html/index.html
envsubst < /app_templates/style.css > /usr/share/nginx/html/style.css

# Copy other static files (like JS) directly
if [ -f /app_templates/countdown.js ]; then
    cp /app_templates/countdown.js /usr/share/nginx/html/countdown.js
fi

# You could create simple 403/50x error pages here if desired
# echo "<h1>403 Forbidden</h1><p>Access from your location is not permitted.</p>" > /usr/share/nginx/html_errors/403.html

echo "Starting Nginx..."
# Execute the command passed to the script (CMD in Dockerfile)
exec "$@"