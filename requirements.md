# Project Requirements – Zippto Night Owl 🌙

## 1. Project Overview
Zippto Night Owl is a data analytics project focused on analysing night-time food delivery operations, customer behaviour, operational costs, and profitability.

## 2. Software Requirements

- Python 3.x
- Jupyter Notebook
- MySQL
- Microsoft Power BI Desktop
- Visual Studio Code (optional)

## 3. Python Libraries

Install the required Python packages using:

```bash
pip install pandas numpy scipy matplotlib sqlalchemy mysql-connector-python jupyter
```

### Libraries Used

| Library | Purpose |
|---|---|
| Pandas | Data cleaning and manipulation |
| NumPy | Numerical calculations |
| SciPy | Statistical analysis and hypothesis testing |
| Matplotlib | Data visualization |
| SQLAlchemy | Database connectivity |
| MySQL Connector | MySQL connection |
| Jupyter | Running the analysis notebook |

## 4. Data Requirements

The project uses the following datasets:

- `orders.csv` – Order details
- `customers.csv` – Customer information
- `stores.csv` – Store information
- `riders.csv` – Rider details
- `experiment_assignment.csv` – Experiment group assignments
- `cost_rider_by_hour.csv` – Rider costs by hour
- `cost_sheet.json` – Cost assumptions

## 5. Database Requirements

- MySQL database
- Database connection configured in the Jupyter Notebook
- MySQL username and password
- `MYSQL_PASSWORD` environment variable

## 6. Business Analysis Requirements

The project performs:

1. Data cleaning and preprocessing
2. Duplicate and missing-value handling
3. SQL-based business analysis
4. Night vs Day order comparison
5. Revenue and contribution margin analysis
6. City-wise performance analysis
7. A/B testing and statistical evaluation
8. Customer behaviour analysis
9. Four-week order forecasting
10. Business insights and recommendations

## 7. Power BI Requirements

- Microsoft Power BI Desktop
- Cleaned CSV datasets
- DAX measures
- Power BI dashboard file (`.pbix`)

## 8. Execution Steps

1. Install Python and Jupyter Notebook.
2. Install the required Python libraries.
3. Configure MySQL database credentials.
4. Open `Zippto_Night_Owl.ipynb`.
5. Execute notebook cells in order.
6. Review the generated analysis, charts, and results.
7. Open `powerbi/dashboard.pbix` in Power BI Desktop.
8. Explore the dashboard and business insights.

## 9. Expected Outputs

- Cleaned datasets
- SQL query results
- Business analysis and metrics
- Statistical test results
- Forecasting results
- Data visualizations
- Detailed project report
- Power BI dashboard

## 10. Final Objective

To evaluate the financial and operational performance of night-time food delivery and provide data-driven recommendations for improving profitability and business decisions.
