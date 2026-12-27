# Zippto Night Owl - report

India AI Open, Round 2, Data Analyst (Build). Dataset v1.1.

**Live dashboard:** Streamlit app, run locally at http://127.0.0.1:8501 (`dashboard/dashboard.py`).
*(After you deploy it, put the public link here: it must be public for submission.)*
**Code:** `Zippto_Night_Owl.ipynb` (one notebook: cleaning, SQL answers, M1, M2, M4, bonus, charts, report PDF, Power BI pack), `answers.sql` / `answers.csv` (the 12 answers with queries), `dashboard/dashboard.py` (Streamlit app), `powerbi/` (Power BI data, DAX measures and build guide).

---

## 0. The decision in one line

**Night delivery loses money at the current store footprint and the free-delivery subsidy makes it worse.**
Since launch, night orders have a contribution margin of **-Rs 21.52 per order** (day: +Rs 97.17). The per-order
operations are profitable (+Rs 48.71 before the fixed night store cost); the loss comes from **Rs 2,300 per
night-enabled store per night** at 32.7 night orders per store-night against a break-even of 47.2.
Free delivery raises night orders per user by +14.85% but lowers margin per user by Rs 19.17, and the lift
decays from +36.6% (week 9) to about 0% (week 16). The "nights build a habit" claim is not supported.

---

## 1. M1 - Data quality

Rules used (from `questions.md`): keep **delivered, non-test** orders; remove duplicate `order_id` rows;
fix city spellings; convert mixed UTC/IST timestamps to IST; keep refunds as separate negative rows linked by
`order_id`.

| Issue | Rows before | Rows after | Fix |
|---|---:|---:|---|
| Raw order rows | 340,249 | **316,981** | Keep delivered, non-test orders only |
| Duplicate `order_id` rows | 3,702 | 0 | `drop_duplicates(order_id, keep='first')` |
| UTC timestamps (`legacy_pos`, suffix `Z`) | 102,224 | 0 | Converted from UTC to Asia/Kolkata IST; `app` rows were already IST |
| City spelling variants | 101,238 (after dedupe) | 0 | 13 spellings mapped to 4 cities; 0 unknown |
| Test orders (after dedupe) | 900 | 0 | Excluded `is_test = True` (870 were DELIVERED, 30 cancelled/refunded) |
| Cancelled orders (after dedupe) | 8,691 | 0 | Excluded `status = CANCELLED` |
| Refund rows (after dedupe) | 10,005 | kept separately | Matched to original order by dropping the `-R` suffix (10,005 of 10,005 matched) |
| Delivered non-test orders | 316,981 | 316,981 | Analysis table (all 16 weeks) |

**Duplicates.** 3,702 order IDs appear twice (7,404 rows). 1,133 rows are exact copies. In the duplicate groups
**no transaction field conflicts** after timestamp normalisation (customer, store, rider, status, GMV, discount,
delivery fee, promised/delivered minutes, is_test), so keeping the first row is safe.

**City spellings.** 13 spellings found. Fix map: `bengaluru / bangalore / BLR -> Bengaluru`,
`mumbai / Bombay -> Mumbai`, `gurugram / Gurgaon -> Gurugram`, `hyderabad / Hyd -> Hyderabad`.

| City before | Rows | City after | Rows |
|---|---:|---|---:|
| Bengaluru | 80,300 | Bengaluru | 107,135 |
| Mumbai | 72,839 | Mumbai | 97,030 |
| Gurugram | 42,640 | Gurugram | 56,772 |
| Hyderabad | 42,111 | Hyderabad | 56,044 |
| Bombay | 15,687 | | |
| mumbai | 15,577 | | |
| bengaluru | 11,624 | | |
| Bangalore | 11,578 | | |
| BLR | 11,501 | | |
| Gurgaon | 9,228 | | |
| gurugram | 9,088 | | |
| hyderabad | 9,041 | | |
| Hyd | 9,035 | | |

**UTC vs IST - why this matters for a midnight window.** 102,224 raw rows (30.0%; 101,137 after dedupe) come from
`legacy_pos` with `Z` timestamps in UTC. A night order at **00:30 IST on 5 Oct** is stamped **19:00 UTC on 4 Oct**.
If those rows are read as IST, the order moves out of the night window and before the since-launch line:
night orders since launch would be **23,837 instead of 29,343** and night share **13.73% instead of 16.89%**.
Rule applied: `legacy_pos` = UTC, `app` = already IST.

