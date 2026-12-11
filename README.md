# Olist E-Commerce Business Analytics Project

**End-to-End Business Analytics | Python | PostgreSQL | SQL | Power BI**

## Project Overview
This project analyses the Olist Brazilian E-Commerce Public Dataset to understand marketplace sales, customer behaviour, product and seller performance, payment patterns, customer satisfaction and delivery operations.

The workflow covers data exploration and preparation in Python, relational database development and SQL analysis in PostgreSQL, statistical analysis, Power BI semantic modelling and six interactive dashboard pages.

## Business Objectives
- Evaluate sales trends, order volumes and product-category performance.
- Understand purchase frequency, repeat customers and RFM segments.
- Examine payment methods, payment values and instalment patterns.
- Evaluate customer satisfaction and review-score patterns.
- Assess delivery performance and geographical differences.
- Translate findings into practical business recommendations.

## Dataset
Source: [Olist Brazilian E-Commerce Public Dataset – Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

The source contains nine core datasets covering customers, orders, order items, products, sellers, payments, reviews, geolocation and category translation. The source data is not redistributed in this repository; see `02_Data/README.md`.

## Tools
| Tool | Use |
|---|---|
| Python, Pandas, NumPy | Data profiling, cleaning and EDA |
| Matplotlib, Seaborn | Exploratory visualisation |
| PostgreSQL | Relational database |
| SQL | Data validation, KPI calculations and business analysis |
| Statistical methods | Testing associations and differences in the observed data |
| Power BI, DAX | Semantic modelling, measures and interactive dashboards |
| GitHub | Version control and portfolio publication |

## Project Workflow
1. Business understanding and analytical objectives.
2. Data collection, profiling and data-quality assessment.
3. Python-based cleaning and exploratory analysis.
4. PostgreSQL database setup, key design and relationship validation.
5. SQL business analysis across sales, customers, products, sellers, payments and delivery.
6. Statistical analysis of selected business relationships and differences.
7. Power BI semantic modelling, DAX measures and dashboard development.
8. KPI validation, business recommendations, limitations and final reporting.

## Power BI Dashboard Pages
1. Executive Business Overview
2. Sales Performance Analysis
3. Consumer Behaviour Analysis
4. Payment & Revenue Analysis
5. Customer Reviews & Satisfaction Analysis
6. Delivery & Logistics Analysis

See `07_Dashboard_Previews/` for PNG previews and `06_PowerBI/Olist_Business_Analytics.pdf` for the dashboard export.

## Selected Findings
- Initial recorded product sales: approximately **R$13.59 million** across **99,441 orders**.
- Unique customer identities: **96,096**.
- Comparable-period product sales growth (January–August 2017 vs January–August 2018): approximately **137.26%**.
- Health & Beauty was the highest-contributing product category in the category-level sales analysis.
- Credit cards contributed **78.34%** of recorded payment value.
- Average review score: **4.09 / 5**.
- The Executive Overview reported average delivery time of **12.50 days** and on-time delivery rate of **93.23%**.

*Figures retain their original analytical definitions, date ranges and filter contexts. Product-item sales and total payment value are different measures and should not be interpreted interchangeably.*

## Repository Guide
- `01_Project_Documentation/` – Final comprehensive project report.
- `02_Data/` – Dataset source and reproduction notes.
- `03_Python/` – Jupyter notebook.
- `04_SQL/` – SQL script and exported analysis results.
- `05_Data_Modeling/` – ER diagram, data dictionary, relationship documentation, DAX measures and validation record.
- `06_PowerBI/` – PBIP source project, PBIX snapshot and PDF export.
- `07_Dashboard_Previews/` – Dashboard screenshots.
- `08_Project_Results/` – Business findings, recommendations and limitations.

## How to Review
**Quick review:** Start with this README, the dashboard previews and the final project report.

**Technical review:** Explore the Python notebook, SQL script, data dictionary, relationship documentation and DAX reference.

**Power BI review:** Open the PBIX snapshot in Power BI Desktop, or open the PBIP project with its companion `.Report` and `.SemanticModel` folders. The imported model snapshot may be viewable without refreshing; refreshing requires a compatible local data source and connection configuration.

**Reproduction:** Download the source data from Kaggle, recreate the PostgreSQL database, configure the Power BI connection and follow the supplied notebook and SQL script. No database credentials are included.

## Project Scope
This completed project focuses on descriptive and diagnostic business analytics, statistical analysis and business intelligence reporting. Predictive modelling and machine-learning deployment are outside the final project scope.

## Data and Privacy Notes
- Raw and cleaned datasets are not included to avoid unnecessary duplication and repository bloat.
- Local Power BI cache and settings files have been excluded from the PBIP source copy.
- No database passwords or personal credentials should be committed.
- The PBIX file is included as a convenience snapshot; use GitHub Desktop or Git for uploading files above GitHub's browser-upload limit.

## Final Outcome
The project demonstrates an end-to-end analytics workflow connecting data preparation, database management, SQL analysis, statistical interpretation, Power BI reporting and actionable business recommendations.
