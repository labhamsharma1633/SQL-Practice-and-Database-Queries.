-- ============================================================================
-- File:        04_Aggregate_Functions.sql
-- Topic:       Aggregate Functions, Grouping & Group Filtering
-- Covers:      COUNT, SUM, AVG, MIN, MAX, GROUP BY, HAVING, WITH ROLLUP
-- Prerequisite: Execute `database/sample_data.sql` first.
-- ============================================================================

USE employee_management;

-- ============================================================================
-- 1. COMPANY-WIDE AGGREGATES (COUNT, SUM, AVG, MIN, MAX)
-- ============================================================================

-- 1a. Notice the difference between COUNT(*), COUNT(column), and COUNT(DISTINCT)
SELECT
    COUNT(*)                        AS total_employees,
    COUNT(department_id)            AS employees_with_department,
    COUNT(phone)                    AS employees_with_phone,
    COUNT(DISTINCT department_id)   AS active_department_count,
    SUM(salary)                     AS total_annual_payroll,
    ROUND(AVG(salary), 2)           AS average_salary,
    MIN(salary)                     AS lowest_salary,
    MAX(salary)                     AS highest_salary
FROM Employees;

-- 1b. Aggregate metrics restricted to Active employees only
SELECT
    COUNT(*)              AS active_headcount,
    SUM(salary)           AS active_payroll,
    ROUND(AVG(salary), 2) AS avg_active_salary
FROM Employees
WHERE employment_status = 'Active';

-- ============================================================================
-- 2. GROUP BY (SINGLE-COLUMN AND MULTI-COLUMN GROUPING)
-- ============================================================================

-- 2a. Headcount and salary summary per department
SELECT
    COALESCE(d.department_name, 'Unassigned') AS department_name,
    COUNT(e.employee_id)                      AS employee_count,
    SUM(e.salary)                             AS total_payroll,
    ROUND(AVG(e.salary), 2)                   AS avg_salary,
    MIN(e.salary)                             AS min_salary,
    MAX(e.salary)                             AS max_salary
FROM Departments AS d
LEFT JOIN Employees AS e
       ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name
ORDER BY total_payroll DESC;

-- 2b. Headcount and average salary by employment status
SELECT
    employment_status,
    COUNT(*)              AS employee_count,
    ROUND(AVG(salary), 2) AS avg_salary
FROM Employees
GROUP BY employment_status
ORDER BY employee_count DESC;

-- 2c. Multi-column GROUP BY: headcount by department and employment status
SELECT
    d.department_name,
    e.employment_status,
    COUNT(*)    AS employee_count,
    SUM(e.salary) AS status_payroll
FROM Employees AS e
JOIN Departments AS d
  ON e.department_id = d.department_id
GROUP BY d.department_name, e.employment_status
ORDER BY d.department_name, e.employment_status;

-- 2d. Project workload summary using Employee_Project
SELECT
    p.project_name,
    p.status,
    COUNT(ep.employee_id)                AS assigned_staff,
    COALESCE(SUM(ep.hours_allocated), 0) AS total_weekly_hours
FROM Projects AS p
LEFT JOIN Employee_Project AS ep
       ON p.project_id = ep.project_id
GROUP BY p.project_id, p.project_name, p.status
ORDER BY total_weekly_hours DESC;

-- ============================================================================
-- 3. HAVING CLAUSE (FILTERING GROUPS AFTER AGGREGATION)
--    WHERE filters rows BEFORE grouping; HAVING filters groups AFTER grouping.
-- ============================================================================

-- 3a. Departments with at least 3 employees
SELECT
    d.department_name,
    COUNT(e.employee_id)  AS headcount,
    ROUND(AVG(e.salary), 2) AS avg_salary
FROM Departments AS d
JOIN Employees AS e
  ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name
HAVING COUNT(e.employee_id) >= 3
ORDER BY headcount DESC;

-- 3b. Active employees whose total payroll per department exceeds 250,000
SELECT
    d.department_name,
    COUNT(e.employee_id) AS active_headcount,
    SUM(e.salary)        AS active_payroll
FROM Employees AS e
JOIN Departments AS d
  ON e.department_id = d.department_id
WHERE e.employment_status = 'Active'
GROUP BY d.department_id, d.department_name
HAVING SUM(e.salary) > 250000.00
ORDER BY active_payroll DESC;

-- 3c. Employees allocated to more than 35 total project hours per week
SELECT
    e.employee_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    COUNT(ep.project_id)                   AS project_count,
    SUM(ep.hours_allocated)                AS total_hours
FROM Employees AS e
JOIN Employee_Project AS ep
  ON e.employee_id = ep.employee_id
GROUP BY e.employee_id, e.first_name, e.last_name
HAVING SUM(ep.hours_allocated) > 35.00
ORDER BY total_hours DESC;

-- ============================================================================
-- 4. GROUP BY WITH ROLLUP (SUBTOTALS AND GRAND TOTAL)
-- ============================================================================
SELECT
    COALESCE(d.department_name, 'GRAND TOTAL') AS department_name,
    COUNT(e.employee_id)                       AS employee_count,
    SUM(e.salary)                              AS total_payroll
FROM Employees AS e
JOIN Departments AS d
  ON e.department_id = d.department_id
GROUP BY d.department_name WITH ROLLUP;