**Refunds.** Refund rows are negative `gmv` rows with `status = REFUNDED` and `order_id` ending in `-R`.
All 10,005 refund rows match an original delivered order. Refund GMV is attached to the original order:
`net_gmv = gmv + refund_gmv` (refund_gmv is negative).

**Counts before and after:**

```
raw rows                    340,249
after removing duplicates   336,547
delivered, non-test orders  316,981
```
No duplicate `order_id`, no missing city left in the cleaned table. Cost check: CM recomputed from components
matches the stored `cm` (max difference 8.5e-14).

---

## 2. M2 - Unit economics

Contribution margin per order = net revenue - rider cost - packaging - night store cost.
Net revenue = 22% of (GMV - discount) + delivery fee. Rider cost by hour: Rs 58 (00-03), Rs 42 (04-05, 22-23),
Rs 34 (06-21). Packaging Rs 7. Night store cost Rs 2,300 per night-enabled store per night since launch
(16 stores x 56 nights = 896 store-nights, Rs 20,60,800 in total, spread over that store-night's orders;
no empty store-nights exist in the data).

### CM build per order, since launch

| | Night (00-03) | Day |
|---|---:|---:|
| Orders | 29,343 | 144,383 |
| GMV per order (AOV) | 475.08 | 575.30 |
| Net revenue per order | 113.71 | 138.99 |
| Rider cost per order | -58.00 | -34.81 |
| Packaging per order | -7.00 | -7.00 |
| Night store cost per order | -70.23 | 0.00 |
| **Contribution margin per order** | **-21.52** | **+97.17** |

### By hour band (since launch, all cities)

| Hour band | Band | Orders | AOV | CM per order | CM total | On-time % |
|---|---|---:|---:|---:|---:|---:|
| 00-03 | night | 29,343 | 475.08 | **-21.52** | -6,31,513 | 80.31 |
| 04-05 | day | 0 | - | - | - | - |
| 06-21 | day | 129,727 | 575.28 | 97.98 | 1,27,10,941 | 66.50 |
| 22-23 | day | 14,656 | 575.48 | 90.02 | 13,19,373 | 67.34 |

![CM per order by hour band](charts/m2_cm_by_hour_band.png)

### By city and band (since launch)

| City | Band | Orders | AOV | CM per order | CM total |
|---|---|---:|---:|---:|---:|
| Bengaluru | night | 10,070 | 477.32 | -1.77 | -17,816 |
| Mumbai | night | 8,973 | 472.94 | -9.41 | -84,422 |
| Gurugram | night | 5,239 | 471.39 | -50.65 | -2,65,380 |
| Hyderabad | night | 5,061 | 478.21 | -52.14 | -2,63,896 |
| Bengaluru | day | 48,679 | 574.42 | 96.98 | 47,21,095 |
| Mumbai | day | 44,353 | 575.08 | 97.14 | 43,08,567 |
| Gurugram | day | 25,770 | 577.50 | 97.63 | 25,15,802 |
| Hyderabad | day | 25,581 | 575.15 | 97.14 | 24,84,849 |

![CM per order by city and band](charts/m2_cm_by_city_band.png)

### Are night orders margin-positive?

**No, not fully loaded.** Night orders earn **+Rs 48.71 per order** before the fixed night store cost
(net revenue - rider - packaging), but the night store cost adds **Rs 70.23 per order**, so fully loaded CM is
**-Rs 21.52 per order** (-Rs 6.32 lakh over the 8 launch weeks). **All four cities are negative.**
Break-even needs **47.2 night orders per store-night** (Rs 2,300 / Rs 48.71); the actual average is
**32.7**. Bengaluru (35.9) and Mumbai (33.9) are close; Hyderabad (19.4) and Gurugram (19.9) are far.
Day orders are strongly positive (+Rs 97.17 per order).

---

## 3. M3 - The 12 business questions

Answers are stored with their SQL in the MySQL table `answers` and in `answers.csv` / `answers.sql`.
Full SQL is in `answers.sql` and in the notebook. `Night` = 00:00-04:00 IST; `since launch` = 28 Sep 2026, 00:00 IST;
all on cleaned delivered orders.

