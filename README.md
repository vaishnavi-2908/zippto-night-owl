# Zippto Night Owl 🌙

**End-to-end data analytics project | India AI Open – Round 2, Data Analyst (Build)**

Zippto Night Owl analyses the business performance of a food-delivery platform's night-delivery service. The project combines data cleaning, SQL-based business analysis, unit economics, A/B experiment evaluation, forecasting, and a Power BI dashboard pack to understand whether night delivery is operationally and financially sustainable.

## Business Objective

Evaluate the performance of night delivery (00:00–04:00 IST) after its launch on **28 September 2026**, compare it with daytime operations, and assess whether a free-delivery experiment improves customer behaviour without harming profitability.

## Key Findings

- **316,981** delivered, non-test orders remained after data cleaning across the 16-week dataset.
- Night orders represented **16.89%** of orders since launch.
- Night contribution margin was **-₹21.52 per order**, compared with **+₹97.17** for day orders.
- **Hyderabad (-₹52.14)** had the most negative contribution margin per night order, followed by Gurugram (-₹50.65).
- The free-delivery group placed **0.7467 night orders per assigned user**, compared with **0.6501** in the control group — a **14.85% lift** in order frequency.
- However, free delivery reduced night contribution margin per assigned user by **₹19.17**. The frequency lift also declined over the experiment and was approximately zero by week 16.
- The analysis estimates a break-even requirement of **47.2 night orders per store-night**, compared with an observed average of **32.7**.

**Overall conclusion:** Night delivery was loss-making at the current store footprint during the analysed period. The free-delivery subsidy increased order frequency but worsened margin, so the analysis does not support continuing the subsidy in its existing form.

## Project Workflow

1. **Data inspection and cleaning**
   - Inspected raw orders, duplicates, missing values, city-name variations, timestamps, test orders, and refund records.
   - Removed duplicate order IDs and excluded cancelled and test orders from the delivered-order analysis.
   - Standardised city names and converted UTC timestamps to IST.
   - Kept refunds as separate negative rows and linked them to their original orders.

2. **SQL analysis**
   - Loaded cleaned data into MySQL.
   - Wrote SQL queries to answer the 12 business questions.
   - Saved the answers and corresponding queries in `answers.csv` and `answers.sql`.

3. **Unit economics**
   - Calculated net revenue and contribution margin using delivery revenue, rider costs, packaging costs, and night-store costs.
   - Compared night and day performance by hour band and city.

4. **Experiment analysis**
   - Compared free-delivery and control groups.
   - Evaluated conversion, order frequency, average order value, and contribution margin.
   - Used statistical tests and confidence intervals to assess the results.
   - Checked how the experiment lift changed week by week.

5. **Forecasting and reporting**
   - Built a four-week forecast of night orders using a linear trend.
   - Generated analysis tables, charts, a Markdown report, and a PDF report.

6. **Power BI**
   - Prepared fact and dimension tables, DAX measures, and a dashboard build guide.
   - Included the Power BI project file in `powerbi/dashboard.pbix`.

## Tools & Technologies

- **Python:** Pandas, NumPy, SciPy, Matplotlib
- **SQL:** MySQL
- **Notebook:** Jupyter Notebook
- **Business Intelligence:** Microsoft Power BI, DAX
- **Other:** SQLAlchemy, MySQL Connector/Python

## Repository Structure

