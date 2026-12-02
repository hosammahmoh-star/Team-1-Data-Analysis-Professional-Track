# 03_PowerBI_Dashboard

Power BI dashboard for the DataCo Smart Supply Chain project. It reads the views of the SQL database (`02_sql_database`) and answers three questions: where we lose profit, where deliveries are late, and where customers drop off.

Files: [`PowerBI_Dashboard.pdf`](PowerBI_Dashboard.pdf) (5 pages, export of the report) and [`DAX_Measures.txt`](DAX_Measures.txt) (32 measures).

## Pages

| Page | Question | What it shows |
|---|---|---|
| 1. Overview | Where are we losing profit, speed and customers? | The three core problems with one headline number each. |
| 2. Sales vs. Profitability | Why is profit low despite high sales? | Total sales, sales growth, total profit, profit margin and average discount. Profit by customer segment, sales and margin by month, share of orders that lose money, discount vs margin by category. Filters: year, shipping mode, department. |
| 3. Delivery Performance | Which shipping mode is late most, and are the promises realistic? | Total orders, on-time and late rate, late orders, average delay days. Late rate by shipping mode, scheduled vs actual days, sales and profit by delivery status, late rate by month. Filters: year, shipping mode, department. |
| 4. Customer Engagement and Conversion | How much traffic turns into orders? | Page views, add to cart, add-to-cart rate, orders in the web period. Page views and add to cart over time, engagement by product, the funnel from views to orders. Filter: category. |
| 5. Strategic Recommendations | What should we do? | Three actions: tighten discounts, align delivery promises with reality, convert cart interest into orders. |

## Key numbers

- Sales $36.78M, profit $3.97M, profit margin 12.0%, average discount about 10.1%.
- About 18.7% of order lines lose money.
- Late delivery rate 57.3% (36,048 late of 62,897 valid orders), on-time 42.7%, average delay 0.93 days.
- First Class promises 1 day and takes 2, Second Class promises 2 days and takes 4. On-time rate: First Class 0%, Second Class 20%, Standard Class about 60%, Same Day about 52%.
- Web traffic (Sep 2017 to Jan 2018): 334,111 page views, 132,617 add to cart (39.7%), 9,683 orders, 2.9% of views end in an order.

## Data and model

The report uses the star schema in `02_sql_database` (fact tables for orders and order items, dimensions for product, category, department and customer, and the web logs). The 32 DAX measures are listed in `DAX_Measures.txt`.