| # | Question | Answer | Query (see `answers.sql` for full text) |
|---|---|---|---|
| Q1 | Delivered orders after cleaning (16 weeks) | **316,981** | `SELECT COUNT(*) FROM orders` |
| Q2 | Net GMV by city since launch (ranked) | **Bengaluru 3,21,23,772; Mumbai 2,91,64,027; Gurugram 1,70,17,373; Hyderabad 1,68,15,853** | `SELECT city, SUM(net_gmv) ... GROUP BY city ORDER BY 2 DESC` |
| Q3 | Share of orders since launch that are night orders | **16.89%** | `100 * SUM(band='night') / COUNT(*)` |
| Q4 | AOV night vs day since launch | **night 475.08; day 575.30** | `AVG(gmv) ... GROUP BY band` |
| Q5 | On-time % night vs day since launch | **night 80.31%; day 66.58%** | `100 * AVG(on_time) ... GROUP BY band` |
| Q6 | Contribution margin per order night vs day since launch | **night -21.52; day +97.17** | `AVG(cm) ... GROUP BY band` |
| Q7 | City with the most negative CM per night order | **Hyderabad -52.14** (then Gurugram -50.65, Mumbai -9.41, Bengaluru -1.77) | `AVG(cm) ... band='night' GROUP BY city ORDER BY 2` |
| Q8 | Night repeat rate (customers with >=1 night order since launch who placed >=2) | **85.72%** | `SUM(n>=2)/COUNT(*)` over per-customer counts |
| Q9 | Refund rate (refunded GMV as % of GMV) night vs day since launch | **night 2.72%; day 1.81%** | `100 * SUM(-refund_gmv)/SUM(gmv) ... GROUP BY band` |
| Q10 | Duplicate order rows removed | **3,702** | `SELECT duplicate_rows_removed FROM audit` |
| Q11 | Raw rows with UTC timestamps | **102,224** | `SELECT utc_raw_rows FROM audit` |
| Q12 | Night orders per assigned user, free_delivery vs control, since launch, % lift | **free_delivery 0.7467; control 0.6501; lift +14.86%** (21,098 vs 20,902 users) | per-customer counts joined to `experiment_assignment` |

---

## 4. M4 - Experiment readout: free delivery vs control

**Design.** 42,000 customers are assigned: 21,098 free_delivery, 20,902 control (split balance p = 0.34).
Night delivery only exists from launch (week 9), so there are no pre-launch night orders.

**Randomisation check (pre-launch day behaviour).**

| Check | free_delivery | control | Diff (95% CI) | p |
|---|---:|---:|---|---:|
| Assigned users | 21,098 | 20,902 | 196 (size test) | 0.34 |
| Pre-launch day orders per user | 3.408 | 3.414 | -0.007 (-0.065 to 0.052) | 0.83 |
| Pre-launch day AOV (Rs) | 575.71 | 577.87 | -2.16 (-5.01 to 0.69) | 0.14 |

The groups are balanced on pre-launch day frequency and AOV. No randomisation problem found.

**Effects since launch (night orders, unless stated).**

| Metric | free_delivery | control | Diff (95% CI) | Lift | p |
|---|---:|---:|---|---:|---:|
| Conversion: % users with >=1 night order | 21.53% | 21.18% | +0.35 pp (-0.43 to +1.14) | +1.67% | 0.38 |
| **Frequency: night orders per assigned user** | **0.7467** | **0.6501** | **+0.0966 (+0.067 to +0.126)** | **+14.85%** | **<0.001** |
| AOV of night orders (Rs) | 475.54 | 474.54 | +0.99 (-4.19 to +6.18) | +0.21% | 0.71 |
| AOV of day orders (Rs) | 576.54 | 574.03 | +2.51 (-0.30 to +5.32) | +0.44% | 0.08 |
| Variable margin per night order (Rs) | 37.26 | 61.99 | **-24.73 (-25.86 to -23.59)** | - | <0.001 |
| CM per night order incl. store cost (Rs) | -32.91 | -8.31 | -24.60 (-25.89 to -23.31) | - | <0.001 |
| Night GMV per assigned user (Rs) | 355.09 | 308.51 | +46.57 | +15.10% | - |
| Night CM per assigned user (Rs) | -24.58 | -5.41 | **-19.17** | - | - |

