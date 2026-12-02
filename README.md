# DataCo Smart Supply Chain

**Late delivery analysis and order follow-up tool for the DataCo supply chain data.**
Graduation project of the DEPI / ITC Data Analyst Professional Track, Team 1 (group ITC_ONL5_DAT3_G1). Supervisor: Dr. Eman Ghanem.

## The problem

In the DataCo data, 57.3% of valid orders arrive late (36,048 of 62,897 valid orders out of 65,752 orders), the average delay is 0.93 days, and 4.3% of orders are canceled or flagged. First Class promises 1 day and takes 2, and Second Class promises 2 days and takes 4. Sales are $36.78M and profit is $3.97M (margin 12.0%), and 18.7% of order lines lose money.

## What we built

The project follows the data from the raw files to a tool the operations team can use:

| Step | Folder | What it does |
|---|---|---|
| 1 | [`01_Python_Cleaning`](01_Python_Cleaning) | Three notebooks clean the orders (180,519 rows), the web access logs (466,728 rows after removing duplicates) and the data dictionary. |
| 2 | [`02_sql_database`](02_sql_database) | SQL Server database `SupplyChain_DB`: star schema, load scripts, indexes, checks and views (including on-time, in-full and OTIF). |
| 3 | [`03_PowerBI_Dashboard`](03_PowerBI_Dashboard) | Power BI dashboard on the database views. Five-page report (PDF): [`PowerBI_Dashboard.pdf`](03_PowerBI_Dashboard/PowerBI_Dashboard.pdf). The 32 DAX measures are in [`DAX_Measures.txt`](03_PowerBI_Dashboard/DAX_Measures.txt). |
| 4 | [`04_Interactive_Web_App`](04_Interactive_Web_App) | Web app, Android app and Apps Script follow-up service: order follow-up, late-risk calculator, full dashboard. |
| 5 | [`05_Machine_Learning`](05_Machine_Learning) | Late-delivery prediction notebook: order-level data, time split, model comparison and a small decision tree (72.4% accuracy vs 57.2% baseline). |
| App | [`mobile_app`](04_Interactive_Web_App/mobile_app) | Android wrapper (Capacitor) that opens the web app. |

Machine learning: a late-delivery model was trained on time-split data. The web app does not run the model, it uses simple rules exported from it (First Class 100% late, Second Class 80%, Standard Class 40%, Same Day 0% before 12:00 and 100% after). See [`05_Machine_Learning`](05_Machine_Learning).

## Try it

| What | Link |
|---|---|
| Web app | https://supplychain-tracker-t1.web.app |
| Android app (APK, 4.1 MB) | https://drive.google.com/file/d/1UQZjipKtlBYdncFEM6Vo8bFVthphh5hP/view?usp=sharing |
| Demo video | https://drive.google.com/file/d/1LxU_bTA1lSH3SqLeZ5e99G1Fmpd_heC1/view?usp=drive_link |
| Presentation | https://docs.google.com/presentation/d/1oJmZPXHhGSp_XAowh3VNbEEVr-QkABYe/edit?usp=drive_link&ouid=110612180259639580949&rtpof=true&sd=true |
| PDF booklet | https://drive.google.com/file/d/1U4Bj9-GB43UPioPi8PjgzseyzRME6VjA/view?usp=drive_link |
| Infographic | https://drive.google.com/file/d/1t2B7B0SskNiID-aZF7oYApZOWkBXi8bm/view?usp=sharing |

The Orders and Late risk tabs of the web app use a sample of 1,000 orders. The Dashboard tab uses all the data.

## Data

Source: [DataCo Smart Supply Chain for Big Data Analysis](https://www.kaggle.com/datasets/shashwatwork/dataco-smart-supply-chain-for-big-data-analysis) on Kaggle (orders, web access logs, data dictionary). Raw and cleaned files are on Drive, see the links in [`01_Python_Cleaning/README.md`](01_Python_Cleaning/README.md). Large data files are not stored in this repository.

## How to run, in short

1. Run the three notebooks in `01_Python_Cleaning` (order in its README).
2. Run the scripts in `02_sql_database` in the order listed in its README.
3. Read the Power BI report in `03_PowerBI_Dashboard`.
4. Open the web app link above, or serve `04_Interactive_Web_App/web_app` from any static host.
5. Read the notebook in `05_Machine_Learning` (it needs the cleaned orders file).

## Team

| Name | Part |
|---|---|
| Eng. Mohamed Alaa Eldin Tawfik | Python data cleaning |
| Eng. Abdullah Mahmoud Soliman | SQL database design |
| Eng. Ibrahim Mohamed Kamel | Advanced SQL and OTIF analysis |
| Dr. Amira Fawzy Yacoub | DAX and data model |
| Dr. Fatma Mohamad Ahmad | Power BI dashboard |
| Eng. Hossam Mahmoud Mohamed | Machine learning and web app |

Supervisor: Dr. Eman Ghanem. 
