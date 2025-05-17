#!/bin/sh
set -e # Exit immediately if a command exits with a non-zero status.

# --- Log Level Configuration ---
# Default LOG_LEVEL is INFO (set in Dockerfile ENV or here if not set)
: "${LOG_LEVEL:=INFO}"
LOG_LEVEL_UPPER=$(echo "$LOG_LEVEL" | tr '[:lower:]' '[:upper:]')

# Define numeric log levels for comparison
_NUM_DEBUG=0
_NUM_INFO=1
_NUM_WARN=2
_NUM_ERROR=3
_NUM_NONE=99 # A high number to effectively disable logging when LOG_LEVEL is NONE

# Function to get numeric value for a log level string
get_numeric_level() {
    case "$1" in # Expects uppercase input
        DEBUG) echo "$_NUM_DEBUG" ;;
        INFO)  echo "$_NUM_INFO" ;;
        WARN)  echo "$_NUM_WARN" ;;
        ERROR) echo "$_NUM_ERROR" ;;
        *)     echo "$_NUM_INFO" ;; # Default to INFO for unknown message levels passed to log()
    esac
}

# Determine the configured threshold for script logging based on LOG_LEVEL
if [ "$LOG_LEVEL_UPPER" = "NONE" ]; then
    _CONFIGURED_SCRIPT_LOG_THRESHOLD=$_NUM_NONE
else
    _CONFIGURED_SCRIPT_LOG_THRESHOLD=$(get_numeric_level "$LOG_LEVEL_UPPER")
    if [ -z "$_CONFIGURED_SCRIPT_LOG_THRESHOLD" ]; then # Fallback if get_numeric_level returns empty for some reason
        _CONFIGURED_SCRIPT_LOG_THRESHOLD=$(get_numeric_level "INFO") # Default to INFO
        echo "[$(date +"%Y-%m-%d %H:%M:%S")] [WARN] [entrypoint] Unknown LOG_LEVEL '$LOG_LEVEL'. Defaulting script log threshold to INFO."
    fi
fi

# --- Logging Function ---
# Parameters: $1 = Log Level (e.g., DEBUG, INFO, WARN, ERROR), $2... = Log Message
log() {
    local MSG_LEVEL_STR_ORIGINAL="$1"
    shift
    local MESSAGE="$@"
    local MSG_LEVEL_UPPER=$(echo "$MSG_LEVEL_STR_ORIGINAL" | tr '[:lower:]' '[:upper:]')

    local MSG_NUMERIC_LEVEL=$(get_numeric_level "$MSG_LEVEL_UPPER")

    if [ "$MSG_NUMERIC_LEVEL" -ge "$_CONFIGURED_SCRIPT_LOG_THRESHOLD" ]; then
        local TIMESTAMP
        TIMESTAMP=$(date +"%Y-%m-%d %H:%M:%S")
        echo "[$TIMESTAMP] [$MSG_LEVEL_UPPER] [entrypoint] $MESSAGE"
    fi
}
# --- End of Logging Setup ---

log "INFO" "Entrypoint script started."
log "INFO" "-----------------------------------------------------"
log "INFO" " Configuration Overview:"
log "INFO" "-----------------------------------------------------"
log "INFO" "  LOG_LEVEL:                '${LOG_LEVEL_UPPER}' (Script log threshold: ${_CONFIGURED_SCRIPT_LOG_THRESHOLD})"
log "INFO" "  PAGE_TITLE:               '${PAGE_TITLE}'"
log "INFO" "  MAIN_HEADING:             '${MAIN_HEADING}'"
log "DEBUG" " SUB_HEADING:              '${SUB_HEADING}'"
log "INFO" "  CONTACT_EMAIL:            '${CONTACT_EMAIL}'"
log "INFO" "  SHOW_CONTACT_EMAIL:       '${SHOW_CONTACT_EMAIL}'"
log "INFO" "  FOOTER_TEXT:              '${FOOTER_TEXT}'"
log "INFO" "  LAUNCH_DATE:              '${LAUNCH_DATE}'"
log "INFO" "  THEME_PREFERENCE:         '${THEME_PREFERENCE}'"
log "INFO" "  ALLOWED_COUNTRY_ISO_CODE: '${ALLOWED_COUNTRY_ISO_CODE}'"

if [ -n "$GEOIP_ACCOUNT_ID" ]; then
    log "INFO" "  GEOIP_ACCOUNT_ID:         Set (value not logged for security)"
else
    log "INFO" "  GEOIP_ACCOUNT_ID:         NOT set"