![Experiment groups](charts/m4_groups.png)

**Reading.** Free delivery did **not** bring significantly more users into night ordering (conversion +1.67%,
p = 0.38) and did **not** change AOV (p = 0.71). It only made existing night users order more often
(+14.85%, p < 0.001). Because the delivery fee is waived, net revenue per night order drops: variable margin
per order is Rs 24.73 lower. Margin per assigned user is **Rs 19.17 worse** in free_delivery
(-24.58 vs -5.41). The group gave away Rs 4.06 lakh more night margin to buy Rs 46.57 more GMV per user.

**Novelty check (lift in night orders per user by week, 95% CI).**

| Week | Free delivery per user | Control per user | Lift | 95% CI |
|---:|---:|---:|---:|---|
| 9 | 0.108 | 0.079 | +36.6% | +29.3% to +43.9% |
| 10 | 0.100 | 0.079 | +27.2% | +19.9% to +34.5% |
| 11 | 0.095 | 0.085 | +12.0% | +4.7% to +19.4% |
| 12 | 0.090 | 0.079 | +14.4% | +7.0% to +21.8% |
| 13 | 0.088 | 0.080 | +10.2% | +2.7% to +17.7% |
| 14 | 0.092 | 0.081 | +12.5% | +5.1% to +19.9% |
| 15 | 0.088 | 0.082 | +7.5% | -0.1% to +15.0% |
| 16 | 0.084 | 0.084 | -0.0% | -7.5% to +7.4% |

![Novelty lift by week](charts/m4_novelty_lift.png)

The lift decays over the 8 weeks: weeks 9-12 average **+22.4%**, weeks 13-16 average **+7.5%**, and the weekly
difference trends down by **-0.0034 orders per user per week (p = 0.0018)**. The week-16 lift is about zero.
This is a **novelty effect**, not a new habit.

---

## 5. M5 - Dashboard

**Tool:** Streamlit (`dashboard/dashboard.py`), one of the tools the brief allows (Power BI, Looker Studio,
Metabase, Tableau Public or Streamlit). **Power BI was tried and did not work here** (see M7). A ready
Power BI pack is in `powerbi/`: CSV tables (`powerbi/data/`), DAX measures (`measures.dax`) and a step-by-step
build guide (`POWERBI_GUIDE.md`), made by the notebook.

- Local URL: http://127.0.0.1:8501 (running now).
- Public link: deploy this folder to Streamlit Community Cloud after you push it to GitHub, then put the link
  at the top of this report.

**What it shows (brief M5):**

- KPI cards: **orders, GMV, AOV, CM per order, repeat rate (night), on-time %**, plus net GMV in view.
- **Filters:** city, hour band (night/day), week slider, experiment group (free_delivery / control /
  not_assigned), since-launch toggle.
- **Tabs:** Overview (weekly orders, net GMV by city, AOV and CM by band, night vs day table);
  Unit economics (M2 tables, CM build per order, hour-by-hour); Cities & drill-down
  (**city -> store -> weekly trend**); Experiment (M4 table, novelty chart by week); Forecast (4-week night
  demand); Answers (12 questions with SQL); Ask the data (rules-based helper); Data (filtered rows, CSV
  download, M1 audit numbers, stores).
- **Data source:** cleaned CSV exports of the MySQL tables in `dashboard/data/`
  (`orders`, `stores`, `store_nights`, `experiment_assignment`, `audit`, `answers`), plus the report tables in
  `report/tables/`. The same CSVs can be loaded in Power BI Desktop with Get Data -> Text/CSV.

---

## 6. M6 - CFO memo (1 page)

**Decision: stop losing money on nights. Do not expand the night store footprint, and end the free
night-delivery offer. Keep night delivery only in the two cities close to break-even, on a smaller store set.**

**Evidence**

1. **Nights lose cash because of fixed store cost, not delivery cost.** Since launch, 29,343 night orders
   have CM of **-Rs 21.52 per order** (-Rs 6.32 lakh), against **+Rs 97.17** per day order. Each night order
   earns Rs 48.71 before the fixed night store cost and Rs 70.23 after it. We pay Rs 2,300 per
   night-enabled store per night at 32.7 orders per store-night. Break-even is 47.2 orders per store-night.
   The reddest cities are Hyderabad (-Rs 52.14 per night order) and Gurugram (-Rs 50.65);
   Bengaluru (-Rs 1.77) and Mumbai (-Rs 9.41) are close to break-even.
