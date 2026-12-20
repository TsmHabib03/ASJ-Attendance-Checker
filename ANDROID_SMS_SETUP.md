# Setting Up Your Own Android SMS Gateway (Free Solution)

This guide will help you turn your Android phone into an SMS Gateway, allowing the system to send text messages using your phone's SIM card and unlimited text plan.

## Step 1: Install an SMS Gateway App
You need an Android app that acts as a server to receive requests from your PC and send SMS.

**Recommended Option: "Android SMS Gateway" (Open Source)**
1.  Go to the GitHub page: https://github.com/capcom6/android-sms-gateway
2.  Download the **APK** from the "Releases" section.
3.  Install it on your Android phone.

*Alternative Option: "Traccar SMS Gateway"*
1.  Download from: https://www.traccar.org/sms-gateway/

## Step 2: Configure the App
1.  Open the app on your phone.
2.  Grant the necessary permissions (SMS, etc.).
3.  Look for the **Server** or **HTTP API** settings.
4.  Start the server. It will show you an **IP Address** and **Port**.
    *   Example: `192.168.1.5:8080`

**Critical Requirement:** Your computer (running XAMPP) and your Android phone MUST be connected to the **SAME WiFi network**.

## Step 3: Test the Connection
1.  On your computer, open a web browser.
2.  Type the IP address shown on your phone app (e.g., `http://192.168.1.5:8080`).
3.  If it loads (or gives a response), the connection is working.

## Step 4: Configure the SMS gateway
Set `SMS_PROVIDER=custom` and `SMS_API_URL` in the PHP server environment. For example:

```text
SMS_PROVIDER=custom
SMS_API_URL=http://your-phone-ip:8080/v1/sms
```

*Note: The exact URL path (`/v1/sms`) depends on which app you installed. Check the app's documentation or "Help" screen for the correct API Endpoint.*

Do not put gateway credentials in `config/sms_config.php` or commit a real `.env` file. The application reads these settings from the process environment; `.env` files are not loaded automatically by PHP.

## Step 5: Test
Use the Admin Panel > SMS Logs only when ready to send a real message. Do not test with real recipients or credentials in development.
