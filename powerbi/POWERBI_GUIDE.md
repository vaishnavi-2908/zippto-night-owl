# Power BI dashboard - build guide (Zippto Night Owl)

The data and measures in this folder are ready. Follow these steps in Power BI Desktop.

## 1. Load the data
Power BI Desktop -> **Home -> Get Data -> Text/CSV**. Load each file from `powerbi/data/`:

| File | Use |
|---|---|
| `fact_orders.csv` | Cleaned delivered orders: 1 row per order, IST time, GMV, costs, CM, hour band, week, experiment group |
| `dim_dates.csv` | Date table (week_no, month, since-launch flag) |
| `dim_stores.csv` | Store list |
| `dim_customers.csv` | Customer list |
| `dim_store_nights.csv` | Night-enabled store-nights and their order counts |
| `experiment_assignment.csv` | Each assigned user's experiment group |
| `answers.csv` | The 12 business question answers with their SQL |
| `forecast_night_orders.csv` | 4-week night order forecast (weeks 17-20) |

In the preview window click **Transform Data** only if the column types are wrong; otherwise click **Load**.

## 2. Model and relationships
Model view (left icon, third):

1. Select `dim_dates`, then **Table tools -> Mark as date table -> date**.
2. Drag relationships (many-to-one, single direction):
   - `fact_orders[order_date]` -> `dim_dates[date]`
   - `fact_orders[store_id]` -> `dim_stores[store_id]`
   - `fact_orders[customer_id]` -> `dim_customers[customer_id]`
   - `dim_store_nights[store_id]` -> `dim_stores[store_id]`
   - `dim_store_nights[night_date]` -> `dim_dates[date]`
3. Do not relate `experiment_assignment` or `answers` to other tables. `fact_orders[experiment_group]` is already in the fact table.

## 3. Add the measures
- **Home -> New table**, formula: `Measures = ROW("x", 0)`.
- Open `powerbi/measures.dax`. For each measure: select the `Measures` table, click **Home -> New measure**, paste one measure (name + formula), press Enter.
- Check the numbers against the report: Total Orders = 316,981; GMV = Rs 179,631,206; AOV = Rs 566.69; CM per Order = Rs 86.32; Night Repeat Rate % = 85.72%; On-time % = 67.82%.

## 4. Report pages (M5)
Create 4 pages. Add **Slicers** on page 1: `dim_stores[city]` (or fact city), `fact_orders[band]`, `dim_dates[week_no]`, `fact_orders[experiment_group]`, `fact_orders[since_launch]`.
Use **Edit interactions** so each slicer filters the visuals you want.

**Page 1 - Overview**
- 6 Card visuals: `[Total Orders]`, `[GMV]`, `[AOV]`, `[CM per Order]`, `[Night Repeat Rate %]`, `[On-time %]`.
- Line chart: `dim_dates[week_no]` vs `[Total Orders]`, legend `fact_orders[band]`.

**Page 2 - Unit economics (M2)**
- Clustered column chart: `fact_orders[hour]` (or a calculated hour-band column) vs `[CM per Order]`.
- Matrix: rows `fact_orders[city]`, columns `fact_orders[band]`, value `[CM per Order]`, `[Total Orders]`, `[AOV]`, `[Store Cost]`.
- Card: `[Night CM per Order]` and `[Day CM per Order]`.

**Page 3 - Cities and drill-down**
- Bar chart: `dim_stores[city]` vs `[GMV]`; then add `dim_stores[store_name]` to the drill axis, then `dim_dates[week_no]`. Turn on drill-down (double arrow on the visual header) to go city -> store -> week.
- Table: `dim_stores[city]`, `dim_stores[store_name]`, `[Total Orders]`, `[GMV]`, `[AOV]`, `[CM per Order]`, `[On-time %]`.

**Page 4 - Experiment (M4) and answers (M3)**
- Cards: `[Assigned Users Free Delivery]`, `[Assigned Users Control]`, `[Night Orders per User Free Delivery]`, `[Night Orders per User Control]`, `[Free Delivery Lift %]`.
- Clustered bar: `fact_orders[experiment_group]` vs `[Night Orders per User Free Delivery]`, `[Night Orders per User Control]` (use two card visuals with the measures).
- Table: `answers.csv` (`question`, `question_text`, `answer`) for the 12 answers.
- Line chart: `dim_dates[week_no]` vs `[Night Orders per User Free Delivery]` and `[Night Orders per User Control]` to show the novelty effect.
- Table or line chart: `forecast_night_orders.csv` (`week_no`, `city`, `night_orders_forecast`, `pi_low`, `pi_high`).

## 5. Publish and get a public link
1. Save the file as `Zippto_Night_Owl.pbix` in this folder.
2. **Home -> Publish** -> choose your workspace (needs a free Microsoft or Power BI account).
3. In the browser (app.powerbi.com), open the report -> **File -> Embed report -> Publish to web (public)**. Copy the public link. Put that link in the report (M5) and in README.md.
4. If "Publish to web" is blocked by your tenant or account, share the report from **File -> Embed report -> Publish to web** alternative: share the published report and take the link, or use **File -> Export -> PDF** as a fallback. Streamlit (`dashboard/dashboard.py`) is already working as a second live dashboard.