fi

if [ -n "$GEOIP_LICENSE_KEY" ]; then
    log "INFO" "  GEOIP_LICENSE_KEY:        Set (value not logged for security)"
else
    log "INFO" "  GEOIP_LICENSE_KEY:        NOT set"
fi
log "INFO" "-----------------------------------------------------"


log "INFO" "Creating required directories: /usr/share/nginx/html, /usr/share/GeoIP, /usr/share/nginx/html_errors, /etc/nginx/conf.d"
mkdir -p /usr/share/nginx/html /usr/share/GeoIP /usr/share/nginx/html_errors /etc/nginx/conf.d

GEOIP_DB_PATH="/usr/share/GeoIP/GeoLite2-Country.mmdb"
GEOIP_CONFIG_NEEDED=false
GEOIP_DB_DOWNLOADED=false

# --- GeoIP Database Download ---
log "INFO" "Processing GeoIP configuration..."
if [ -n "$GEOIP_ACCOUNT_ID" ] && [ -n "$GEOIP_LICENSE_KEY" ]; then
    log "INFO" "GEOIP_ACCOUNT_ID and GEOIP_LICENSE_KEY are set. Attempting to download GeoLite2-Country database..."
    GEOIP_DOWNLOAD_URL="https://download.maxmind.com/app/geoip_download?edition_id=GeoLite2-Country&license_key=${GEOIP_LICENSE_KEY}&suffix=tar.gz"
    CURL_OUTPUT_FILE="/tmp/curl_geoip_stderr.txt"
    GEOIP_TEMP_ARCHIVE="/tmp/geoip.tar.gz"

    log "DEBUG" "GeoIP Download URL (key redacted for log): $(echo "$GEOIP_DOWNLOAD_URL" | sed 's/license_key=[^&]*/license_key=REDACTED/')"

    CURL_EXIT_CODE=0
    HTTP_STATUS_CODE=""

    set +e
    HTTP_STATUS_CODE=$(curl --connect-timeout 15 --max-time 60 -f -s -L -w "%{http_code}" -o "$GEOIP_TEMP_ARCHIVE" "$GEOIP_DOWNLOAD_URL" 2> "$CURL_OUTPUT_FILE")
    CURL_EXIT_CODE=$?
    set -e

    CURL_STDERR_OUTPUT=$(cat "$CURL_OUTPUT_FILE")

    log "DEBUG" "Curl command finished. Curl Exit Code: $CURL_EXIT_CODE, HTTP Status Code: $HTTP_STATUS_CODE."
    if [ -s "$CURL_OUTPUT_FILE" ]; then
        log "DEBUG" "Curl stderr output:"
        while IFS= read -r line; do log "DEBUG" "  $line"; done < "$CURL_OUTPUT_FILE"
    fi
    rm -f "$CURL_OUTPUT_FILE"

    if [ "$CURL_EXIT_CODE" -ne 0 ]; then
        log "ERROR" "Curl command itself failed with exit code $CURL_EXIT_CODE. GeoIP database download aborted."
    elif [ "$HTTP_STATUS_CODE" -eq 200 ]; then
        log "INFO" "GeoIP database downloaded successfully (HTTP $HTTP_STATUS_CODE). Attempting to extract..."
        if ! file "$GEOIP_TEMP_ARCHIVE" | grep -q 'gzip compressed data'; then
            log "ERROR" "Downloaded file $GEOIP_TEMP_ARCHIVE does not appear to be a valid gzip archive. MaxMind might have returned an error page."
            if [ "$(wc -c < "$GEOIP_TEMP_ARCHIVE")" -lt 1024 ] && head -n 5 "$GEOIP_TEMP_ARCHIVE" | grep -q -e '<html>' -e '<!DOCTYPE html>'; then
                log "DEBUG" "Beginning of downloaded file (potential HTML error page from MaxMind):"
                head -n 10 "$GEOIP_TEMP_ARCHIVE" | while IFS= read -r line; do log "DEBUG" "  $line"; done
            fi
        elif tar --wildcards -xzf "$GEOIP_TEMP_ARCHIVE" -C /usr/share/GeoIP --strip-components=1 "GeoLite2-Country_*/GeoLite2-Country.mmdb"; then
            log "INFO" "GeoLite2-Country database extracted successfully to $GEOIP_DB_PATH."
            GEOIP_DB_DOWNLOADED=true
        else
            # Log tar exit code for more specific debugging if extraction fails
            TAR_EXIT_CODE=$?
            log "ERROR" "Failed to extract GeoLite2-Country database from $GEOIP_TEMP_ARCHIVE. It might be corrupted or not the expected format (tar exit code: $TAR_EXIT_CODE)."
            # Uncomment for extreme debugging to list tar contents
            # if [ "$(wc -c < "$GEOIP_TEMP_ARCHIVE")" -lt 100000 ]; then
            #    log "DEBUG" "Listing contents of $GEOIP_TEMP_ARCHIVE:"
            #    tar -tvf "$GEOIP_TEMP_ARCHIVE" 2>&1 | while IFS= read -r line; do log "DEBUG" "  $line"; done
            # fi
        fi
        rm -f "$GEOIP_TEMP_ARCHIVE"
    else
        log "ERROR" "Failed to download GeoLite2-Country database. HTTP Status: $HTTP_STATUS_CODE."
        log "ERROR" "Please check GEOIP_ACCOUNT_ID, GEOIP_LICENSE_KEY, MaxMind service status, and that your MaxMind account is configured to allow downloads for this key."
    fi
