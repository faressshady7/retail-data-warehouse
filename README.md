# Retail Data Warehouse and Power BI Dashboard

A retail data warehouse in SQL Server that brings in-store and online sales together, with a Power BI dashboard on top. Built as a team project at the German International University (GIU).

![Gold layer data model](schema.png)

## Key findings

- Revenue was 298K below the 1.2M target
- In-store sales made up about 72% of revenue, and online about 28%
- 76.8% of deliveries met the service level, against a target of 85%

## How it works

The warehouse follows the Medallion Architecture:

1. **Bronze:** 19 raw source tables, loaded as they are
2. **Silver:** cleaned data, with standardised text, handled missing values and corrected data types
3. **Gold:** a star schema ready for reporting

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

Five pages: Sales, Products & Promotions, Customers, Delivery & Operations, and Cross-Channel. It uses 19 DAX measures, including month-to-date, year-to-date and year-over-year growth, and answers 15 business questions.

## Files

- `06_Gold_Layer.sql`: creates and loads the Gold layer for this project
- `schema.png`: the Power BI data model
- `ddl_bronze.sql` and `ddl_silver.sql`: Bronze and Silver table definitions for a separate CRM, ERP and web dataset. The Gold script does not use them.

The retail Bronze and Silver scripts and the Power BI file are not in this repository yet, so the Gold script cannot be run on its own.

## Tools

SQL Server, T-SQL, Power BI, DAX, Tabular Editor
