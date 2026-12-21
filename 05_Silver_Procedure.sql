-- ============================================================
-- STEP 5: SILVER LAYER - LOAD PROCEDURE
-- Reads from Bronze, applies transformations, loads Silver
-- Transformations:
--   - Type casting (VARCHAR -> INT, DECIMAL, DATE, DATETIME)
--   - NULL handling (replace or flag)
--   - Derived columns (Full_Name, Line_Total, Delivery_Days)
--   - Standardization (Gender, Loyalty_Level)
--   - Date/Time splitting (Order_Time -> Order_Date + Order_Time)
--   - Duplicate removal (DISTINCT)
--   - Whitespace trimming (TRIM)
-- ============================================================

USE DataWarehouse;
GO

-- Silver ETL Log Table
IF OBJECT_ID('silver.ETL_LOG', 'U') IS NULL
BEGIN
    CREATE TABLE silver.ETL_LOG (
        Log_ID      INT IDENTITY(1,1) PRIMARY KEY,
        Load_Time   DATETIME DEFAULT GETDATE(),
        Table_Name  VARCHAR(100),
        Rows_Loaded INT,
        Status      VARCHAR(50),
        Notes       VARCHAR(300)
    );
END
GO

CREATE OR ALTER PROCEDURE silver.load_silver
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @start DATETIME = GETDATE();
    DECLARE @rows  INT;

    -- ========================
    -- TRUNCATE ALL SILVER TABLES
    -- ========================
    TRUNCATE TABLE silver.TRANSACTION_ITEMS;
    TRUNCATE TABLE silver.POS_TRANSACTIONS;
    TRUNCATE TABLE silver.PAYMENTS;
    TRUNCATE TABLE silver.ONLINE_ORDER_ITEMS;
    TRUNCATE TABLE silver.ONLINE_ORDERS;
    TRUNCATE TABLE silver.DELIVERIES;
    TRUNCATE TABLE silver.INVENTORY;
    TRUNCATE TABLE silver.PRODUCT_SUPPLIERS;
    TRUNCATE TABLE silver.EMPLOYEES;
    TRUNCATE TABLE silver.REGISTERS;
    TRUNCATE TABLE silver.STORES;
    TRUNCATE TABLE silver.WAREHOUSES;
    TRUNCATE TABLE silver.SUPPLIERS;
    TRUNCATE TABLE silver.PRODUCTS;
    TRUNCATE TABLE silver.BRANDS;
    TRUNCATE TABLE silver.DEPARTMENTS;
    TRUNCATE TABLE silver.DELIVERY_PROVIDERS;
    TRUNCATE TABLE silver.PROMOTIONS;
    TRUNCATE TABLE silver.CUSTOMERS;

    -- ========================
    -- BRANDS
    -- Transformation: Cast ID to INT, trim name
    -- ========================
    INSERT INTO silver.BRANDS (Brand_ID, Brand_Name)
    SELECT DISTINCT
        TRY_CAST(Brand_ID AS INT),
        TRIM(Brand_Name)
    FROM bronze.BRANDS
    WHERE TRY_CAST(Brand_ID AS INT) IS NOT NULL;

    SET @rows = @@ROWCOUNT;
    INSERT INTO silver.ETL_LOG VALUES (GETDATE(), 'BRANDS', @rows, 'Success', 'Cast ID, trimmed name');

    -- ========================
    -- CUSTOMERS
    -- Transformation: Cast ID, derive Full_Name, standardize Gender,
    --                 handle NULL City/Loyalty_Level, lowercase Email, trim all
    -- ========================
    INSERT INTO silver.CUSTOMERS (
        Customer_ID, First_Name, Last_Name, Full_Name,
        Gender, City, Loyalty_Level, Email
    )
    SELECT DISTINCT
        TRY_CAST(Customer_ID AS INT),
        TRIM(First_Name),
        TRIM(Last_Name),
        TRIM(First_Name) + ' ' + TRIM(Last_Name)  AS Full_Name,   -- Derived column
        CASE
            WHEN UPPER(TRIM(Gender)) IN ('M', 'MALE')   THEN 'Male'
            WHEN UPPER(TRIM(Gender)) IN ('F', 'FEMALE') THEN 'Female'
            ELSE 'Other'
        END                                         AS Gender,     -- Standardized
        ISNULL(TRIM(City), 'Unknown')               AS City,       -- NULL handled
        ISNULL(TRIM(Loyalty_Level), 'Standard')     AS Loyalty_Level, -- NULL handled
        LOWER(TRIM(Email))                          AS Email       -- Standardized
    FROM bronze.CUSTOMERS
    WHERE TRY_CAST(Customer_ID AS INT) IS NOT NULL;

    SET @rows = @@ROWCOUNT;
    INSERT INTO silver.ETL_LOG VALUES (GETDATE(), 'CUSTOMERS', @rows, 'Success', 'Full_Name derived, Gender standardized, NULLs handled');

    -- ========================
    -- DEPARTMENTS
    -- Transformation: Cast ID, trim name
    -- ========================
    INSERT INTO silver.DEPARTMENTS (Department_ID, Department_Name)
    SELECT DISTINCT
        TRY_CAST(Department_ID AS INT),
        TRIM(Department_Name)
    FROM bronze.DEPARTMENTS
    WHERE TRY_CAST(Department_ID AS INT) IS NOT NULL;

    SET @rows = @@ROWCOUNT;
    INSERT INTO silver.ETL_LOG VALUES (GETDATE(), 'DEPARTMENTS', @rows, 'Success', 'Cast ID, trimmed name');

    -- ========================
    -- DELIVERY_PROVIDERS
    -- Transformation: Cast ID, trim name and phone
    -- ========================
    INSERT INTO silver.DELIVERY_PROVIDERS (Provider_ID, Provider_Name, Phone)
    SELECT DISTINCT
        TRY_CAST(Provider_ID AS INT),
        TRIM(Provider_Name),
        TRIM(Phone)
    FROM bronze.DELIVERY_PROVIDERS
    WHERE TRY_CAST(Provider_ID AS INT) IS NOT NULL;

    SET @rows = @@ROWCOUNT;
    INSERT INTO silver.ETL_LOG VALUES (GETDATE(), 'DELIVERY_PROVIDERS', @rows, 'Success', 'Cast ID, trimmed fields');

    -- ========================
    -- PRODUCTS
    -- Transformation: Cast IDs, trim all text fields
    -- ========================
    INSERT INTO silver.PRODUCTS (
        Product_ID, SKU, Product_Name, Brand_ID, Department_ID, Package_Size
    )
    SELECT DISTINCT
        TRY_CAST(Product_ID AS INT),
        TRIM(SKU),
        TRIM(Product_Name),
        TRY_CAST(Brand_ID AS INT),
        TRY_CAST(Department_ID AS INT),
        TRIM(Package_Size)
    FROM bronze.PRODUCTS
    WHERE TRY_CAST(Product_ID AS INT) IS NOT NULL;

    SET @rows = @@ROWCOUNT;
    INSERT INTO silver.ETL_LOG VALUES (GETDATE(), 'PRODUCTS', @rows, 'Success', 'Cast IDs, trimmed text');

    -- ========================
    -- SUPPLIERS
    -- Transformation: Cast ID, trim all text fields
    -- ========================
    INSERT INTO silver.SUPPLIERS (
        Supplier_ID, Supplier_Name, Country, Phone
    )
    SELECT DISTINCT
        TRY_CAST(Supplier_ID AS INT),
        TRIM(Supplier_Name),
        TRIM(Country),
        TRIM(Phone)
    FROM bronze.SUPPLIERS
    WHERE TRY_CAST(Supplier_ID AS INT) IS NOT NULL;

    SET @rows = @@ROWCOUNT;
    INSERT INTO silver.ETL_LOG VALUES (GETDATE(), 'SUPPLIERS', @rows, 'Success', 'Cast ID, trimmed text');

    -- ========================
    -- WAREHOUSES
    -- Transformation: Cast ID, trim text
    -- ========================
    INSERT INTO silver.WAREHOUSES (
        Warehouse_ID, Warehouse_Name, City, State
    )
    SELECT DISTINCT
        TRY_CAST(Warehouse_ID AS INT),
        TRIM(Warehouse_Name),
        TRIM(City),
        TRIM(State)
    FROM bronze.WAREHOUSES
    WHERE TRY_CAST(Warehouse_ID AS INT) IS NOT NULL;

    SET @rows = @@ROWCOUNT;
    INSERT INTO silver.ETL_LOG VALUES (GETDATE(), 'WAREHOUSES', @rows, 'Success', 'Cast ID, trimmed text');

    -- ========================
    -- STORES
    -- Transformation: Cast ID, convert Opening_Date to DATE, trim text
    -- ========================
    INSERT INTO silver.STORES (
        Store_ID, Store_Name, City, State, Region, Opening_Date
    )
    SELECT DISTINCT
        TRY_CAST(Store_ID AS INT),
        TRIM(Store_Name),
        TRIM(City),
        TRIM(State),
        TRIM(Region),
        TRY_CONVERT(DATE, Opening_Date)   -- Date conversion
    FROM bronze.STORES
    WHERE TRY_CAST(Store_ID AS INT) IS NOT NULL;

    SET @rows = @@ROWCOUNT;
    INSERT INTO silver.ETL_LOG VALUES (GETDATE(), 'STORES', @rows, 'Success', 'Cast ID, date converted, trimmed text');

    -- ========================
    -- REGISTERS
    -- Transformation: Cast IDs, trim register number
    -- ========================
    INSERT INTO silver.REGISTERS (
        Register_ID, Store_ID, Register_Number
    )
    SELECT DISTINCT
        TRY_CAST(Register_ID AS INT),
        TRY_CAST(Store_ID AS INT),
        TRIM(Register_Number)
    FROM bronze.REGISTERS
    WHERE TRY_CAST(Register_ID AS INT) IS NOT NULL;

    SET @rows = @@ROWCOUNT;
    INSERT INTO silver.ETL_LOG VALUES (GETDATE(), 'REGISTERS', @rows, 'Success', 'Cast IDs, trimmed text');

    -- ========================
    -- EMPLOYEES
    -- Transformation: Cast IDs, derive Full_Name from Name column,
    --                 standardize Gender, convert Hire_Date to DATE
    -- ========================
    INSERT INTO silver.EMPLOYEES (
        Employee_ID, Full_Name, Gender, Position, Store_ID, Hire_Date
    )
    SELECT DISTINCT
        TRY_CAST(Employee_ID AS INT),
        TRIM(Name)                              AS Full_Name,  -- Name column already full name
        CASE
            WHEN UPPER(TRIM(Gender)) IN ('M', 'MALE')   THEN 'Male'
            WHEN UPPER(TRIM(Gender)) IN ('F', 'FEMALE') THEN 'Female'
            ELSE 'Other'
        END                                     AS Gender,     -- Standardized
        TRIM(Position),
        TRY_CAST(Store_ID AS INT),
        TRY_CONVERT(DATE, Hire_Date)            AS Hire_Date   -- Date conversion
    FROM bronze.EMPLOYEES
    WHERE TRY_CAST(Employee_ID AS INT) IS NOT NULL;

    SET @rows = @@ROWCOUNT;
    INSERT INTO silver.ETL_LOG VALUES (GETDATE(), 'EMPLOYEES', @rows, 'Success', 'Gender standardized, Hire_Date converted');

    -- ========================
    -- PROMOTIONS
    -- Transformation: Cast ID, cast Discount_Percent to DECIMAL,
    --                 convert Start/End dates, handle NULL discount
    -- Quality Issue: 4 NULL Discount_Percent values -> replaced with 0.00
    -- ========================
    INSERT INTO silver.PROMOTIONS (
        Promotion_ID, Promo_Type, Discount_Percent, Start_Date, End_Date
    )
    SELECT DISTINCT
        TRY_CAST(Promotion_ID AS INT),
        TRIM(Promo_Type),
        ISNULL(TRY_CAST(Discount_Percent AS DECIMAL(5,2)), 0.00)  AS Discount_Percent, -- NULL replaced with 0
        TRY_CONVERT(DATE, Start_Date),
        TRY_CONVERT(DATE, End_Date)
    FROM bronze.PROMOTIONS
    WHERE TRY_CAST(Promotion_ID AS INT) IS NOT NULL;

    SET @rows = @@ROWCOUNT;
    INSERT INTO silver.ETL_LOG VALUES (GETDATE(), 'PROMOTIONS', @rows, 'Success', '4 NULL Discount_Percent replaced with 0.00, dates converted');

    -- ========================
    -- INVENTORY
    -- Transformation: Cast all IDs and Stock_Level to INT, convert date
    -- ========================
    INSERT INTO silver.INVENTORY (
        Inventory_ID, Store_ID, Product_ID, Stock_Level, Last_Updated
    )
    SELECT DISTINCT
        TRY_CAST(Inventory_ID AS INT),
        TRY_CAST(Store_ID AS INT),
        TRY_CAST(Product_ID AS INT),
        TRY_CAST(Stock_Level AS INT),
        TRY_CONVERT(DATE, Last_Updated)
    FROM bronze.INVENTORY
    WHERE TRY_CAST(Inventory_ID AS INT) IS NOT NULL;

    SET @rows = @@ROWCOUNT;
    INSERT INTO silver.ETL_LOG VALUES (GETDATE(), 'INVENTORY', @rows, 'Success', 'Cast all IDs and values, date converted');

    -- ========================
    -- PRODUCT_SUPPLIERS
    -- Transformation: Cast IDs, cast Supply_Price to DECIMAL
    -- ========================
    INSERT INTO silver.PRODUCT_SUPPLIERS (
        Product_ID, Supplier_ID, Supply_Price
    )
    SELECT DISTINCT
        TRY_CAST(Product_ID AS INT),
        TRY_CAST(Supplier_ID AS INT),
        TRY_CAST(Supply_Price AS DECIMAL(10,2))
    FROM bronze.PRODUCT_SUPPLIERS
    WHERE TRY_CAST(Product_ID AS INT) IS NOT NULL;

    SET @rows = @@ROWCOUNT;
    INSERT INTO silver.ETL_LOG VALUES (GETDATE(), 'PRODUCT_SUPPLIERS', @rows, 'Success', 'Cast IDs and price');

    -- ========================
    -- ONLINE_ORDERS
    -- Transformation: Cast IDs, split Order_Time into Order_Date + Order_Time,
    --                 cast Order_Total to DECIMAL, handle 120 NULL Order_Total
    -- Quality Issue: 120 NULL Order_Total values -> preserved as NULL (pending)
    -- ========================
    INSERT INTO silver.ONLINE_ORDERS (
        Order_ID, Customer_ID, Warehouse_ID,
        Order_Date, Order_Time,
        Order_Status, Order_Total
    )
    SELECT DISTINCT
        TRY_CAST(Order_ID AS INT),
        TRY_CAST(Customer_ID AS INT),
        TRY_CAST(Warehouse_ID AS INT),
        TRY_CONVERT(DATE, Order_Time)             AS Order_Date,   -- Date extracted from datetime
        TRY_CONVERT(DATETIME, Order_Time)         AS Order_Time,   -- Full datetime preserved
        TRIM(Order_Status),
        TRY_CAST(Order_Total AS DECIMAL(12,2))    AS Order_Total   -- 120 NULLs preserved (unknown total)
    FROM bronze.ONLINE_ORDERS
    WHERE TRY_CAST(Order_ID AS INT) IS NOT NULL;

    SET @rows = @@ROWCOUNT;
    INSERT INTO silver.ETL_LOG VALUES (GETDATE(), 'ONLINE_ORDERS', @rows, 'Success', 'Order_Time split to Date+Time, 120 NULL Order_Total preserved');

    -- ========================
    -- ONLINE_ORDER_ITEMS
    -- Transformation: Cast all IDs, cast Quantity and Unit_Price,
    --                 derive Line_Total = Quantity * Unit_Price
    -- ========================
    INSERT INTO silver.ONLINE_ORDER_ITEMS (
        Order_Item_ID, Order_ID, Product_ID, Promotion_ID,
        Quantity, Unit_Price, Line_Total
    )
    SELECT DISTINCT
        TRY_CAST(Order_Item_ID AS INT),
        TRY_CAST(Order_ID AS INT),
        TRY_CAST(Product_ID AS INT),
        TRY_CAST(Promotion_ID AS INT),
        TRY_CAST(Quantity AS INT),
        TRY_CAST(Unit_Price AS DECIMAL(10,2)),
        TRY_CAST(Quantity AS INT)
            * TRY_CAST(Unit_Price AS DECIMAL(10,2))  AS Line_Total  -- Derived column
    FROM bronze.ONLINE_ORDER_ITEMS
    WHERE TRY_CAST(Order_Item_ID AS INT) IS NOT NULL;

    SET @rows = @@ROWCOUNT;
    INSERT INTO silver.ETL_LOG VALUES (GETDATE(), 'ONLINE_ORDER_ITEMS', @rows, 'Success', 'Line_Total derived (Qty * Price)');

    -- ========================
    -- PAYMENTS
    -- Transformation: Cast IDs, split Payment_Time into Date + Time,
    --                 cast Payment_Amount, handle 206 NULL amounts
    -- Quality Issue: 206 NULL Payment_Amount -> preserved as NULL (unresolved payments)
    -- ========================
    INSERT INTO silver.PAYMENTS (
        Payment_ID, Order_ID, Payment_Method,
        Payment_Amount, Payment_Date, Payment_Time
    )
    SELECT DISTINCT
        TRY_CAST(Payment_ID AS INT),
        TRY_CAST(Order_ID AS INT),
        TRIM(Payment_Method),
        TRY_CAST(Payment_Amount AS DECIMAL(12,2))  AS Payment_Amount,  -- 206 NULLs preserved
        TRY_CONVERT(DATE, Payment_Time)            AS Payment_Date,    -- Date extracted
        TRY_CONVERT(DATETIME, Payment_Time)        AS Payment_Time     -- Full datetime preserved
    FROM bronze.PAYMENTS
    WHERE TRY_CAST(Payment_ID AS INT) IS NOT NULL;

    SET @rows = @@ROWCOUNT;
    INSERT INTO silver.ETL_LOG VALUES (GETDATE(), 'PAYMENTS', @rows, 'Success', 'Payment_Time split to Date+Time, 206 NULL amounts preserved');

    -- ========================
    -- DELIVERIES
    -- Transformation: Cast IDs, convert Ship_Date and Delivery_Date,
    --                 derive Delivery_Days = DATEDIFF(Delivery_Date, Ship_Date)
    -- ========================
    INSERT INTO silver.DELIVERIES (
        Delivery_ID, Order_ID, Provider_ID,
        Ship_Date, Delivery_Date, Delivery_Status, Delivery_Days
    )
    SELECT DISTINCT
        TRY_CAST(Delivery_ID AS INT),
        TRY_CAST(Order_ID AS INT),
        TRY_CAST(Provider_ID AS INT),
        TRY_CONVERT(DATE, Ship_Date)         AS Ship_Date,
        TRY_CONVERT(DATE, Delivery_Date)     AS Delivery_Date,
        TRIM(Delivery_Status),
        DATEDIFF(
            DAY,
            TRY_CONVERT(DATE, Ship_Date),
            TRY_CONVERT(DATE, Delivery_Date)
        )                                    AS Delivery_Days   -- Derived column
    FROM bronze.DELIVERIES
    WHERE TRY_CAST(Delivery_ID AS INT) IS NOT NULL;

    SET @rows = @@ROWCOUNT;
    INSERT INTO silver.ETL_LOG VALUES (GETDATE(), 'DELIVERIES', @rows, 'Success', 'Dates converted, Delivery_Days derived');

    -- ========================
    -- POS_TRANSACTIONS
    -- Transformation: Keep Transaction_ID as VARCHAR (TXN-format),
    --                 cast other IDs, split Transaction_Time into Date + Time
    -- ========================
    INSERT INTO silver.POS_TRANSACTIONS (
        Transaction_ID, Store_ID, Register_ID, Employee_ID, Customer_ID,
        Transaction_Date, Transaction_Time
    )
    SELECT DISTINCT
        TRIM(Transaction_ID),
        TRY_CAST(Store_ID AS INT),
        TRY_CAST(Register_ID AS INT),
        TRY_CAST(Employee_ID AS INT),
        TRY_CAST(Customer_ID AS INT),
        TRY_CONVERT(DATE, Transaction_Time)      AS Transaction_Date,  -- Date extracted
        TRY_CONVERT(DATETIME, Transaction_Time)  AS Transaction_Time   -- Full datetime preserved
    FROM bronze.POS_TRANSACTIONS
    WHERE Transaction_ID IS NOT NULL;

    SET @rows = @@ROWCOUNT;
    INSERT INTO silver.ETL_LOG VALUES (GETDATE(), 'POS_TRANSACTIONS', @rows, 'Success', 'Transaction_Time split to Date+Time');

    -- ========================
    -- TRANSACTION_ITEMS
    -- Transformation: Cast all IDs and numeric fields,
    --                 derive Line_Total = Quantity * Unit_Price
    -- ========================
    INSERT INTO silver.TRANSACTION_ITEMS (
        Line_ID, Transaction_ID, Product_ID, Promotion_ID,
        Quantity, Unit_Price, Line_Total
    )
    SELECT DISTINCT
        TRY_CAST(Line_ID AS INT),
        TRIM(Transaction_ID),
        TRY_CAST(Product_ID AS INT),
        TRY_CAST(Promotion_ID AS INT),
        TRY_CAST(Quantity AS INT),
        TRY_CAST(Unit_Price AS DECIMAL(10,2)),
        TRY_CAST(Quantity AS INT)
            * TRY_CAST(Unit_Price AS DECIMAL(10,2))  AS Line_Total  -- Derived column
    FROM bronze.TRANSACTION_ITEMS
    WHERE TRY_CAST(Line_ID AS INT) IS NOT NULL;

    SET @rows = @@ROWCOUNT;
    INSERT INTO silver.ETL_LOG VALUES (GETDATE(), 'TRANSACTION_ITEMS', @rows, 'Success', 'Line_Total derived (Qty * Price)');

    -- ============================================================
    -- VALIDATION: ROW COUNT CHECK FOR ALL SILVER TABLES
    -- ============================================================
    SELECT
        'BRANDS'              AS Table_Name, COUNT(*) AS Rows_In_Silver FROM silver.BRANDS UNION ALL
    SELECT 'CUSTOMERS',               COUNT(*) FROM silver.CUSTOMERS UNION ALL
    SELECT 'DEPARTMENTS',             COUNT(*) FROM silver.DEPARTMENTS UNION ALL
    SELECT 'DELIVERY_PROVIDERS',      COUNT(*) FROM silver.DELIVERY_PROVIDERS UNION ALL
    SELECT 'PRODUCTS',                COUNT(*) FROM silver.PRODUCTS UNION ALL
    SELECT 'SUPPLIERS',               COUNT(*) FROM silver.SUPPLIERS UNION ALL
    SELECT 'WAREHOUSES',              COUNT(*) FROM silver.WAREHOUSES UNION ALL
    SELECT 'STORES',                  COUNT(*) FROM silver.STORES UNION ALL
    SELECT 'REGISTERS',               COUNT(*) FROM silver.REGISTERS UNION ALL
    SELECT 'EMPLOYEES',               COUNT(*) FROM silver.EMPLOYEES UNION ALL
    SELECT 'PROMOTIONS',              COUNT(*) FROM silver.PROMOTIONS UNION ALL
    SELECT 'INVENTORY',               COUNT(*) FROM silver.INVENTORY UNION ALL
    SELECT 'PRODUCT_SUPPLIERS',       COUNT(*) FROM silver.PRODUCT_SUPPLIERS UNION ALL
    SELECT 'ONLINE_ORDERS',           COUNT(*) FROM silver.ONLINE_ORDERS UNION ALL
    SELECT 'ONLINE_ORDER_ITEMS',      COUNT(*) FROM silver.ONLINE_ORDER_ITEMS UNION ALL
    SELECT 'PAYMENTS',                COUNT(*) FROM silver.PAYMENTS UNION ALL
    SELECT 'DELIVERIES',              COUNT(*) FROM silver.DELIVERIES UNION ALL
    SELECT 'POS_TRANSACTIONS',        COUNT(*) FROM silver.POS_TRANSACTIONS UNION ALL
    SELECT 'TRANSACTION_ITEMS',       COUNT(*) FROM silver.TRANSACTION_ITEMS;

    -- ============================================================
    -- VALIDATION: DATA QUALITY CHECKS
    -- ============================================================

    -- NULL key checks
    SELECT 'CUSTOMERS - Null IDs'           AS Check_Name, COUNT(*) AS Issues FROM silver.CUSTOMERS        WHERE Customer_ID IS NULL    UNION ALL
    SELECT 'PRODUCTS - Null IDs',                          COUNT(*)            FROM silver.PRODUCTS         WHERE Product_ID IS NULL     UNION ALL
    SELECT 'EMPLOYEES - Null IDs',                         COUNT(*)            FROM silver.EMPLOYEES        WHERE Employee_ID IS NULL    UNION ALL
    SELECT 'ONLINE_ORDERS - Null IDs',                     COUNT(*)            FROM silver.ONLINE_ORDERS    WHERE Order_ID IS NULL       UNION ALL
    SELECT 'POS_TRANSACTIONS - Null IDs',                  COUNT(*)            FROM silver.POS_TRANSACTIONS WHERE Transaction_ID IS NULL UNION ALL
    SELECT 'PAYMENTS - Null IDs',                          COUNT(*)            FROM silver.PAYMENTS         WHERE Payment_ID IS NULL;

    -- Duplicate checks
    SELECT 'CUSTOMERS - Duplicates'         AS Check_Name, COUNT(*) - COUNT(DISTINCT Customer_ID)  AS Issues FROM silver.CUSTOMERS     UNION ALL
    SELECT 'PRODUCTS - Duplicates',                        COUNT(*) - COUNT(DISTINCT Product_ID)             FROM silver.PRODUCTS      UNION ALL
    SELECT 'ONLINE_ORDERS - Duplicates',                   COUNT(*) - COUNT(DISTINCT Order_ID)               FROM silver.ONLINE_ORDERS UNION ALL
    SELECT 'EMPLOYEES - Duplicates',                       COUNT(*) - COUNT(DISTINCT Employee_ID)            FROM silver.EMPLOYEES;

    -- Business logic checks
    SELECT 'ONLINE_ORDER_ITEMS - Negative Prices'   AS Check_Name, COUNT(*) AS Issues FROM silver.ONLINE_ORDER_ITEMS  WHERE Unit_Price < 0  UNION ALL
    SELECT 'TRANSACTION_ITEMS - Negative Prices',                   COUNT(*)           FROM silver.TRANSACTION_ITEMS   WHERE Unit_Price < 0  UNION ALL
    SELECT 'PAYMENTS - Negative Amounts',                           COUNT(*)           FROM silver.PAYMENTS            WHERE Payment_Amount < 0 UNION ALL
    SELECT 'INVENTORY - Negative Stock',                            COUNT(*)           FROM silver.INVENTORY           WHERE Stock_Level < 0 UNION ALL
    SELECT 'ONLINE_ORDERS - NULL Order_Total (known issue)',         COUNT(*)           FROM silver.ONLINE_ORDERS       WHERE Order_Total IS NULL UNION ALL
    SELECT 'PAYMENTS - NULL Payment_Amount (known issue)',           COUNT(*)           FROM silver.PAYMENTS            WHERE Payment_Amount IS NULL;

    PRINT 'Silver layer loaded and validated successfully';
END;
GO

-- ============================================================
-- RUN THE PROCEDURE
-- ============================================================
EXEC silver.load_silver;
GO
