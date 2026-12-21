# Retail Data Warehouse and Power BI Dashboard

A retail data warehouse in SQL Server that brings in-store and online sales together, with a Power BI dashboard on top. Built as a team project at the German International University (GIU).

![Gold layer data model](schema.png)

## Key findings

- Total revenue was 3.20M across 2024 and 2025: 2.30M in-store and 0.90M online
- In-store sales made up about 72% of revenue, and online about 28%
- 76.8% of dispatched online order lines were delivered, against a target of 85%. The rest were in transit or returned

## How it works

The warehouse follows the Medallion Architecture:

1. **Bronze:** 19 raw source tables, loaded from CSV files as they are
2. **Silver:** cleaned data, with standardised text, handled missing values, corrected data types and derived columns such as line totals and delivery days
3. **Gold:** a star schema ready for reporting

The Bronze and Silver loads are stored procedures. Each one logs the rows loaded per table, and the Silver load also checks for missing IDs, duplicates and negative values.

## Gold layer

Two fact tables share common dimensions, which makes this a galaxy schema.

| Table | One row per |
|---|---|
| `fact_pos_sales` | Item in an in-store transaction |
| `fact_online_sales` | Item in an online order, with delivery details |

The 8 dimensions are date, customer, product, promotion, store, employee, warehouse and delivery provider.

Design choices:

- **Surrogate keys** on every dimension, with foreign keys from both fact tables
- **An "Unknown" row** in each dimension, so sales with missing details are kept instead of dropped
- **A date table** covering 2020 to 2030
- **Row counts** for every table at the end of the script, to check the load

## Power BI dashboard

Five pages: Sales, Products & Promotions, Customers, Delivery & Operations, and Cross-Channel. It uses 33 DAX measures, including month-to-date, year-to-date and year-over-year growth, and answers 15 business questions.

## Files

Run the numbered scripts in order in SQL Server:

1. `01_Setup.sql`: creates the database and the three schemas
2. `02_Bronze_DDL.sql`: creates the Bronze tables
3. `03_Bronze_Procedure.sql`: loads the CSV files into Bronze
4. `04_Silver_DDL.sql`: creates the Silver tables
5. `05_Silver_Procedure.sql`: cleans the data and loads Silver
6. `06_Gold_Layer.sql`: creates and loads the Gold layer

The Bronze load reads from `C:\DataWarehouse\Datasets\`. Change that path to match your own folder.

Other files:

- `schema.png`: the Power BI data model
- `retail-dashboard.pbix`: the Power BI dashboard, with the data included. Open it in Power BI Desktop
- `ddl_bronze.sql` and `ddl_silver.sql`: table definitions for a separate CRM, ERP and web dataset, not used by this project

The source CSV files are not in this repository. The "Revenue vs Target" cards in the dashboard show 901K, which is online revenue only, so they understate total revenue.

## Tools

SQL Server, T-SQL, Power BI, DAX, Tabular Editor
