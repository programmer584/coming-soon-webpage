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
    MAIN_HEADING="🚀 My Website is Launching Soon! 🚀" \
    SUB_HEADING="We're working hard to build something amazing for you. Stay tuned!" \
    CONTACT_EMAIL="info@yourdomain.com" \
    SHOW_CONTACT_EMAIL="true" \
    FOOTER_TEXT="Your Company Name" \
    LAUNCH_DATE="YYYY-MM-DD" \
    # Theme Preference
    THEME_PREFERENCE="auto" \
    # Light Theme Colors (defaults from style.css :root)
    BACKGROUND_COLOR_LIGHT="#f4f7f6" \
    TEXT_COLOR_LIGHT="#333333" \
    HEADING_COLOR_LIGHT="#007bff" \
    LINK_COLOR_LIGHT="#0056b3" \
    COUNTDOWN_COLOR_LIGHT="#ff6347" \
    # Dark Theme Colors (defaults from style.css html[data-theme="dark"])
    BACKGROUND_COLOR_DARK="#2c3e50" \
    TEXT_COLOR_DARK="#ecf0f1" \
    HEADING_COLOR_DARK="#1abc9c" \
    LINK_COLOR_DARK="#3498db" \
    COUNTDOWN_COLOR_DARK="#e67e22" \
    # GeoIP
    ALLOWED_COUNTRY_ISO_CODE="ALL" \
    GEOIP_ACCOUNT_ID="" \
    GEOIP_LICENSE_KEY=""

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