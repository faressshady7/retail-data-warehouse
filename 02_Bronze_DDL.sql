-- ============================================================
-- STEP 2: BRONZE LAYER - CREATE ALL TABLES
-- Run this after Step 1 (Database + Schemas)
-- All columns are VARCHAR - raw data, no type casting yet
-- ============================================================

USE DataWarehouse;
GO

CREATE TABLE bronze.BRANDS (
    Brand_ID        VARCHAR(50),
    Brand_Name      VARCHAR(255)
);
GO

CREATE TABLE bronze.CUSTOMERS (
    Customer_ID     VARCHAR(50),
    First_Name      VARCHAR(100),
    Last_Name       VARCHAR(100),
    Gender          VARCHAR(20),
    City            VARCHAR(100),
    Loyalty_Level   VARCHAR(50),
    Email           VARCHAR(255)
);
GO

CREATE TABLE bronze.DEPARTMENTS (
    Department_ID   VARCHAR(50),
    Department_Name VARCHAR(255)
);
GO

CREATE TABLE bronze.DELIVERY_PROVIDERS (
    Provider_ID     VARCHAR(50),
    Provider_Name   VARCHAR(255),
    Phone           VARCHAR(50)
);
GO

CREATE TABLE bronze.PRODUCTS (
    Product_ID      VARCHAR(50),
    SKU             VARCHAR(100),
    Product_Name    VARCHAR(255),
    Brand_ID        VARCHAR(50),
    Department_ID   VARCHAR(50),
    Package_Size    VARCHAR(100)
);
GO

CREATE TABLE bronze.SUPPLIERS (
    Supplier_ID     VARCHAR(50),
    Supplier_Name   VARCHAR(255),
    Country         VARCHAR(100),
    Phone           VARCHAR(50)
);
GO

CREATE TABLE bronze.WAREHOUSES (
    Warehouse_ID    VARCHAR(50),
    Warehouse_Name  VARCHAR(255),
    City            VARCHAR(100),
    State           VARCHAR(100)
);
GO

CREATE TABLE bronze.STORES (
    Store_ID        VARCHAR(50),
    Store_Name      VARCHAR(255),
    City            VARCHAR(100),
    State           VARCHAR(100),
    Region          VARCHAR(100),
    Opening_Date    VARCHAR(50)
);
GO

CREATE TABLE bronze.REGISTERS (
    Register_ID     VARCHAR(50),
    Store_ID        VARCHAR(50),
    Register_Number VARCHAR(50)
);
GO

CREATE TABLE bronze.EMPLOYEES (
    Employee_ID     VARCHAR(50),
    Name            VARCHAR(200),
    Gender          VARCHAR(20),
    Position        VARCHAR(100),
    Store_ID        VARCHAR(50),
    Hire_Date       VARCHAR(50)
);
GO

CREATE TABLE bronze.PROMOTIONS (
    Promotion_ID     VARCHAR(50),
    Promo_Type       VARCHAR(255),
    Discount_Percent VARCHAR(50),
    Start_Date       VARCHAR(50),
    End_Date         VARCHAR(50)
);
GO

CREATE TABLE bronze.INVENTORY (
    Inventory_ID    VARCHAR(50),
    Store_ID        VARCHAR(50),
    Product_ID      VARCHAR(50),
    Stock_Level     VARCHAR(50),
    Last_Updated    VARCHAR(50)
);
GO

CREATE TABLE bronze.PRODUCT_SUPPLIERS (
    Product_ID      VARCHAR(50),
    Supplier_ID     VARCHAR(50),
    Supply_Price    VARCHAR(50)
);
GO

CREATE TABLE bronze.ONLINE_ORDERS (
    Order_ID        VARCHAR(50),
    Customer_ID     VARCHAR(50),
    Warehouse_ID    VARCHAR(50),
    Order_Time      VARCHAR(50),
    Order_Status    VARCHAR(100),
    Order_Total     VARCHAR(50)
);
GO

CREATE TABLE bronze.ONLINE_ORDER_ITEMS (
    Order_Item_ID   VARCHAR(50),
    Order_ID        VARCHAR(50),
    Product_ID      VARCHAR(50),
    Promotion_ID    VARCHAR(50),
    Quantity        VARCHAR(50),
    Unit_Price      VARCHAR(50)
);
GO

CREATE TABLE bronze.PAYMENTS (
    Payment_ID      VARCHAR(50),
    Order_ID        VARCHAR(50),
    Payment_Method  VARCHAR(100),
    Payment_Amount  VARCHAR(50),
    Payment_Time    VARCHAR(50)
);
GO

CREATE TABLE bronze.DELIVERIES (
    Delivery_ID      VARCHAR(50),
    Order_ID         VARCHAR(50),
    Provider_ID      VARCHAR(50),
    Ship_Date        VARCHAR(50),
    Delivery_Date    VARCHAR(50),
    Delivery_Status  VARCHAR(100)
);
GO

CREATE TABLE bronze.POS_TRANSACTIONS (
    Transaction_ID   VARCHAR(50),
    Store_ID         VARCHAR(50),
    Register_ID      VARCHAR(50),
    Employee_ID      VARCHAR(50),
    Customer_ID      VARCHAR(50),
    Transaction_Time VARCHAR(50)
);
GO

CREATE TABLE bronze.TRANSACTION_ITEMS (
    Line_ID          VARCHAR(50),
    Transaction_ID   VARCHAR(50),
    Product_ID       VARCHAR(50),
    Promotion_ID     VARCHAR(50),
    Quantity         VARCHAR(50),
    Unit_Price       VARCHAR(50)
);
GO

PRINT 'Bronze tables created successfully';
