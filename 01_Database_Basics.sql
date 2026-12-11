-- ============================================================================
-- File:        01_Database_Basics.sql
-- Topic:       MySQL 8 Database Basics (DDL & Data Types)
-- Covers:      CREATE DATABASE, USE, CREATE TABLE, MySQL Data Types,
--              ALTER TABLE, DROP TABLE
-- Note:        Uses an isolated `sql_basics_demo` database so it can be run
--              standalone or alongside `employee_management`.
-- ============================================================================

-- 1. CREATE DATABASE & USE DATABASE
-- ----------------------------------------------------------------------------
DROP DATABASE IF EXISTS sql_basics_demo;

CREATE DATABASE sql_basics_demo
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE sql_basics_demo;

-- Verify the currently selected database
SELECT DATABASE() AS active_database;

-- 2. CREATE TABLE & MYSQL 8 DATA TYPES
-- ----------------------------------------------------------------------------
-- Demonstrates numeric, string, date/time, boolean, ENUM, and JSON types.
CREATE TABLE Office_Assets (
    asset_id        INT AUTO_INCREMENT PRIMARY KEY,         -- 4-byte signed integer
    asset_code      CHAR(8) NOT NULL UNIQUE,                -- Fixed-length string
    asset_name      VARCHAR(100) NOT NULL,                  -- Variable-length string
    description     TEXT NULL,                              -- Long text
    category        ENUM('Laptop', 'Monitor', 'Dock', 'Peripheral') NOT NULL,
    quantity        SMALLINT UNSIGNED NOT NULL DEFAULT 1,   -- 2-byte unsigned integer
    serial_number   BIGINT UNSIGNED NULL,                   -- 8-byte unsigned integer
    purchase_price  DECIMAL(10, 2) NOT NULL,                -- Exact fixed-point currency
    is_assigned     BOOLEAN NOT NULL DEFAULT FALSE,         -- Alias for TINYINT(1)
    purchased_on    DATE NOT NULL,                          -- YYYY-MM-DD
    warranty_until  DATETIME NULL,                          -- YYYY-MM-DD HH:MM:SS
    specs           JSON NULL,                              -- Native MySQL JSON document
    created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Inspect table columns and data types
DESCRIBE Office_Assets;

-- Insert one sample row to verify data type compatibility
INSERT INTO Office_Assets (
    asset_code, asset_name, description, category, quantity,
    serial_number, purchase_price, is_assigned, purchased_on,
    warranty_until, specs
) VALUES (
    'AST-0001',
    'ThinkPad X1 Carbon Gen 11',
    'Developer workstation laptop',
    'Laptop',
    1,
    987654321012,
    145000.00,
    TRUE,
    '2025-01-15',
    '2028-01-15 23:59:59',
    JSON_OBJECT('cpu', 'Intel Core i7', 'ram_gb', 32, 'storage_gb', 1024)
);

SELECT asset_id, asset_code, asset_name, purchase_price, is_assigned, specs
FROM Office_Assets;

-- 3. ALTER TABLE OPERATIONS
-- ----------------------------------------------------------------------------
-- 3a. Add new columns
ALTER TABLE Office_Assets
    ADD COLUMN office_location VARCHAR(80) NOT NULL DEFAULT 'Bengaluru' AFTER category,
    ADD COLUMN notes VARCHAR(255) NULL;

-- 3b. Modify an existing column's data type / length
ALTER TABLE Office_Assets
    MODIFY COLUMN asset_name VARCHAR(150) NOT NULL;

-- 3c. Rename a column (MySQL 8.0+ syntax)
ALTER TABLE Office_Assets
    RENAME COLUMN notes TO maintenance_notes;

-- 3d. Drop a column
ALTER TABLE Office_Assets
    DROP COLUMN maintenance_notes;

-- Verify updated table structure
SHOW CREATE TABLE Office_Assets;

-- 4. DROP TABLE & CLEANUP
-- ----------------------------------------------------------------------------
-- Create a temporary staging table and demonstrate dropping it safely
CREATE TABLE Staging_Import (
    id INT PRIMARY KEY,
    raw_payload VARCHAR(255)
);

DROP TABLE IF EXISTS Staging_Import;

-- Clean up the isolated demo database after verification
DROP TABLE IF EXISTS Office_Assets;
DROP DATABASE IF EXISTS sql_basics_demo;
