# Olist E-Commerce Data Analytics Project

## Project Overview

An end-to-end data analytics project exploring the Brazilian Olist E-Commerce Public Dataset.

The project analyses sales performance, customer behaviour, customer retention, geographic distribution, and delivery efficiency to identify meaningful business insights.

The goal was to transform raw e-commerce data into an interactive business intelligence dashboard using SQL and Power BI.

### Dashboard Preview

![Olist Executive Overview](REPORTS/Dashboard%20Screenshots/01_Executive_Overview.png)

## Dashboard Pages

### 2. Sales Analysis
![Sales Analysis](REPORTS/Dashboard%20Screenshots/02_Sales_Analysis.png)

### 3. Customer Analysis
![Customer Analysis](REPORTS/Dashboard%20Screenshots/03_Customer_Analysis.png)

### 4. Customer Retention Analysis
![Customer Retention](REPORTS/Dashboard%20Screenshots/04_Customer_Retention.png)

### 5. Geographic Analysis
![Geographic Analysis](REPORTS/Dashboard%20Screenshots/05_Geographic_Analysis.png)

### 6. Delivery & Logistics Analysis
![Delivery & Logistics](REPORTS/Dashboard%20Screenshots/06_Delivery_Logistics.png)

## Tools & Technologies

- **MySQL:** Database creation, data importing, data validation, SQL queries, and business analysis.
- **Power BI:** Data modelling, DAX measures, data visualisation, and interactive dashboards.
- **Microsoft Excel:** Initial inspection of raw CSV datasets and supporting data checks.
- **Python:** CSV inspection, data validation, and data quality checks.

## Dataset

The project uses the Brazilian Olist E-Commerce Public Dataset.

The dataset contains information about:

- Customers
- Orders
- Order items
- Products
- Sellers
- Payments
- Reviews
- Geolocation
- Product category translations

**Original Dataset Source:** [Brazilian E-Commerce Public Dataset by Olist – Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

**Dataset Provider:** Olist

The raw dataset files are not included in this repository. Please download them from the original source.

## Project Workflow

1. Inspected the raw CSV datasets using Excel and Python.
2. Created the MySQL database and tables.
3. Imported the datasets into MySQL.
4. Performed data validation and quality checks.
5. Conducted SQL-based business analysis.
6. Prepared supporting datasets for customer retention analysis.
7. Built the Power BI data model and DAX measures.
8. Developed an interactive six-page dashboard.

## Dashboard Pages

1. **Executive Overview** – Overall business performance and key metrics.
2. **Sales Analysis** – Revenue, orders, and sales trends.
3. **Customer Analysis** – Customer distribution and purchasing behaviour.
4. **Customer Retention Analysis** – Repeat purchases, customer cohorts, and retention patterns.
5. **Geographic Analysis** – Customer and seller distribution across Brazilian regions.
6. **Delivery & Logistics Analysis** – Delivery performance and late delivery analysis.

## Key Business Findings

- **Total Revenue:** Approximately R$16.01 million.
- **Total Orders:** 99,441.
- **Total Customers:** Approximately 96,096.
- **Average Order Value:** R$160.99.
- **Total Products:** 32,951.
- **Total Items Sold:** 112,650.
- **Delivery Rate:** 97.02%.
- **Average Review Score:** 4.09 out of 5.
- **Repeat Customers:** 2,801, approximately 3% of customers with delivered orders.
- **On-time Deliveries:** 91.89% of the analysed deliveries.

The analysis also found that repeat customers generated higher average revenue per customer than one-time customers.

## Project Structure

```text
DATA ANALYSIS PROJECT/
│
├── DATA/
│   ├── raw/                 # Excluded from GitHub
│   ├── processed/           # Excluded from GitHub
│   └── archive.zip          # Excluded from GitHub
│
├── POWERBI/
│   └── Olist_Ecommerce_Analytics.pbix
│
├── REPORTS/
│   └── Dashboard Screenshots/
│       ├── 01_Executive_Overview.png
│       ├── 02_Sales_Analysis.png
│       ├── 03_Customer_Analysis.png
│       ├── 04_Customer_Retention.png
│       ├── 05_Geographic_Analysis.png
│       └── 06_Delivery_Logistics.png
│
├── SQL/
│   ├── 01_database_creation.sql
│   ├── 02_table_creation.sql
│   ├── 03_data_import.sql
│   ├── 04_data_validation.sql
│   ├── 05_business_analysis.sql
│   └── 06_geographic_analysis.sql
│
├── .gitignore
└── README.md
```

## How to Use This Project

1. Obtain the Olist dataset files from their original source.
2. Create the database and tables using the SQL scripts.
3. Update the file paths in `03_data_import.sql` to match your local dataset location.
4. Execute the data import and validation scripts.
5. Open the Power BI report to explore the dashboard.

The Power BI report uses a local MySQL database and supporting processed CSV files. These data sources must be configured on your computer before the report can be fully refreshed.

## Author

**Nihar Bandekar**

Data Analytics Portfolio Project