# Use a base Alpine image
FROM alpine:latest

# Install Nginx and necessary packages from Alpine's repositories
# gettext: for 'envsubst'
# curl, tar: for downloading GeoIP database
RUN apk update && apk add --no-cache \
    gettext \
    curl \
    tar \
    nginx \
    nginx-mod-http-geoip2

# Environment variables for configuration (with defaults)
ENV PAGE_TITLE="Coming Soon!" \
    MAIN_HEADING="🚀 My website is launching soon! 🚀" \
    SUB_HEADING="We're working hard to build something amazing for you. Stay tuned!" \
    CONTACT_EMAIL="info@yourdomain.com" \
    SHOW_CONTACT_EMAIL="true" \
    FOOTER_TEXT="Your Company Name" \
    LAUNCH_DATE="YYYY-MM-DD" \
    BACKGROUND_COLOR="#2c3e50" \
    TEXT_COLOR="#ecf0f1" \
    HEADING_COLOR="#1abc9c" \
    LINK_COLOR="#3498db" \
    COUNTDOWN_COLOR="#e67e22" \
    ALLOWED_COUNTRY_ISO_CODE="ALL" \
    GEOIP_ACCOUNT_ID="" \
    GEOIP_LICENSE_KEY=""

# Copy HTML/CSS/JS template files
COPY ./src/ /app_templates/

# Copy Nginx configuration template
COPY nginx.conf.template /app_templates/nginx.conf.template

# Copy the entrypoint script and make it executable
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Create necessary directories for Nginx
RUN mkdir -p /run/nginx /var/log/nginx \
    && chown -R nginx:nginx /run/nginx /var/log/nginx \
    && mkdir -p /usr/share/nginx/html # For your web content
    # /usr/share/GeoIP will be created by entrypoint

# Expose port 80
EXPOSE 80

# Entrypoint script will handle variable substitution and start Nginx
ENTRYPOINT ["/entrypoint.sh"]

# Default command for Nginx (Alpine Nginx typically runs in foreground by default)
CMD ["nginx", "-g", "daemon off;"]