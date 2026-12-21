-- ============================================================
-- STEP 4: SILVER LAYER - CREATE ALL TABLES
-- Proper data types, cleaned structures
-- ============================================================

USE DataWarehouse;
GO

CREATE TABLE silver.BRANDS (
    Brand_ID    INT,
    Brand_Name  VARCHAR(255)
);
GO

CREATE TABLE silver.CUSTOMERS (
    Customer_ID   INT,
    First_Name    VARCHAR(100),
    Last_Name     VARCHAR(100),
    Full_Name     VARCHAR(200),
    Gender        VARCHAR(20),
    City          VARCHAR(100),
    Loyalty_Level VARCHAR(50),
    Email         VARCHAR(255)
);
GO

CREATE TABLE silver.DEPARTMENTS (
    Department_ID   INT,
    Department_Name VARCHAR(255)
);
GO

CREATE TABLE silver.DELIVERY_PROVIDERS (
    Provider_ID   INT,
    Provider_Name VARCHAR(255),
    Phone         VARCHAR(50)
);
GO

CREATE TABLE silver.PRODUCTS (
    Product_ID   INT,
    SKU          VARCHAR(100),
    Product_Name VARCHAR(255),
    Brand_ID     INT,
    Department_ID INT,
    Package_Size VARCHAR(100)
);
GO

CREATE TABLE silver.SUPPLIERS (
    Supplier_ID   INT,
    Supplier_Name VARCHAR(255),
    Country       VARCHAR(100),
    Phone         VARCHAR(50)
);
GO

CREATE TABLE silver.WAREHOUSES (
    Warehouse_ID   INT,
    Warehouse_Name VARCHAR(255),
    City           VARCHAR(100),
    State          VARCHAR(100)
);
GO

CREATE TABLE silver.STORES (
    Store_ID     INT,
    Store_Name   VARCHAR(255),
    City         VARCHAR(100),
    State        VARCHAR(100),
    Region       VARCHAR(100),
    Opening_Date DATE
);
GO

CREATE TABLE silver.REGISTERS (
    Register_ID     INT,
    Store_ID        INT,
    Register_Number VARCHAR(50)
);
GO

CREATE TABLE silver.EMPLOYEES (
    Employee_ID INT,
    Full_Name   VARCHAR(200),
    Gender      VARCHAR(20),
    Position    VARCHAR(100),
    Store_ID    INT,
    Hire_Date   DATE
);
GO

CREATE TABLE silver.PROMOTIONS (
    Promotion_ID     INT,
    Promo_Type       VARCHAR(255),
    Discount_Percent DECIMAL(5,2),
    Start_Date       DATE,
    End_Date         DATE
);
GO

CREATE TABLE silver.INVENTORY (
    Inventory_ID INT,
    Store_ID     INT,
    Product_ID   INT,
    Stock_Level  INT,
    Last_Updated DATE
);
GO

CREATE TABLE silver.PRODUCT_SUPPLIERS (
    Product_ID   INT,
    Supplier_ID  INT,
    Supply_Price DECIMAL(10,2)
);
GO

CREATE TABLE silver.ONLINE_ORDERS (
    Order_ID     INT,
    Customer_ID  INT,
    Warehouse_ID INT,
    Order_Date   DATE,
    Order_Time   DATETIME,
    Order_Status VARCHAR(100),
    Order_Total  DECIMAL(12,2)
);
GO

CREATE TABLE silver.ONLINE_ORDER_ITEMS (
    Order_Item_ID INT,
    Order_ID      INT,
    Product_ID    INT,
    Promotion_ID  INT,
    Quantity      INT,
    Unit_Price    DECIMAL(10,2),
    Line_Total    DECIMAL(12,2)
);
GO

CREATE TABLE silver.PAYMENTS (
    Payment_ID     INT,
    Order_ID       INT,
    Payment_Method VARCHAR(100),
    Payment_Amount DECIMAL(12,2),
    Payment_Date   DATE,
    Payment_Time   DATETIME
);
GO

CREATE TABLE silver.DELIVERIES (
    Delivery_ID      INT,
    Order_ID         INT,
    Provider_ID      INT,
    Ship_Date        DATE,
    Delivery_Date    DATE,
    Delivery_Status  VARCHAR(100),
    Delivery_Days    INT
);
GO

CREATE TABLE silver.POS_TRANSACTIONS (
    Transaction_ID   VARCHAR(50),
    Store_ID         INT,
    Register_ID      INT,
    Employee_ID      INT,
    Customer_ID      INT,
    Transaction_Date DATE,
    Transaction_Time DATETIME
);
GO

CREATE TABLE silver.TRANSACTION_ITEMS (
    Line_ID        INT,
    Transaction_ID VARCHAR(50),
    Product_ID     INT,
    Promotion_ID   INT,
    Quantity       INT,
    Unit_Price     DECIMAL(10,2),
    Line_Total     DECIMAL(12,2)
);
GO

PRINT 'Silver tables created successfully';
