# 🚀 Coming Soon Docker Page 🚀

A simple, modern, and customizable "Coming Soon" page, served via Nginx in a Docker container. Easily configurable with environment variables . Includes optional country-based IP restriction and countdown timer.

✨ **Features**
*   Modern look & feel with Google Fonts
*   Fully responsive
*   Customizable texts (title, headings, contact) via environment variables
*   Customizable colors via environment variables
*   Optional: countdown timer (set `LAUNCH_DATE`)
*   Optional: Hide contact email section
*   Optional: Restrict access to IPs from a specific country using MaxMind GeoLite2
*   Served by a lightweight Nginx server
*   Easy to deploy on your homelab!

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
| `MAIN_HEADING`            | Main headline on the page                                                    | "🚀 Our Website is Launching Soon! 🚀" |
| `SUB_HEADING`             | Paragraph below the main headline                                            | "We're working hard..."               |
| `CONTACT_EMAIL`           | Contact email address                                                        | "info@yourdomain.com"             |
| `SHOW_CONTACT_EMAIL`      | Set to "false" to hide the contact email section                             | "true"                                |
| `FOOTER_TEXT`             | Text in the footer                                                           | "Your Company Name"                   |
| `LAUNCH_DATE`             | Optional launch date (`YYYY-MM-DD` or `YYYY-MM-DDTHH:MM:SS`). Set to `DISABLE` to hide. | "YYYY-MM-DD"                      |
| `THEME_PREFERENCE`        | Site theme: `auto` (system preference), `light`, or `dark`.                  | `auto`                                |
| `BACKGROUND_COLOR_LIGHT`  | Background color for light theme.                                            | `#f4f7f6`                             |
| `TEXT_COLOR_LIGHT`        | Text color for light theme.                                                  | `#333333`                             |
| `HEADING_COLOR_LIGHT`     | Heading color for light theme.                                               | `#007bff`                             |
| `LINK_COLOR_LIGHT`        | Link color for light theme.                                                  | `#0056b3`                             |
| `COUNTDOWN_COLOR_LIGHT`   | Countdown color for light theme.                                             | `#ff6347`                             |
| `BACKGROUND_COLOR_DARK`   | Background color for dark theme.                                             | `#2c3e50`                             |
| `TEXT_COLOR_DARK`         | Text color for dark theme.                                                   | `#ecf0f1`                             |
| `HEADING_COLOR_DARK`      | Heading color for dark theme.                                                | `#1abc9c`                             |
| `LINK_COLOR_DARK`         | Link color for dark theme.                                                   | `#3498db`                             |
| `COUNTDOWN_COLOR_DARK`    | Countdown color for dark theme.                                              | `#e67e22`                             |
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