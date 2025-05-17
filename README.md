# 🚀 Coming Soon Docker Page 🚀

A simple, modern, and customizable "Coming Soon" page, served via Nginx in a Docker container. Easily configurable with environment variables . Includes optional country-based IP restriction and countdown timer.

✨ **Features**
*   Modern look & feel with predefined light and dark themes using Google Fonts (Roboto)
*   Fully responsive
*   Customizable texts (title, headings, contact) via environment variables
*   Optional: countdown timer (set `LAUNCH_DATE`)
*   Optional: Hide contact email section
*   Optional: Restrict access to IPs from a specific country using MaxMind GeoLite2
*   Served by a lightweight Nginx server
*   Easy to deploy on your homelab!

📸 **Screenshots**

Hieronder zie je hoe de pagina eruitziet in light mode op een mobiel apparaat en in dark mode op een desktop.

| Light Mode (Mobile) | Dark Mode (Desktop) |
| :-----------------: | :-----------------: |
| ![Light Mode on Mobile](./docs/screenshots/light_mode_mobile.png?raw=true "Light Mode on Mobile") | ![Dark Mode on Desktop](./docs/screenshots/dark_mode_desktop.png?raw=true "Dark Mode on Desktop") |

📜 **GeoIP Country Restriction Notice**
To use the country restriction feature (`ALLOWED_COUNTRY_ISO_CODE`):
1.  You **must** sign up for a free MaxMind GeoLite2 account: [https://www.maxmind.com/en/geolite2/signup](https://www.maxmind.com/en/geolite2/signup)
2.  Create a license key: [https://www.maxmind.com/en/accounts/current/license-key](https://www.maxmind.com/en/accounts/current/license-key)
3.  Set the `GEOIP_ACCOUNT_ID` (your numerical Account ID) and `GEOIP_LICENSE_KEY` environment variables when running the container. The entrypoint script will then attempt to download the database.
4.  If these variables are not set, the GeoIP database will not be downloaded, and country restriction (other than "ALL") will not function correctly.

🔧 **Environment Variables**

| Variabele                  | Description                                                                  | Default Value                       |
|---------------------------|------------------------------------------------------------------------------|---------------------------------------|
| `PAGE_TITLE`              | Browser tab title                                                            | "Coming Soon!"                        |
| `MAIN_HEADING`            | Main headline on the page                                                    | "🚀 My website is launching soon! 🚀" |
| `SUB_HEADING`             | Paragraph below the main headline                                            | "I am working hard..."               |
| `CONTACT_EMAIL`           | Contact email address                                                        | "info@yourdomain.com"             |
| `SHOW_CONTACT_EMAIL`      | Set to "false" to hide the contact email section                             | "true"                                |
| `FOOTER_TEXT`             | Text in the footer                                                           | "Your Company Name"                   |
| `LAUNCH_DATE`             | Optional launch date (`YYYY-MM-DD` or `YYYY-MM-DDTHH:MM:SS`). Set to `DISABLE` to hide. | "YYYY-MM-DD"                      |
| `THEME_PREFERENCE`        | Site theme: `auto` (system preference), `light`, or `dark`.                  | `auto`                                |
| `ALLOWED_COUNTRY_ISO_CODE`| ISO 3166-1 alpha-2 country code. Set to `ALL` to disable.                    | `ALL`                                 |
| `GEOIP_ACCOUNT_ID`        | Your MaxMind account ID.                                                     | `""`                                  |
| `GEOIP_LICENSE_KEY`       | Your MaxMind license key.                                                    | `""`                                  |

🐳 **How to Use (Docker Run)**


```bash
# Example without country restriction
docker run -d \
  --name my-coming-soon \
  -p 8080:80 \
  -e PAGE_TITLE="My Cool Site - Coming Soon!" \
  -e MAIN_HEADING="🔥 MySite is on its way! 🔥" \
  -e SUB_HEADING="Patience, young Padawan. We're almost ready." \
  -e CONTACT_EMAIL="contact@mysite.com" \
  -e FOOTER_TEXT="MySite Inc." \
  -e THEME_PREFERENCE="dark" \ # Or "light" or "auto"
  -e LAUNCH_DATE="2024-12-31T23:59:59" \
  ghcr.io/programmer584/coming-soon-webpage:latest

# Example WITH country restriction (e.g., only Netherlands)
# Ensure you have a MaxMind account and replace XXXX with your details
docker run -d \
  --name my-coming-soon-nl \
  -p 8081:80 \
  -e PAGE_TITLE="Dutch Access Only!" \
  -e MAIN_HEADING="Welkom!" \
  -e GEOIP_ACCOUNT_ID="YOUR_MAXMIND_ACCOUNT_ID" \
  -e GEOIP_LICENSE_KEY="YOUR_MAXMIND_LICENSE_KEY" \
  -e ALLOWED_COUNTRY_ISO_CODE="NL" \
  ghcr.io/programmer584/coming-soon-webpage:latest