else
    log "INFO" "GEOIP_ACCOUNT_ID or GEOIP_LICENSE_KEY not set. Skipping GeoIP database download."
    if [ "$ALLOWED_COUNTRY_ISO_CODE" != "ALL" ]; then
        log "WARN" "Country restriction for '$ALLOWED_COUNTRY_ISO_CODE' is configured, but GeoIP database cannot be downloaded (credentials missing). Restriction will NOT be active."
    fi
fi

if [ "$ALLOWED_COUNTRY_ISO_CODE" != "ALL" ] && [ "$GEOIP_DB_DOWNLOADED" = "true" ]; then
    GEOIP_CONFIG_NEEDED=true
    log "INFO" "GeoIP country restriction WILL BE ENABLED for country code: $ALLOWED_COUNTRY_ISO_CODE."
else
    if [ "$ALLOWED_COUNTRY_ISO_CODE" != "ALL" ] && [ "$GEOIP_DB_DOWNLOADED" = "false" ]; then
        log "WARN" "GeoIP country restriction for '$ALLOWED_COUNTRY_ISO_CODE' was intended but GeoIP database is not available. Restriction will NOT be active."
    elif [ "$ALLOWED_COUNTRY_ISO_CODE" = "ALL" ]; then
        log "INFO" "GeoIP country restriction is disabled (ALLOWED_COUNTRY_ISO_CODE is 'ALL')."
    else
        log "INFO" "GeoIP country restriction will not be enabled (DB not available, or code is 'ALL')."
    fi
fi

# --- Nginx Error Log Level Configuration ---
NGINX_ERROR_LOG_LEVEL="warn" # Default
case "$LOG_LEVEL_UPPER" in
    DEBUG) NGINX_ERROR_LOG_LEVEL="info" ;;
    INFO)  NGINX_ERROR_LOG_LEVEL="notice" ;;
    WARN)  NGINX_ERROR_LOG_LEVEL="warn" ;;
    ERROR) NGINX_ERROR_LOG_LEVEL="error" ;;
    NONE)  NGINX_ERROR_LOG_LEVEL="crit" ;;
esac
log "INFO" "Nginx error_log level will be set to: '$NGINX_ERROR_LOG_LEVEL'."


