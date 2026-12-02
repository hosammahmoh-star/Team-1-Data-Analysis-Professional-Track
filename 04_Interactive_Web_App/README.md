# 04_Interactive_Web_App

**DataCo Smart Supply Chain | Order Tracking and Operations**

The web app and the Android app of the DataCo Smart Supply Chain project (DEPI / ITC Data Analyst Professional Track, Team 1). It turns the late-delivery analysis into a daily follow-up tool for an operations team.

Pipeline: `01_Python_Cleaning` -> `02_sql_database` -> `03_PowerBI_Dashboard` -> **`04_Interactive_Web_App`**.

## Links

| What | Link |
|---|---|
| Web app (any browser, installable as an app) | https://supplychain-tracker-t1.web.app |
| Android app (APK, 4.1 MB) | https://drive.google.com/file/d/1UQZjipKtlBYdncFEM6Vo8bFVthphh5hP/view?usp=sharing |

## What it does

The app has four tabs:

1. **Orders**: search by order, customer or country. KPI cards (total, late and needs action, in progress, delivered), filter chips and 25 orders per page. Open an order to log a follow-up: status, action taken (call the carrier, reschedule, call the customer, escalate to operations, confirm receipt, cancel or return), owner and notes. Saving writes to a Google Sheet.
2. **Late risk**: pick a shipping mode and the order hour and get the share of past orders that arrived late, with a risk level. It also lists open orders by late risk.
3. **Dashboard**: the full data (65,752 orders, 62,897 valid) with filters for dates, market, country and shipping mode. It shows KPI cards, on-time rate by shipping mode, promised vs actual days, delivery status, orders and late rate by month, late rate by market, top countries for late orders, sales and profit by department, lowest-profit categories, and website page views vs add to cart.
4. **Info**: project name, team, supervisor, logos and a QR code that opens the web app.

Numbers shown in the Dashboard tab: late rate 57.3% (36,048 of 62,897 valid orders), on-time 42.7%, canceled or flagged 4.3% (2,855 orders), average delay 0.93 days, sales $36.78M, profit $3.97M (margin 12.0%), loss-making order lines 18.7%. First Class promises 1.0 day and takes 2.0, so 0.0% arrive on time.

## Sample vs full data

- The **Orders** and **Late risk** tabs use a **sample of 1,000 orders**, to show how the tool works.
- The **Dashboard** tab uses **all the data**.

## How it works

Browser (plain HTML and JavaScript) -> Google Apps Script web service -> Google Sheet.

- The Orders tab reads orders with a GET request (state, search, page, page size 25) and saves follow-ups to the Sheet.
- The Late risk tab uses fixed rules exported from the late-delivery model, not the model running in the app: First Class 100% late, Second Class 80%, Standard Class 40%, Same Day 0% before 12:00 and 100% from 12:00.
- The Dashboard tab reads `assets/dashboard-data.js` (about 6 MB, pre-aggregated from the full data) and draws charts with Chart.js (`assets/chart.umd.js`).
- The site is hosted on Firebase Hosting (project `supplychain-tracker-t1`). Firebase is used for hosting only. The data lives in the Google Sheet.
- The Android app is a Capacitor wrapper (app id `com.supplychain.tracker`) that opens the hosted web app. It shows the same four tabs and needs internet.

## Folder layout

```
04_Interactive_Web_App/
  README.md
  web_app/
    index.html
    manifest.json
    assets/
      bg.jpg
      chart.umd.js         Chart.js 4.4.7
      dashboard-data.js    dashboard data, about 6 MB
      icon-192.png
      icon-512.png
      itc.jpg
      rowad.jpg
      qr-team1.png         QR code shown in the Info tab
  firebase/
    firebase.json          hosting settings
    firebaserc             project settings (rename to .firebaserc to use with the Firebase CLI)
  mobile_app/
    README.md            APK link and install steps
    capacitor.config.json  Android wrapper settings
    package.json           Capacitor dependencies
  apps_script/
    Code.gs              Google Apps Script web service
```

The APK file itself is on Google Drive (see Links), not in this repository.

## How to run

1. Open the web app link above, or serve the `web_app` folder from any static host.
2. Keep `assets` next to `index.html`. Without `assets/dashboard-data.js` the Dashboard tab shows an error.
3. The Orders and Late risk tabs need internet, because they call the Google Apps Script service.

## Install the Android app

1. Open the Drive link above on the phone and download the APK.
2. Open the file. Allow installs from this source if Android asks.
3. The app needs internet.

## Limitations

- Prototype: the Apps Script address is inside the page code. If the script is deployed for "Anyone", anyone with the address can read and edit the Sheet. A real deployment needs sign-in.
- No login, and no change history beyond the free-text owner field.
- The Orders and Late risk tabs show a 1,000-order sample, not the full data.
- The late-risk values are rules from a small decision tree (depth 3, shipping mode and order hour), not a live model.

## Team

Eng. Mohamed Alaa Eldin Tawfik, Eng. Abdullah Mahmoud Soliman, Eng. Ibrahim Mohamed Kamel, Dr. Amira Fawzy Yacoub, Dr. Fatma Mohamad Ahmad and Eng. Hossam Mahmoud Mohamed (machine learning and web app). Supervisor: Dr. Eman Ghanem.