```text
zippto-night-owl/
│
├── Zippto_Night_Owl.ipynb          # Main analysis notebook
├── answers.csv                     # 12 business-question answers
├── answers.sql                     # SQL queries used for the answers
├── requirements.txt                # Python dependencies
│
├── 1797833337810-zippto_night_owl_v1.1/
│   ├── orders.csv                   # Raw order data
│   ├── customers.csv                # Customer data
│   ├── stores.csv                   # Store data
│   ├── riders.csv                   # Rider data
│   ├── experiment_assignment.csv    # Experiment group assignments
│   ├── cost_sheet.json              # Cost assumptions
│   ├── cost_rider_by_hour.csv       # Rider cost by hour
│   └── questions.md                # Business questions and definitions
│
├── report/
│   ├── report.md                    # Detailed analysis report
│   ├── Zippto_Night_Owl_Report.pdf  # PDF version of the report
│   ├── metrics.json                 # Analysis metrics
│   ├── charts/                      # Generated charts
│   └── tables/                      # Supporting result tables
│
├── powerbi/
│   ├── dashboard.pbix               # Power BI report file
│   ├── measures.dax                 # DAX measures
│   ├── POWERBI_GUIDE.md              # Dashboard setup guide
│   ├── layout_guide.png             # Dashboard layout reference
│   └── data/                        # Power BI fact and dimension tables
│
└── dashboard/
    └── data/                        # Cleaned data exports for dashboard use
```

## Getting Started

### 1. Clone the repository

```bash
git clone <your-repository-url>
cd zippto-night-owl
```

### 2. Create and activate a virtual environment (recommended)

```bash
python -m venv .venv
```

Windows:

```bash
.venv\Scripts\activate
```

macOS / Linux:

```bash
source .venv/bin/activate
```

### 3. Install dependencies

```bash
pip install -r requirements.txt
```

### 4. Explore the notebook

Open `Zippto_Night_Owl.ipynb` in Jupyter Notebook or JupyterLab and run the cells in order.

```bash
jupyter notebook
```

**MySQL note:** The notebook's MySQL loading and SQL-analysis sections require a running MySQL instance, the required database setup, and a `MYSQL_PASSWORD` environment variable. Configure the database connection in the notebook for your own environment before running those sections. The report, generated result files, and Power BI data pack are also included for reviewing the completed analysis without rerunning the database workflow.

### 5. Open the Power BI report

Open `powerbi/dashboard.pbix` in Power BI Desktop. If you need to rebuild the report or reconnect the data, follow `powerbi/POWERBI_GUIDE.md` and load the CSV files from `powerbi/data/`.

## Business Definitions

- **Night orders:** Orders placed from 00:00 to 04:00 IST; the analysis uses hours 00, 01, 02, and 03.
- **Day orders:** All other hours.
- **Since launch:** Orders placed on or after 28 September 2026, 00:00 IST.
- **Net GMV:** GMV plus the linked refund GMV (refund values are negative).
- **Net revenue:** 22% of (GMV − discount) + delivery fee.
- **Contribution margin:** Net revenue − rider cost − packaging cost − allocated night-store cost.
- **On-time delivery:** Delivered within the promised delivery time.

## Main Deliverables

| Deliverable | Location |
|---|---|
| Complete Python analysis | `Zippto_Night_Owl.ipynb` |
| SQL business answers | `answers.csv`, `answers.sql` |
| Detailed report | `report/report.md` |
| PDF report | `report/Zippto_Night_Owl_Report.pdf` |
| Analysis charts and tables | `report/charts/`, `report/tables/` |
| Power BI dashboard | `powerbi/dashboard.pbix` |
| Power BI measures and instructions | `powerbi/measures.dax`, `powerbi/POWERBI_GUIDE.md` |

## Notes

- The analysis follows the definitions and assumptions provided with the source dataset.
- The forecast is based on the eight post-launch weekly observations and should be treated as directional rather than certain.
- The repository archive provided for this README contains the Power BI data pack and `.pbix` file. It does **not** contain `dashboard/dashboard.py`, although the report references a Streamlit dashboard implementation. A runnable Streamlit app is therefore not documented as an available deliverable here.
- The report records that the Power BI build was not fully verified in the original working environment. The included `.pbix` file is provided as part of the repository; use the accompanying guide and CSV data to inspect or rebuild the report if needed.

---

*This project demonstrates practical data analytics across data preparation, SQL querying, business metrics, experimentation, statistical analysis, forecasting, and business intelligence reporting.*
