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
    SUB_HEADING="We're working hard to build something amazing for you. Stay tuned!" \
    CONTACT_EMAIL="info@yourdomain.com" \
    SHOW_CONTACT_EMAIL="true" \
    FOOTER_TEXT="Your Company Name" \
    LAUNCH_DATE="YYYY-MM-DD" \
    # Theme Preference
    THEME_PREFERENCE="auto" \
    # Light Theme Colors
    LIGHT_THEME_BACKGROUND_COLOR="#f8f9fa" \
    LIGHT_THEME_TEXT_COLOR="#212529" \
    LIGHT_THEME_HEADING_GRADIENT_START="#0d6efd" \
    LIGHT_THEME_HEADING_GRADIENT_END="#6f42c1" \
    LIGHT_THEME_LINK_COLOR="#0d6efd" \
    LIGHT_THEME_COUNTDOWN_COLOR="#17a2b8" \
    LIGHT_THEME_CONTAINER_BACKGROUND_COLOR="rgba(255, 255, 255, 0.85)" \
    LIGHT_THEME_CONTAINER_SHADOW_COLOR="rgba(0, 0, 0, 0.1)" \
    LIGHT_THEME_COUNTDOWN_SPAN_BACKGROUND_COLOR="rgba(0, 0, 0, 0.04)" \
    # Dark Theme Colors
    DARK_THEME_BACKGROUND_COLOR="#121212" \
    DARK_THEME_TEXT_COLOR="#e0e0e0" \
    DARK_THEME_HEADING_GRADIENT_START="#17a2b8" \
    DARK_THEME_HEADING_GRADIENT_END="#20c997" \
    DARK_THEME_LINK_COLOR="#3498db" \
    DARK_THEME_COUNTDOWN_COLOR="#ffc107" \
    DARK_THEME_CONTAINER_BACKGROUND_COLOR="transparent" \
    DARK_THEME_CONTAINER_SHADOW_COLOR="rgba(0, 0, 0, 0.5)" \
    DARK_THEME_COUNTDOWN_SPAN_BACKGROUND_COLOR="rgba(255, 255, 255, 0.08)" \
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