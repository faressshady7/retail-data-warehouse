-- ============================================================
-- STEP 3: BRONZE LAYER - LOAD PROCEDURE
-- IMPORTANT: Change the folder path below to match where
-- you saved your CSV files on your PC.
-- Example: C:\DataWarehouse\Datasets\
-- ============================================================

USE DataWarehouse;
GO

-- Bronze ETL Log Table
IF OBJECT_ID('bronze.ETL_LOG', 'U') IS NULL
BEGIN
    CREATE TABLE bronze.ETL_LOG (
        Log_ID      INT IDENTITY(1,1) PRIMARY KEY,
        Load_Time   DATETIME DEFAULT GETDATE(),
        Table_Name  VARCHAR(100),
        Rows_Loaded INT,
        Status      VARCHAR(50),
        Notes       VARCHAR(200)
    );
END
GO

CREATE OR ALTER PROCEDURE bronze.load_bronze
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @start DATETIME = GETDATE();
    DECLARE @rows  INT;

    -- ========================
    -- TRUNCATE ALL TABLES FIRST
    -- ========================
    TRUNCATE TABLE bronze.TRANSACTION_ITEMS;
    TRUNCATE TABLE bronze.POS_TRANSACTIONS;
    TRUNCATE TABLE bronze.PAYMENTS;
    TRUNCATE TABLE bronze.ONLINE_ORDER_ITEMS;
    TRUNCATE TABLE bronze.ONLINE_ORDERS;
    TRUNCATE TABLE bronze.DELIVERIES;
    TRUNCATE TABLE bronze.INVENTORY;
    TRUNCATE TABLE bronze.PRODUCT_SUPPLIERS;
    TRUNCATE TABLE bronze.EMPLOYEES;
    TRUNCATE TABLE bronze.REGISTERS;
    TRUNCATE TABLE bronze.STORES;
    TRUNCATE TABLE bronze.WAREHOUSES;
    TRUNCATE TABLE bronze.SUPPLIERS;
    TRUNCATE TABLE bronze.PRODUCTS;
    TRUNCATE TABLE bronze.BRANDS;
    TRUNCATE TABLE bronze.DEPARTMENTS;
    TRUNCATE TABLE bronze.DELIVERY_PROVIDERS;
    TRUNCATE TABLE bronze.PROMOTIONS;
    TRUNCATE TABLE bronze.CUSTOMERS;

    -- ========================
    -- LOAD: BRANDS
    -- ========================
    BULK INSERT bronze.BRANDS
    FROM 'C:\DataWarehouse\Datasets\BRANDS.csv'
    WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);

    SET @rows = @@ROWCOUNT;
    INSERT INTO bronze.ETL_LOG VALUES (GETDATE(), 'BRANDS', @rows, 'Success', 'Loaded from CSV');

    -- ========================
    -- LOAD: CUSTOMERS
    -- ========================
    BULK INSERT bronze.CUSTOMERS
    FROM 'C:\DataWarehouse\Datasets\CUSTOMERS.csv'
    WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);

    SET @rows = @@ROWCOUNT;
    INSERT INTO bronze.ETL_LOG VALUES (GETDATE(), 'CUSTOMERS', @rows, 'Success', 'Loaded from CSV');

    -- ========================
    -- LOAD: DEPARTMENTS
    -- ========================
    BULK INSERT bronze.DEPARTMENTS
    FROM 'C:\DataWarehouse\Datasets\DEPARTMENTS.csv'
    WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);

    SET @rows = @@ROWCOUNT;
    INSERT INTO bronze.ETL_LOG VALUES (GETDATE(), 'DEPARTMENTS', @rows, 'Success', 'Loaded from CSV');

    -- ========================
    -- LOAD: DELIVERY_PROVIDERS
    -- ========================
    BULK INSERT bronze.DELIVERY_PROVIDERS
    FROM 'C:\DataWarehouse\Datasets\DELIVERY_PROVIDERS.csv'
    WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);

    SET @rows = @@ROWCOUNT;
    INSERT INTO bronze.ETL_LOG VALUES (GETDATE(), 'DELIVERY_PROVIDERS', @rows, 'Success', 'Loaded from CSV');

    -- ========================
    -- LOAD: PRODUCTS
    -- ========================
    BULK INSERT bronze.PRODUCTS
    FROM 'C:\DataWarehouse\Datasets\PRODUCTS.csv'
    WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);

    SET @rows = @@ROWCOUNT;
    INSERT INTO bronze.ETL_LOG VALUES (GETDATE(), 'PRODUCTS', @rows, 'Success', 'Loaded from CSV');

    -- ========================
    -- LOAD: SUPPLIERS
    -- ========================
    BULK INSERT bronze.SUPPLIERS
    FROM 'C:\DataWarehouse\Datasets\SUPPLIERS.csv'
    WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);

    SET @rows = @@ROWCOUNT;
    INSERT INTO bronze.ETL_LOG VALUES (GETDATE(), 'SUPPLIERS', @rows, 'Success', 'Loaded from CSV');

    -- ========================
    -- LOAD: WAREHOUSES
    -- ========================
    BULK INSERT bronze.WAREHOUSES
    FROM 'C:\DataWarehouse\Datasets\WAREHOUSES.csv'
    WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);

    SET @rows = @@ROWCOUNT;
    INSERT INTO bronze.ETL_LOG VALUES (GETDATE(), 'WAREHOUSES', @rows, 'Success', 'Loaded from CSV');

    -- ========================
    -- LOAD: STORES
    -- ========================
    BULK INSERT bronze.STORES
    FROM 'C:\DataWarehouse\Datasets\STORES.csv'
    WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);

    SET @rows = @@ROWCOUNT;
    INSERT INTO bronze.ETL_LOG VALUES (GETDATE(), 'STORES', @rows, 'Success', 'Loaded from CSV');

    -- ========================
    -- LOAD: REGISTERS
    -- ========================
    BULK INSERT bronze.REGISTERS
    FROM 'C:\DataWarehouse\Datasets\REGISTERS.csv'
    WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);

    SET @rows = @@ROWCOUNT;
    INSERT INTO bronze.ETL_LOG VALUES (GETDATE(), 'REGISTERS', @rows, 'Success', 'Loaded from CSV');

    -- ========================
    -- LOAD: EMPLOYEES
    -- ========================
    BULK INSERT bronze.EMPLOYEES
    FROM 'C:\DataWarehouse\Datasets\EMPLOYEES.csv'
    WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);

    SET @rows = @@ROWCOUNT;
    INSERT INTO bronze.ETL_LOG VALUES (GETDATE(), 'EMPLOYEES', @rows, 'Success', 'Loaded from CSV');

    -- ========================
    -- LOAD: PROMOTIONS
    -- ========================
    BULK INSERT bronze.PROMOTIONS
    FROM 'C:\DataWarehouse\Datasets\PROMOTIONS.csv'
    WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);

    SET @rows = @@ROWCOUNT;
    INSERT INTO bronze.ETL_LOG VALUES (GETDATE(), 'PROMOTIONS', @rows, 'Success', 'Loaded from CSV');

    -- ========================
    -- LOAD: INVENTORY
    -- ========================
    BULK INSERT bronze.INVENTORY
    FROM 'C:\DataWarehouse\Datasets\INVENTORY.csv'
    WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);

    SET @rows = @@ROWCOUNT;
    INSERT INTO bronze.ETL_LOG VALUES (GETDATE(), 'INVENTORY', @rows, 'Success', 'Loaded from CSV');

    -- ========================
    -- LOAD: PRODUCT_SUPPLIERS
    -- ========================
    BULK INSERT bronze.PRODUCT_SUPPLIERS
    FROM 'C:\DataWarehouse\Datasets\PRODUCT_SUPPLIERS.csv'
    WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);

    SET @rows = @@ROWCOUNT;
    INSERT INTO bronze.ETL_LOG VALUES (GETDATE(), 'PRODUCT_SUPPLIERS', @rows, 'Success', 'Loaded from CSV');

    -- ========================
    -- LOAD: ONLINE_ORDERS
    -- ========================
    BULK INSERT bronze.ONLINE_ORDERS
    FROM 'C:\DataWarehouse\Datasets\ONLINE_ORDERS.csv'
    WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);

    SET @rows = @@ROWCOUNT;
    INSERT INTO bronze.ETL_LOG VALUES (GETDATE(), 'ONLINE_ORDERS', @rows, 'Success', 'Loaded from CSV');

    -- ========================
    -- LOAD: ONLINE_ORDER_ITEMS
    -- ========================
    BULK INSERT bronze.ONLINE_ORDER_ITEMS
    FROM 'C:\DataWarehouse\Datasets\ONLINE_ORDER_ITEMS.csv'
    WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);

    SET @rows = @@ROWCOUNT;
    INSERT INTO bronze.ETL_LOG VALUES (GETDATE(), 'ONLINE_ORDER_ITEMS', @rows, 'Success', 'Loaded from CSV');

    -- ========================
    -- LOAD: PAYMENTS
    -- ========================
    BULK INSERT bronze.PAYMENTS
    FROM 'C:\DataWarehouse\Datasets\PAYMENTS.csv'
    WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);

    SET @rows = @@ROWCOUNT;
    INSERT INTO bronze.ETL_LOG VALUES (GETDATE(), 'PAYMENTS', @rows, 'Success', 'Loaded from CSV');

    -- ========================
    -- LOAD: DELIVERIES
    -- ========================
    BULK INSERT bronze.DELIVERIES
    FROM 'C:\DataWarehouse\Datasets\DELIVERIES.csv'
    WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);

    SET @rows = @@ROWCOUNT;
    INSERT INTO bronze.ETL_LOG VALUES (GETDATE(), 'DELIVERIES', @rows, 'Success', 'Loaded from CSV');

    -- ========================
    -- LOAD: POS_TRANSACTIONS
    -- ========================
    BULK INSERT bronze.POS_TRANSACTIONS
    FROM 'C:\DataWarehouse\Datasets\POS_TRANSACTIONS.csv'
    WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);

    SET @rows = @@ROWCOUNT;
    INSERT INTO bronze.ETL_LOG VALUES (GETDATE(), 'POS_TRANSACTIONS', @rows, 'Success', 'Loaded from CSV');

    -- ========================
    -- LOAD: TRANSACTION_ITEMS
    -- ========================
    BULK INSERT bronze.TRANSACTION_ITEMS
    FROM 'C:\DataWarehouse\Datasets\TRANSACTION_ITEMS.csv'
    WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);

    SET @rows = @@ROWCOUNT;
    INSERT INTO bronze.ETL_LOG VALUES (GETDATE(), 'TRANSACTION_ITEMS', @rows, 'Success', 'Loaded from CSV');

    -- ========================
    -- VALIDATION: ROW COUNTS
    -- ========================
    SELECT Table_Name, Rows_Loaded, Status, Load_Time
    FROM bronze.ETL_LOG
    WHERE Load_Time >= @start
    ORDER BY Log_ID;

    PRINT 'Bronze layer loaded successfully';
END;
GO

-- ============================================================
-- RUN THE PROCEDURE
-- ============================================================
EXEC bronze.load_bronze;
GO
