# Use a lightweight Nginx image based on Alpine
FROM nginx:latest-alpine

# Install necessary packages:
# gettext: for 'envsubst'
# curl, tar: for downloading GeoIP database
# nginx-module-geoip2: Nginx GeoIP2 module
RUN apk add --no-cache gettext curl tar nginx-module-geoip2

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

# Expose port 80
EXPOSE 80

# Entrypoint script will handle variable substitution and start Nginx
ENTRYPOINT ["/entrypoint.sh"]

# Default command for Nginx
CMD ["nginx", "-g", "daemon off;"]