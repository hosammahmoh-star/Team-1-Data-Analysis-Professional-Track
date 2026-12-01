# 04_Interactive_Web_App

**DataCo Smart Supply Chain | Order Tracking and Operations**: the web app and the Android app of the DataCo Smart Supply Chain project (DEPI / ITC, Data Analyst Professional Track, Team 1).

Pipeline: `01_Python_Cleaning` -> `02_sql_database` -> `03_PowerBI_Dashboard` -> **`04_Interactive_Web_App`**.

## Links

| What | Link |
|---|---|
| Web app (opens in any browser, installable as a PWA) | https://supplychain-tracker-t1.web.app [CONFIRM this is the final link] |
| Android app (APK, 4.1 MB, direct download) | https://drive.usercontent.google.com/download?id=1UQZjipKtlBYdncFEM6Vo8bFVthphh5hP&export=download&confirm=t |
| Android app (Drive page) | https://drive.google.com/file/d/1UQZjipKtlBYdncFEM6Vo8bFVthphh5hP/view?usp=sharing |
| Demo video | [ADD Drive link] |

Scan the QR code (`screenshots/qr-web.png`) to open the web app. Scan `screenshots/qr-apk.png` to download the Android app.

## What it does

Turns the late-delivery analysis into a daily follow-up tool for an operations team. It has four tabs:

1. **Orders**: search by order, customer or country. KPI cards (total, late and needs action, in progress, delivered), filter chips, 25 orders per page. Open an order to log a follow-up: status, action taken (call the carrier, reschedule, call the customer, escalate to operations, confirm receipt, cancel or return), owner and notes. Saving writes to a Google Sheet.
2. **Late risk**: a calculator. Pick the shipping mode and the order hour and get the share of past orders that arrived late, with a risk level. It also lists open orders by late risk.
3. **Dashboard**: the full data (65,752 orders, 62,897 valid) with filters for dates, market, country and shipping mode. KPI cards, a "what is going wrong" summary, on-time rate by shipping mode, promised vs actual days, delivery status, orders and late rate by month, late rate by market, top countries for late orders, sales and profit by department, lowest-profit categories, and website page views vs add to cart.
4. **Info**: project name, team, supervisor and the QR code.

Key numbers shown in the Dashboard tab: late rate 57.3% (36,048 of 62,897 valid orders), on-time 42.7%, canceled or flagged 4.3% (2,855 orders), average delay 0.93 days, sales $36.78M, profit $3.97M (margin 12.0%), loss-making order lines 18.7%. First Class promises 1.0 day and takes 2.0, so 0.0% arrive on time.

## Important: sample vs full data

- The **Orders** and **Late risk** tabs use a **sample of 1,000 orders** from the data, to show how the tool works. [CONFIRM: the sample is 1,000 rows, as stated by the team leader.]
- The **Dashboard** tab uses **all the data**.

## Architecture

Browser (plain HTML and JavaScript, no framework) -> Google Apps Script web service -> Google Sheet (database).

- The Orders and Late risk tabs read orders with a GET request (state, search, page, page size 25) and save follow-ups with a POST.
- The Late risk calculator uses fixed rules exported from the model (`late_risk_rules.json`), not the model running inside the app. If the sheet returns a `late_probability` for an order, that value is used.
- The Dashboard tab reads `assets/dashboard-data.js` (about 6 MB, pre-aggregated from the full data) and draws charts with Chart.js (`assets/chart.umd.js`).
- The web app is hosted on Firebase Hosting (project `supplychain-tracker-t1`). Firebase is used for hosting only, the data lives in the Google Sheet.
- The Android app is a Capacitor wrapper (app id `com.supplychain.tracker`, name DataCo Smart Supply Chain) that opens the hosted web app. So it shows the same four tabs, uses the same Google Sheet, and needs internet.

## Folder layout

```
04_Interactive_Web_App/
  README.md
  web_app/                    the website (this is the Firebase "public" folder)
    index.html
    manifest.json             [MISSING: not received yet]
    late_risk_rules.json      [MISSING: referenced by index.html]
    assets/
      bg.jpg                  [MISSING]
      chart.umd.js            Chart.js 4.4.7 (library)
      dashboard-data.js       dashboard data, about 6 MB
      icon-192.png            [MISSING]
      itc.jpg
      rowad.jpg
      qr-team1.png            [MISSING] QR shown in the Info tab
  firebase/
    firebase.json             hosting config (public folder)
    .firebaserc               project: supplychain-tracker-t1
  mobile_app/
    README.md                 APK link and install steps
    capacitor.config.json     Android wrapper config (opens the hosted web app)
    package.json              Capacitor dependencies
  screenshots/
    web_*.png, app_*.png, qr-web.png, qr-apk.png      [ADD]
```

The APK file itself stays on Drive. Do not upload node_modules or the android build folder.

## How to run

1. Open the web link above, or serve `web_app/` from any static host. To redeploy: `firebase deploy` with the files in `firebase/` (set `"public"` to the web app folder).
2. Keep `assets/` next to `index.html`. Without `assets/dashboard-data.js` the Dashboard tab shows an error.
3. The Orders and Late risk tabs need internet, because they call the Google Apps Script service.

## Install the Android app

1. Download the APK from the link above or scan the APK QR code.
2. Open it on the phone. Allow "install from this source" if Android asks.
3. The app needs internet. [CONFIRM: any Play Protect warning or minimum Android version.]

## Limitations

- Prototype: the Apps Script URL is inside the client code. If it is deployed for "Anyone", anyone with the link can read and edit the sheet. Production use needs sign-in or a token.
- No login and no change history beyond the free-text owner field.
- The Orders and Late risk tabs show a 1,000-order sample, not the full data.
- The late-risk values are rules from a simple model (depth-3 decision tree on shipping mode and order hour), not a live model.

## Team

Mohamed Alaa Eldin Tawfik (Python data cleaning), Abdullah Mahmoud Soliman (SQL database design), Ibrahim Mohamed Kamel (advanced SQL and OTIF analysis), Amira Fawzy Yacoub (DAX and data model), Fatma Mohamad Ahmad (Power BI dashboard), Hossam Mahmoud Mohamed (team leader, machine learning and web app). Supervisor: Dr. Eman Ghanem.