# --- Nginx Configuration Generation ---
log "INFO" "Generating Nginx configuration (/etc/nginx/nginx.conf)..."
NGINX_CONF_CONTENT=$(cat <<EOF
# Main Nginx config generated by entrypoint.sh
# Load the GeoIP2 module explicitly at the top level
load_module modules/ngx_http_geoip2_module.so;

worker_processes auto;
pid /run/nginx.pid;

events {
    worker_connections 768;
}
http {
    include       /etc/nginx/mime.types;
    default_type  application/octet-stream;

    log_format  main  '\$remote_addr - \$remote_user [\$time_local] "\$request" '
                      '\$status \$body_bytes_sent "\$http_referer" '
                      '"\$http_user_agent" "\$http_x_forwarded_for"';

    access_log  /dev/stdout  main;
    error_log   /dev/stderr  "$NGINX_ERROR_LOG_LEVEL";

    sendfile        on;
    tcp_nopush      on;
    keepalive_timeout  65;

    # GEOIP_HTTP_BLOCK_PLACEHOLDER # Dit wordt hieronder vervangen

    server {
        listen 80;
        server_name localhost;
        root /usr/share/nginx/html;
        index index.html index.htm;

        # GEOIP_SERVER_LOCATION_BLOCK_PLACEHOLDER # Dit wordt hieronder vervangen

        location / {
            try_files \$uri \$uri/ /index.html;
        }

        error_page 403 /403_custom.html;
        location = /403_custom.html {
            root /usr/share/nginx/html_errors;
            internal;
            default_type text/html;
            return 403 '<html><head><title>403 Forbidden</title></head><body><h1>403 Forbidden</h1><p>Access from your location is not permitted or there might be a GeoIP configuration issue.</p></body></html>';
        }

        error_page 500 502 503 504 /50x.html;
        location = /50x.html {
            root /usr/share/nginx/html_errors;
            internal;
        }
    }
}
EOF
)
)
GEOIP_HTTP_BLOCK=""
GEOIP_SERVER_LOCATION_BLOCK=""
if [ "$GEOIP_CONFIG_NEEDED" = "true" ]; then
    log "INFO" "Adding GeoIP specific blocks to Nginx configuration."
    GEOIP_HTTP_BLOCK=$(cat <<EOF
    geoip2 $GEOIP_DB_PATH {
        auto_reload 12h;
        \$geoip2_data_country_code country code;
    }
EOF
)
    GEOIP_SERVER_LOCATION_BLOCK=$(cat <<EOF
        if ( \$geoip2_data_country_code != "$ALLOWED_COUNTRY_ISO_CODE" ) {
            return 403;
        }
EOF
)
fi
NGINX_CONF_CONTENT="${NGINX_CONF_CONTENT//\# GEOIP_HTTP_BLOCK_PLACEHOLDER/$GEOIP_HTTP_BLOCK}"
NGINX_CONF_CONTENT="${NGINX_CONF_CONTENT//\# GEOIP_SERVER_LOCATION_BLOCK_PLACEHOLDER/$GEOIP_SERVER_LOCATION_BLOCK}"
echo "$NGINX_CONF_CONTENT" > /etc/nginx/nginx.conf
log "INFO" "Nginx configuration successfully written."

# --- Substitute environment variables in HTML ---
log "INFO" "Preparing to substitute environment variables in HTML template."
export PAGE_TITLE MAIN_HEADING SUB_HEADING CONTACT_EMAIL SHOW_CONTACT_EMAIL FOOTER_TEXT LAUNCH_DATE THEME_PREFERENCE

SUBST_SHELL_FORMAT_VARS="'\${PAGE_TITLE}' \
'\${MAIN_HEADING}' \
'\${SUB_HEADING}' \
'\${CONTACT_EMAIL}' \
'\${SHOW_CONTACT_EMAIL}' \
'\${FOOTER_TEXT}' \
'\${LAUNCH_DATE}' \
'\${THEME_PREFERENCE}'"

log "DEBUG" "THEME_PREFERENCE for HTML substitution: '$THEME_PREFERENCE'"
log "DEBUG" "LAUNCH_DATE for HTML substitution: '$LAUNCH_DATE'"
log "DEBUG" "Variables for envsubst: $SUBST_SHELL_FORMAT_VARS"

log "INFO" "Substituting variables in /app_templates/index.template.html -> /usr/share/nginx/html/index.html"
envsubst "$SUBST_SHELL_FORMAT_VARS" < /app_templates/index.template.html > /usr/share/nginx/html/index.html
log "INFO" "HTML substitution complete."

# --- Copy static files ---
log "INFO" "Copying static assets..."
cp /app_templates/style.css /usr/share/nginx/html/style.css
log "DEBUG" " Copied: style.css"

if [ -f /app_templates/countdown.js ]; then
    cp /app_templates/countdown.js /usr/share/nginx/html/countdown.js
    log "DEBUG" " Copied: countdown.js"
else
    log "WARN" "  File /app_templates/countdown.js not found, skipping copy."
fi

if [ ! -f /usr/share/nginx/html_errors/403_custom.html ]; then
  log "INFO" "Creating default /usr/share/nginx/html_errors/403_custom.html as it does not exist."
  mkdir -p /usr/share/nginx/html_errors
  echo "<html><head><title>403 Forbidden</title></head><body><h1>403 Forbidden</h1><p>Access from your location is not permitted.</p></body></html>" > /usr/share/nginx/html_errors/403_custom.html
fi

log "INFO" "-----------------------------------------------------"
log "INFO" " Entrypoint script finished setup."
log "INFO" " Starting Nginx server..."
log "INFO" "-----------------------------------------------------"
exec "$@"