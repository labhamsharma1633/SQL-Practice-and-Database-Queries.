-- ============================================================================
-- File:        03_Constraints.sql
-- Topic:       MySQL 8 Integrity Constraints
-- Covers:      PRIMARY KEY, FOREIGN KEY, UNIQUE, NOT NULL, DEFAULT, CHECK
-- Prerequisite: Execute `database/sample_data.sql` first.
-- ============================================================================

USE employee_management;

-- ============================================================================
-- 1. INSPECT CONSTRAINTS ON THE CORE SCHEMA
-- ============================================================================
SELECT
    TABLE_NAME,
    CONSTRAINT_NAME,
    CONSTRAINT_TYPE
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
WHERE TABLE_SCHEMA = 'employee_management'
ORDER BY TABLE_NAME, CONSTRAINT_TYPE, CONSTRAINT_NAME;

-- Inspect Foreign Key relationships and referential actions
SELECT
    kcu.TABLE_NAME,
    kcu.COLUMN_NAME,
    kcu.REFERENCED_TABLE_NAME,
    kcu.REFERENCED_COLUMN_NAME,
    rc.UPDATE_RULE,
    rc.DELETE_RULE
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE AS kcu
JOIN INFORMATION_SCHEMA.REFERENTIAL_CONSTRAINTS AS rc
  ON kcu.CONSTRAINT_SCHEMA = rc.CONSTRAINT_SCHEMA
 AND kcu.CONSTRAINT_NAME = rc.CONSTRAINT_NAME
WHERE kcu.TABLE_SCHEMA = 'employee_management'
  AND kcu.REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY kcu.TABLE_NAME;

-- ============================================================================
-- 2. CREATE A TABLE DEMONSTRATING ALL SIX CONSTRAINTS TOGETHER
-- ============================================================================
DROP TABLE IF EXISTS Employee_Certifications;

CREATE TABLE Employee_Certifications (
    -- PRIMARY KEY (single-column surrogate key)
    certification_id   INT AUTO_INCREMENT PRIMARY KEY,

    -- NOT NULL + FOREIGN KEY (CASCADE delete when employee is removed)
    employee_id        INT NOT NULL,

    -- NOT NULL + DEFAULT
    certification_name VARCHAR(120) NOT NULL,
    issuing_org        VARCHAR(100) NOT NULL DEFAULT 'Internal Academy',
    credential_code    VARCHAR(60) NOT NULL,
    score_percent      DECIMAL(5, 2) NOT NULL DEFAULT 100.00,
    issued_date        DATE NOT NULL DEFAULT (CURRENT_DATE),
    expiry_date        DATE NULL,

    -- UNIQUE constraint (no two rows can share the same credential_code)
    CONSTRAINT uq_credential_code UNIQUE (credential_code),

    -- Composite UNIQUE constraint (one employee cannot hold duplicate active certs)
    CONSTRAINT uq_emp_cert_date UNIQUE (employee_id, certification_name, issued_date),

    -- CHECK constraints (enforced natively in MySQL 8.0.16+)
    CONSTRAINT chk_score_range CHECK (score_percent >= 0.00 AND score_percent <= 100.00),
    CONSTRAINT chk_cert_dates CHECK (expiry_date IS NULL OR expiry_date > issued_date),

    -- FOREIGN KEY constraint
    CONSTRAINT fk_cert_employee
        FOREIGN KEY (employee_id) REFERENCES Employees(employee_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ============================================================================
-- 3. VALID INSERTS & DEFAULT VALUE VERIFICATION
-- ============================================================================
START TRANSACTION;

-- Uses explicit values
INSERT INTO Employee_Certifications (
    employee_id, certification_name, issuing_org, credential_code,
    score_percent, issued_date, expiry_date
) VALUES (
    7, 'AWS Certified Solutions Architect', 'Amazon Web Services',
    'AWS-SA-2025-007', 91.50, '2025-02-01', '2028-02-01'
);

-- Relies on DEFAULT values for issuing_org, score_percent, and issued_date
INSERT INTO Employee_Certifications (
    employee_id, certification_name, credential_code
) VALUES (
    14, 'MySQL 8 Database Fundamentals', 'INT-SQL-2025-014'
);

SELECT
    certification_id,
    employee_id,
    certification_name,
    issuing_org,
    credential_code,
    score_percent,
    issued_date,
    expiry_date
FROM Employee_Certifications;

ROLLBACK;

-- ============================================================================
-- 4. CONSTRAINT VIOLATION REFERENCE EXAMPLES (INTENTIONALLY COMMENTED OUT)
--    Uncomment any single statement below to observe MySQL 8 enforcement:
-- ============================================================================

-- 4a. NOT NULL violation -> Error 1048: Column 'certification_name' cannot be null
-- INSERT INTO Employee_Certifications (employee_id, certification_name, credential_code)
-- VALUES (7, NULL, 'ERR-NULL-001');

-- 4b. UNIQUE violation -> Error 1062: Duplicate entry 'kabir.sharma@company.internal'
-- INSERT INTO Employees (first_name, last_name, email, job_title, salary, hire_date)
-- VALUES ('Test', 'User', 'kabir.sharma@company.internal', 'Engineer', 70000.00, '2025-01-01');

-- 4c. FOREIGN KEY violation -> Error 1452: Cannot add or update a child row
-- INSERT INTO Employee_Certifications (employee_id, certification_name, credential_code)
-- VALUES (9999, 'Invalid Employee Cert', 'ERR-FK-9999');

-- 4d. CHECK constraint violation -> Error 3819: Check constraint 'chk_score_range' is violated
-- INSERT INTO Employee_Certifications (employee_id, certification_name, credential_code, score_percent)
-- VALUES (7, 'Invalid Score Cert', 'ERR-CHK-105', 105.00);

-- 4e. CHECK date violation -> Error 3819: Check constraint 'chk_cert_dates' is violated
-- INSERT INTO Employee_Certifications (employee_id, certification_name, credential_code, issued_date, expiry_date)
-- VALUES (7, 'Expired Before Issue', 'ERR-DATE-001', '2025-05-01', '2024-05-01');

-- 4f. PRIMARY KEY violation -> Error 1062: Duplicate entry '1-1' for key 'employee_project.PRIMARY'
-- INSERT INTO Employee_Project (employee_id, project_id, role_name)
-- VALUES (1, 1, 'Duplicate Assignment');

-- Clean up the demonstration table
DROP TABLE IF EXISTS Employee_Certifications;
