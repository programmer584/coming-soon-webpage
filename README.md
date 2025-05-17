# 🚀 Coming Soon Docker Page 🚀

A simple, modern, and customizable "Coming Soon" page, served via Nginx in a Docker container. Easily configurable with environment variables, includes optional country-based IP restriction, and a countdown timer. ✨

## ✨ Features

*   🎨 **Modern Design:** Predefined light and dark themes using Google Fonts (Roboto).
*   📱 **Fully Responsive:** Looks great on desktops, tablets, and mobile devices.
*   ✏️ **Customizable Texts:** Easily change the page title, main heading, sub-heading, contact email, and footer text via environment variables.
*   ⏱️ **Optional Countdown Timer:** Set a `LAUNCH_DATE` to display a countdown to your launch.
*   🤫 **Optional Contact Section:** Choose to show or hide the contact email section.
*   🌍 **Optional GeoIP Restriction:** Restrict access to IPs from a specific country using MaxMind GeoLite2 (requires free MaxMind account).
*   ⚙️ **Lightweight Nginx Server:** Served efficiently by Nginx.
*   📦 **Dockerized:** Packaged as a Docker container for easy and consistent deployment.

## 📸 Screenshots

Below, you can see how the page looks in light mode on a mobile device and in dark mode on a desktop.

| Light Mode (Mobile)                                                                 | Dark Mode (Desktop)                                                                   |
| :----------------------------------------------------------------------------------: | :-----------------------------------------------------------------------------------: |
| ![Light Mode on Mobile](./docs/screenshots/light_mode_mobile.png?raw=true "Light Mode on Mobile") | ![Dark Mode on Desktop](./docs/screenshots/dark_mode_desktop.png?raw=true "Dark Mode on Desktop") |

## ⚙️ Configuration

The container is configured using environment variables:

| Variable                   | Description                                                                                           | Default Value                       |
|----------------------------|-------------------------------------------------------------------------------------------------------|-------------------------------------|
| `PAGE_TITLE`               | Browser tab title.                                                                                    | `"Coming Soon!"`                    |
| `MAIN_HEADING`             | Main headline on the page.                                                                            | `"🚀 My website is launching soon! 🚀"` |
| `SUB_HEADING`              | Paragraph below the main headline.                                                                    | `"We're working hard to build something amazing for you. Stay tuned!"` |
| `CONTACT_EMAIL`            | Contact email address.                                                                                | `"info@yourdomain.com"`             |
| `SHOW_CONTACT_EMAIL`       | Set to `"false"` to hide the contact email section.                                                   | `"true"`                            |
| `FOOTER_TEXT`              | Text in the footer.                                                                                   | `"Your Company Name"`               |
| `LAUNCH_DATE`              | Launch date in **European format**. Examples: `DD-MM-YYYY` (e.g., `15-03-2025`) or `DD-MM-YYYY HH:MM:SS` (e.g., `15-03-2025 10:00:00`). Set to `DISABLE` or leave as the default `YYYY-MM-DD` to hide the countdown. | `"YYYY-MM-DD"`                      |
| `THEME_PREFERENCE`         | Site theme: `auto` (follows system preference), `light`, or `dark`.                                   | `"auto"`                            |
| `LOG_LEVEL`                | Log verbosity for the entrypoint script and Nginx error logs. Available: `DEBUG`, `INFO`, `WARN`, `ERROR`, `NONE`. Affects both script logs and Nginx error log level. | `"INFO"`                            |
| `ALLOWED_COUNTRY_ISO_CODE` | ISO 3166-1 alpha-2 country code for GeoIP restriction (e.g., `NL`, `US`). Set to `ALL` to disable.       | `"ALL"`                             |
| `GEOIP_ACCOUNT_ID`         | Your MaxMind account ID. **Required for GeoIP restriction if `ALLOWED_COUNTRY_ISO_CODE` is not `ALL`.** | `""` (empty string)                 |
| `GEOIP_LICENSE_KEY`        | Your MaxMind license key. **Required for GeoIP restriction if `ALLOWED_COUNTRY_ISO_CODE` is not `ALL`.**| `""` (empty string)                 |

## 📜 GeoIP Country Restriction Notice

To use the country restriction feature (`ALLOWED_COUNTRY_ISO_CODE` not set to `ALL`):
1.  **🔗 Sign up for MaxMind GeoLite2:** You **must** sign up for a free MaxMind GeoLite2 account: [https://www.maxmind.com/en/geolite2/signup](https://www.maxmind.com/en/geolite2/signup)
2.  **🔑 Create a License Key:** Generate a license key from your MaxMind account: [https://www.maxmind.com/en/accounts/current/license-key](https://www.maxmind.com/en/accounts/current/license-key)
3.  **⚙️ Set Environment Variables:** Provide your `GEOIP_ACCOUNT_ID` (your numerical Account ID) and `GEOIP_LICENSE_KEY` as environment variables when running the container. The entrypoint script will then attempt to download the necessary GeoIP database.
4.  If these variables are not set, the GeoIP database will not be downloaded, and country restriction (other than "ALL") will **not** function.

## 🚀 Deployment (Docker CLI)

1.  **🐳 Ensure Docker is installed** on your system.
2.  **(Optional) 🔗 Get MaxMind GeoIP Credentials:** If you plan to use country restriction, follow the steps in the "GeoIP Country Restriction Notice" section above to get your `GEOIP_ACCOUNT_ID` and `GEOIP_LICENSE_KEY`.
3.  **▶️ Run the following command in your terminal:**

    ```bash
    docker run -d \
      --name my-coming-soon \
      --restart unless-stopped \
      -p 8080:80 \
      -e PAGE_TITLE="My Awesome Site - Coming Soon!" \
      -e MAIN_HEADING="🚧 Get Ready! Something Big is Coming! 🚧" \
      -e SUB_HEADING="We're putting the finishing touches on our new project. Sign up for updates!" \
      -e CONTACT_EMAIL="hello@awesomesite.com" \
      -e FOOTER_TEXT="Awesome Site Inc." \
      -e THEME_PREFERENCE="auto" \
      -e LAUNCH_DATE="15-03-2025 10:00:00" \
      -e LOG_LEVEL="DEBUG" \ # Set to DEBUG for verbose logging, or WARN, ERROR, NONE
      # --- Optional GeoIP Configuration ---
      # Uncomment and replace with your details if using GeoIP
      # -e GEOIP_ACCOUNT_ID="YOUR_MAXMIND_ACCOUNT_ID" \
      # -e GEOIP_LICENSE_KEY="YOUR_MAXMIND_LICENSE_KEY" \
      # -e ALLOWED_COUNTRY_ISO_CODE="US" \ # Example: Only allow US
      ghcr.io/programmer584/coming-soon-webpage:latest
    ```

4.  **✏️ Adjust & Verify:**
    *   **Replace placeholder values** like `YOUR_MAXMIND_ACCOUNT_ID` and `YOUR_MAXMIND_LICENSE_KEY` if you are using the GeoIP feature.
    *   Modify any other environment variables (`-e VAR="value"`) to customize your page.
    *   Adjust the host port mapping (`-p 8080:80`) if port `8080` is already in use on your system.
    *   Open your browser and navigate to `http://server-ip:8080` to see your page.

## ©️ License

This project is licensed under the [MIT License](LICENSE).