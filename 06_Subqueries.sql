-- ============================================================================
-- File:        06_Subqueries.sql
-- Topic:       Single-Row, Multi-Row, Correlated Subqueries, IN & EXISTS
-- Covers:      Scalar subqueries, IN, NOT IN, ANY, ALL, EXISTS, NOT EXISTS,
--              correlated subqueries, and derived tables
-- Prerequisite: Execute `database/sample_data.sql` first.
-- ============================================================================

USE employee_management;

-- ============================================================================
-- 1. SINGLE-ROW (SCALAR) SUBQUERIES
--    Returns exactly one row and one column. Used with =, >, <, >=, <=, <>
-- ============================================================================

-- 1a. Employees earning strictly above the company-wide average salary
SELECT
    employee_id,
    CONCAT(first_name, ' ', last_name) AS employee_name,
    job_title,
    salary
FROM Employees
WHERE salary > (SELECT AVG(salary) FROM Employees)
ORDER BY salary DESC;

-- 1b. Employee(s) with the highest salary in the company
SELECT
    employee_id,
    CONCAT(first_name, ' ', last_name) AS employee_name,
    job_title,
    salary
FROM Employees
WHERE salary = (SELECT MAX(salary) FROM Employees);

-- 1c. Scalar subquery in the SELECT list: show each employee alongside company avg
SELECT
    employee_id,
    CONCAT(first_name, ' ', last_name) AS employee_name,
    salary,
    ROUND((SELECT AVG(salary) FROM Employees), 2) AS company_avg_salary,
    ROUND(salary - (SELECT AVG(salary) FROM Employees), 2) AS diff_from_avg
FROM Employees
ORDER BY diff_from_avg DESC;

-- ============================================================================
-- 2. MULTIPLE-ROW SUBQUERIES (IN, ANY, ALL)
-- ============================================================================

-- 2a. IN: Find all employees located in Bengaluru offices
SELECT
    employee_id,
    CONCAT(first_name, ' ', last_name) AS employee_name,
    job_title,
    department_id
FROM Employees
WHERE department_id IN (
    SELECT department_id
    FROM Departments
    WHERE location = 'Bengaluru'
)
ORDER BY employee_id;

-- 2b. ALL: Employees who earn more than EVERY employee in Sales & Marketing
SELECT
    employee_id,
    CONCAT(first_name, ' ', last_name) AS employee_name,
    salary
FROM Employees
WHERE salary > ALL (
    SELECT e.salary
    FROM Employees AS e
    JOIN Departments AS d ON e.department_id = d.department_id
    WHERE d.department_name = 'Sales & Marketing'
)
ORDER BY salary DESC;

-- 2c. ANY: Employees who earn more than AT LEAST ONE employee in Engineering
SELECT
    employee_id,
    CONCAT(first_name, ' ', last_name) AS employee_name,
    department_id,
    salary
FROM Employees
WHERE salary > ANY (
    SELECT e.salary
    FROM Employees AS e
    JOIN Departments AS d ON e.department_id = d.department_id
    WHERE d.department_name = 'Engineering'
)
ORDER BY salary DESC;

-- ============================================================================
-- 3. IN vs EXISTS (AND WHY NOT EXISTS IS SAFER THAN NOT IN WITH NULLS)
-- ============================================================================

-- 3a. IN: Employees assigned to at least one project
SELECT
    employee_id,
    CONCAT(first_name, ' ', last_name) AS employee_name,
    job_title
FROM Employees
WHERE employee_id IN (
    SELECT DISTINCT employee_id
    FROM Employee_Project
)
ORDER BY employee_id;

-- 3b. EXISTS: Same goal using EXISTS (short-circuits on first match)
SELECT
    e.employee_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    e.job_title
FROM Employees AS e
WHERE EXISTS (
    SELECT 1
    FROM Employee_Project AS ep
    WHERE ep.employee_id = e.employee_id
)
ORDER BY e.employee_id;

-- 3c. NOT EXISTS: Departments that have NO employees
--     Note: If a subquery for NOT IN can return NULL (e.g., Employees.department_id),
--     NOT IN evaluates to UNKNOWN and returns 0 rows! NOT EXISTS is NULL-safe.
SELECT
    d.department_id,
    d.department_name,
    d.location
FROM Departments AS d
WHERE NOT EXISTS (
    SELECT 1
    FROM Employees AS e
    WHERE e.department_id = d.department_id
);

-- 3d. NOT EXISTS: Projects with no assigned employees
SELECT
    p.project_id,
    p.project_name,
    p.status
FROM Projects AS p
WHERE NOT EXISTS (
    SELECT 1
    FROM Employee_Project AS ep
    WHERE ep.project_id = p.project_id
);

-- ============================================================================
-- 4. CORRELATED SUBQUERIES
--    Inner query references a column from the outer query and runs per row.
-- ============================================================================

-- 4a. Employees earning more than the average salary of their own department
SELECT
    e.employee_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    d.department_name,
    e.salary
FROM Employees AS e
JOIN Departments AS d
  ON e.department_id = d.department_id
WHERE e.salary > (
    SELECT AVG(e2.salary)
    FROM Employees AS e2
    WHERE e2.department_id = e.department_id
)
ORDER BY d.department_name, e.salary DESC;

-- 4b. Highest-paid employee(s) in each department using a correlated subquery
SELECT
    e.employee_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    d.department_name,
    e.salary
FROM Employees AS e
JOIN Departments AS d
  ON e.department_id = d.department_id
WHERE e.salary = (
    SELECT MAX(e2.salary)
    FROM Employees AS e2
    WHERE e2.department_id = e.department_id
)
ORDER BY e.salary DESC;

-- 4c. Employees assigned to 2 or more projects using a correlated count
SELECT
    e.employee_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    e.job_title
FROM Employees AS e
WHERE (
    SELECT COUNT(*)
    FROM Employee_Project AS ep
    WHERE ep.employee_id = e.employee_id
) >= 2
ORDER BY e.employee_id;

-- ============================================================================
-- 5. DERIVED TABLES (SUBQUERY IN THE FROM CLAUSE)
-- ============================================================================
SELECT
    d.department_name,
    dept_stats.headcount,
    dept_stats.avg_salary,
    d.budget
FROM (
    SELECT
        department_id,
        COUNT(*)              AS headcount,
        ROUND(AVG(salary), 2) AS avg_salary
    FROM Employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id
) AS dept_stats
JOIN Departments AS d
  ON dept_stats.department_id = d.department_id
WHERE dept_stats.avg_salary > 80000.00
ORDER BY dept_stats.avg_salary DESC;
