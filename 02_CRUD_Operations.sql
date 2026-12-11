-- ============================================================================
-- File:        02_CRUD_Operations.sql
-- Topic:       CRUD Operations & Result Shaping (DML & DQL)
-- Covers:      INSERT, SELECT, WHERE, UPDATE, DELETE, ORDER BY, LIMIT,
--              DISTINCT, and safe DML inside Transactions
-- Prerequisite: Execute `database/sample_data.sql` first.
-- ============================================================================

USE employee_management;

-- ============================================================================
-- 1. SELECT, ALIASES, AND COMPUTED COLUMNS (READ)
-- ============================================================================

-- 1a. Retrieve specific columns with readable aliases and computed monthly pay
SELECT
    employee_id,
    CONCAT(first_name, ' ', last_name) AS full_name,
    job_title,
    salary AS annual_salary,
    ROUND(salary / 12, 2) AS monthly_salary
FROM Employees;

-- ============================================================================
-- 2. DISTINCT (REMOVING DUPLICATE VALUES FROM OUTPUT)
-- ============================================================================

-- 2a. Unique job titles across the company
SELECT DISTINCT job_title
FROM Employees
ORDER BY job_title;

-- 2b. Unique combinations of department and employment status
SELECT DISTINCT department_id, employment_status
FROM Employees
ORDER BY department_id, employment_status;

-- ============================================================================
-- 3. WHERE CLAUSE FILTERING
-- ============================================================================

-- 3a. Comparison and logical operators (Active engineers earning >= 90,000)
SELECT employee_id, first_name, last_name, job_title, salary
FROM Employees
WHERE department_id = 1
  AND employment_status = 'Active'
  AND salary >= 90000.00;

-- 3b. BETWEEN for inclusive ranges (salaries between 60,000 and 110,000)
SELECT employee_id, first_name, last_name, salary
FROM Employees
WHERE salary BETWEEN 60000.00 AND 110000.00
ORDER BY salary DESC;

-- 3c. IN for matching against a list of values
SELECT project_id, project_name, status, budget
FROM Projects
WHERE status IN ('In Progress', 'On Hold');

-- 3d. LIKE for pattern matching (titles containing 'Engineer')
SELECT employee_id, first_name, last_name, job_title
FROM Employees
WHERE job_title LIKE '%Engineer%';

-- 3e. IS NULL / IS NOT NULL for handling missing values
SELECT employee_id, first_name, last_name, phone, department_id
FROM Employees
WHERE department_id IS NULL
   OR phone IS NULL;

-- ============================================================================
-- 4. ORDER BY & LIMIT (SORTING AND PAGINATION)
-- ============================================================================

-- 4a. Multi-column sorting: department ascending, salary descending
SELECT employee_id, first_name, last_name, department_id, salary
FROM Employees
WHERE department_id IS NOT NULL
ORDER BY department_id ASC, salary DESC;

-- 4b. Top 5 highest-paid active employees
SELECT employee_id, first_name, last_name, job_title, salary
FROM Employees
WHERE employment_status = 'Active'
ORDER BY salary DESC, employee_id ASC
LIMIT 5;

-- 4c. Pagination using LIMIT and OFFSET (Page 2: rows 6 through 10)
SELECT employee_id, first_name, last_name, job_title
FROM Employees
ORDER BY employee_id ASC
LIMIT 5 OFFSET 5;

-- ============================================================================
-- 5. INSERT, UPDATE, AND DELETE (PROTECTED BY TRANSACTION)
--    Using START TRANSACTION ... ROLLBACK keeps the baseline dataset intact
--    for subsequent practice modules while verifying every DML statement.
-- ============================================================================
START TRANSACTION;

-- 5a. Single-row INSERT
INSERT INTO Employees (
    first_name, last_name, email, phone, job_title,
    department_id, manager_id, salary, hire_date, employment_status
) VALUES (
    'Maya', 'Deshmukh', 'maya.deshmukh@company.internal', '+91-98100-10099',
    'QA Automation Engineer', 1, 2, 76000.00, CURDATE(), 'Active'
);

-- 5b. Multi-row INSERT into Projects
INSERT INTO Projects (project_name, department_id, start_date, budget, status) VALUES
    ('API Rate Limiter', 1, CURDATE(), 75000.00, 'Planned'),
    ('HR Onboarding Portal', 5, CURDATE(), 50000.00, 'Planned');

SAVEPOINT after_inserts;

-- 5c. UPDATE a specific record using WHERE
UPDATE Employees
SET salary = salary * 1.10,
    job_title = 'Senior QA Automation Engineer'
WHERE email = 'maya.deshmukh@company.internal';

SELECT employee_id, first_name, last_name, job_title, salary
FROM Employees
WHERE email = 'maya.deshmukh@company.internal';

-- 5d. DELETE targeted test records using WHERE
DELETE FROM Employees
WHERE email = 'maya.deshmukh@company.internal';

DELETE FROM Projects
WHERE project_name IN ('API Rate Limiter', 'HR Onboarding Portal');

-- Roll back the transaction so the seed dataset remains unchanged
ROLLBACK;
