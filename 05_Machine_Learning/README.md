# 05_Machine_Learning

Late delivery prediction for the DataCo Smart Supply Chain project.

**Goal:** when an order is placed, predict whether it will be delivered late, and give the probability.

Notebook: [`Late_Delivery_Prediction.ipynb`](Late_Delivery_Prediction.ipynb)

## Input

`DataCo_cleaned.csv`, the output of `01_Python_Cleaning/DataCo_Cleaning.ipynb` (download link in that folder's README). The notebook reads it from a local path, so change `DATA_FILE` in the first code cell to where you saved the file.

## Method

1. **One row per order.** The cleaned file has one row per order line. A late order belongs to the whole order, so lines are grouped by `order_id`: 65,752 orders.
2. **Target.** `late = 1` if the delivery status is "Late delivery". Canceled orders are never shipped and are left out: 62,897 valid orders, 57.3% late.
3. **Features known at order time only.** Shipping mode, scheduled days, market, region, country, payment type, customer segment, department, month, day of week, hour, number of items, quantity, sales and discount rate. Columns that reveal the answer are not used (real shipping days, delivery status, shipping date, late delivery risk, delay days).
4. **Split by time.** Train on 2015-2016 (39,950 orders), test on 2017-2018 (22,947 orders). This imitates real use: learn from the past, predict the future.
5. **Models compared.** Logistic regression, decision tree (depth 5) and random forest, with encoding and scaling inside a pipeline fitted on the training data only.
6. **Small model for the app.** A decision tree of depth 3 on two features: shipping mode and order hour. It is easy to explain and can be written as rules.

## Results (small model, test set 2017-2018)

| Measure | Value |
|---|---|
| Baseline (always say "late") | 57.2% accuracy |
| Small model | 72.4% accuracy |
| ROC AUC | 0.774 |
| Late orders: precision / recall | 0.89 / 0.59 |
| On-time orders: precision / recall | 0.62 / 0.91 |

These numbers come from re-running the notebook code on the cleaned data. The random forest and logistic regression scores are not listed here because they were not re-run.

What the model learned:

- Shipping mode carries most of the signal: First Class is always late, Second Class about 80%, Standard Class about 40%.
- Same Day orders placed before 12:00 are on time, and after 12:00 they are late.
- Inside Standard Class, the biggest group, no feature predicts lateness well. The model cannot do much better than the 40% base rate there, so it predicts "on time" for all Standard Class orders and misses part of the late ones (recall for late orders is 0.59).

## Output used by the app

The last notebook step exports:

- `late_risk_predictions.csv`: `order_id`, `late_probability`, `risk_level` (Low, Medium, High), to add as columns in the Google Sheet.
- `late_risk_rules.json`: the probability for each shipping mode before and after 12:00.

The web app does not run the model. The Late risk tab uses these rules, written directly inside `index.html`. See `04_Interactive_Web_App`.

## Limits

- The model only uses information known at order time, so it cannot see the weather, the carrier or stock problems.
- The data is one company's historical orders. The rules may not hold for other data.
