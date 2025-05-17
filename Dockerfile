# Use a base Alpine image
FROM alpine:latest

# Install Nginx and necessary packages from Alpine's repositories
RUN apk update && apk add --no-cache \
    gettext \
    curl \
    tar \
    nginx \
    nginx-mod-http-geoip2

# Environment variables for configuration (with defaults)
ENV PAGE_TITLE="Coming Soon!" \
    MAIN_HEADING="🚀 My website is launching soon! 🚀" \
    SUB_HEADING="I am working hard to build something amazing for you. Stay tuned!" \
    CONTACT_EMAIL="info@yourdomain.com" \
    SHOW_CONTACT_EMAIL="true" \
    FOOTER_TEXT="Your Company Name" \
    LAUNCH_DATE="YYYY-MM-DD" \
    # Theme Preference: "auto", "light", or "dark"
    THEME_PREFERENCE="auto" \
    # GeoIP
    ALLOWED_COUNTRY_ISO_CODE="ALL" \
    GEOIP_ACCOUNT_ID="" \
    GEOIP_LICENSE_KEY="" \
    # Logging Configuration
    # Available levels: DEBUG, INFO, WARN, ERROR, NONE
    LOG_LEVEL="INFO"

# Copy HTML/CSS/JS template files
COPY ./src/ /app_templates/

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

# Default command for Nginx
CMD ["nginx", "-g", "daemon off;"]