2. **Free delivery buys frequency, not demand, and destroys margin.** Free delivery lifts night orders
   per assigned user by +14.85% (0.7467 vs 0.6501, p < 0.001), but not conversion (+1.67%, p = 0.38) and not
   AOV (+0.21%, p = 0.71). Waiving the fee cuts margin per night order by Rs 24.73. Margin per assigned user
   is Rs 19.17 worse (-24.58 vs -5.41). The group gave away Rs 4.06 lakh of night margin.
3. **The habit argument is weak.** The free-delivery lift falls from +36.6% in week 9 to about 0% in week 16
   (trend p = 0.0018). Night orders themselves trend down: 3,946 in week 9 to 3,538 in week 16, and the
   forecast is 3,436 -> 3,281 over the next 4 weeks (-51.6 orders per week, R = -0.84, p = 0.009).
   Repeat rate is high (85.72%), but repeat users still lose money per order at night.

**Actions**

- Pause night delivery in Hyderabad and Gurugram (or cut night-enabled stores there from 4 to 1-2).
- In Bengaluru and Mumbai, cut night-enabled stores until each open store-night has >= 47 orders, or
  negotiate the Rs 2,300 fee down.
- End the free night-delivery subsidy. If growth wants to keep it, limit it to first night order only.

**Risks**

- Only 8 post-launch weeks; seasonality, exam/festival weeks and city mix could change night demand.
- Night habits may build later; cutting stores could slow future growth in the cities we pause.
- Store cost allocation is per store-night with the data as given; if stores share riders or rent
  differently, the break-even moves.
- AOV at night is Rs 100 lower than day; a night bundle or minimum order value could close part of the gap.
- Forecast is a simple linear trend on 8 weekly points; treat the numbers as direction, not certainty.

---

## 7. M7 - AI judgment

**Where AI helped.** Writing the cleaning pipeline and the 12 SQL queries, building the MySQL tables and the
notebook, building the Streamlit dashboard and the charts, computing the t-tests / confidence intervals and
reading the results into this report. AI was fast at turning the brief into code and at spotting the
pattern in the experiment data (frequency up, margin down, lift decaying).

**How I checked it.**
- Every one of the 12 SQL answers was recomputed independently in pandas on the cleaned table: **12 of 12
  matched**.
- The CM formula was checked against its components on all 316,981 rows (max difference 8.5e-14).
- Store cost total tied to the source: 16 night-enabled stores x 56 nights x Rs 2,300 = Rs 20,60,800.
- M1 counts were recomputed from the raw CSV and cross-checked with `audit` and the notebook.
- Experiment tests: Welch t-tests and proportion z-tests with 95% CI, re-run after the conversion-lift bug
  fix; results match the dashboard output.
- The dashboard was run under Streamlit's test runner: 0 exceptions, 8 tabs.

**Where AI was wrong.**
1. **Conversion lift was first computed as +10,066.75%** (a double x100 in the lift formula). The correct
   value is **+1.67%**. I caught it by reading the output table before writing the report and fixed the code.
