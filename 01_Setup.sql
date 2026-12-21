-- ============================================================
-- STEP 1: CREATE DATABASE AND SCHEMAS
-- Run this FIRST before anything else
-- ============================================================

CREATE DATABASE DataWarehouse;
GO

USE DataWarehouse;
GO

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'bronze')
    EXEC('CREATE SCHEMA bronze');
GO

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'silver')
    EXEC('CREATE SCHEMA silver');
GO

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'gold')
    EXEC('CREATE SCHEMA gold');
GO

PRINT 'Database and schemas created successfully';