2. **The Power BI project (`.pbip`) I generated did not open in Power BI Desktop.** Tried several times:
   direct launch failed ("Can't start Power BI Desktop"), loading from the app failed ("Failed to load the
   report") with the MySQL connector, and the CSV rewrite was not verified either. The brief allows
   Streamlit, so the dashboard is Streamlit; the CSV exports in `dashboard/data/` can still be loaded in
   Power BI Desktop with Get Data -> Text/CSV.
3. **The 4-week forecast first labelled the forecast weeks 8-11** (wrong offset) instead of 17-20. Fixed
   before the report was written.

---

## 8. Bonus

**Do night users order more during the day too? No.**
8,968 customers placed a night order since launch; 31,366 did not. Since launch, night users place
**6.89 day orders per user** vs **7.20** for other users (diff -0.31, 95% CI -0.44 to -0.18, p < 0.001).
Before launch the same users already placed slightly fewer day orders (3.45 vs 3.58, diff -0.13,
p < 0.001). Night users are not heavier day users; the daytime habit did not grow.

**4-week night demand forecast.** Linear trend fitted on the 8 post-launch weeks (weeks 9-16), 95%
prediction interval.

| Week | All cities | 95% PI | Bengaluru | Mumbai | Gurugram | Hyderabad |
|---:|---:|---|---:|---:|---:|---:|
| 17 | 3,436 | 3,162 - 3,710 | 1,148 | 1,075 | 633 | 580 |
| 18 | 3,384 | 3,091 - 3,678 | 1,123 | 1,065 | 628 | 568 |
| 19 | 3,332 | 3,017 - 3,648 | 1,098 | 1,055 | 623 | 556 |
| 20 | 3,281 | 2,942 - 3,620 | 1,073 | 1,045 | 619 | 544 |

Trend: **-51.6 night orders per week** (R = -0.84, p = 0.009). City slopes: Bengaluru -24.7, Hyderabad -11.8,
Mumbai -10.3, Gurugram -4.8 night orders per week.

![Weekly night orders and forecast](charts/bonus_forecast.png)

**"Ask the data" chat.** A rules-based tab in the dashboard matches a typed question to the verified answers
and report tables (e.g. "net gmv by city", "experiment lift", "forecast"). It is not an LLM chat; it answers
only from verified results so it cannot make up numbers.

---

## Appendix A - Definitions and method notes

- **Cleaned table:** `orders` in MySQL and `dashboard/data/orders.csv`: delivered, non-test
  orders, duplicate `order_id` removed, city names fixed, timestamps in IST. 316,981 rows.
- **Night:** hour of `ts_ist` in 0, 1, 2, 3. **Day:** the rest (hour 4-23; 04-05 has no delivered orders).
- **Since launch:** `ts_ist >= 2026-09-28 00:00`. Week 1 starts 2026-08-03; launch is week 9.
- **Net GMV:** GMV plus refund GMV (refunds are negative rows linked by `order_id` to the original order).
- **Net revenue:** 0.22 x (GMV - discount) + delivery fee.
- **Rider cost:** from `cost_rider_by_hour.csv`: hour 0-3 Rs 58, hour 4-5 and 22-23 Rs 42, hour 6-21 Rs 34.
- **Packaging:** Rs 7 per order. **Night store cost:** Rs 2,300 per night-enabled store per night from
  28 Sep 2026 to 22 Nov 2026 (896 store-nights), spread over the orders of that store-night.
- **On-time:** `delivered_minutes <= promised_minutes` (`on_time = 1`).
- **Statistics:** Welch t-test for means (night orders per user, AOV, margin, day orders), two-sided
  proportion z-test for conversion, 95% confidence intervals; binomial test for the group-size split;
  OLS trend on weekly values for novelty and forecast. Computed with SciPy; see the notebook (M1-M4 cells).

## Appendix B - Files

| File | What it is |
|---|---|
| `Zippto_Night_Owl.ipynb` | Full executed notebook: data check, cleaning, cost model, MySQL load, 12 SQL answers, M1 audit, M2 unit economics, M4 experiment stats, bonus forecast, charts, report PDF, Power BI pack |
| `answers.csv`, `answers.sql` | Answer table: 12 answers with their SQL |
| `report/report.md`, `report/Zippto_Night_Owl_Report.pdf` | This report |
| `report/tables/`, `report/charts/` | All tables and charts used here |
| `report/metrics.json` | Numbers behind the report (written by the notebook) |
| `dashboard/dashboard.py` | Streamlit dashboard (M5) |
| `dashboard/data/` | Cleaned CSV exports of the MySQL tables (used by the dashboard) |
| `powerbi/` | Power BI pack: CSV tables, DAX measures, build guide |
| `1797833337810-zippto_night_owl_v1.1/` | Source dataset (unchanged) |

**Reproduce:** open `Zippto_Night_Owl.ipynb` and run all cells. Cells 1-22 need MySQL and the
`MYSQL_PASSWORD` environment variable (cleaning load and the 12 SQL answers). The M1-M4 and bonus cells,
the chart cell, the PDF cell and the Power BI cell read the CSV files and need no MySQL.
For the Streamlit dashboard: `streamlit run dashboard.py` from the `dashboard` folder.
