-- ============================================================================
-- File:        05_Joins.sql
-- Topic:       Relational Table Joins in MySQL 8
-- Covers:      INNER JOIN, LEFT JOIN, RIGHT JOIN, CROSS JOIN, SELF JOIN
-- Prerequisite: Execute `database/sample_data.sql` first.
-- ============================================================================

USE employee_management;

-- ============================================================================
-- 1. INNER JOIN (MATCHING ROWS IN BOTH TABLES)
-- ============================================================================

-- 1a. Two-table INNER JOIN: employees with their assigned department
--     (Excludes employees whose department_id IS NULL and Legal with 0 staff)
SELECT
    e.employee_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    e.job_title,
    d.department_name,
    d.location
FROM Employees AS e
INNER JOIN Departments AS d
        ON e.department_id = d.department_id
ORDER BY d.department_name, e.employee_id;

-- 1b. Multi-table INNER JOIN: employees, departments, and assigned projects
SELECT
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    COALESCE(d.department_name, 'Unassigned') AS department_name,
    p.project_name,
    ep.role_name,
    ep.hours_allocated
FROM Employees AS e
INNER JOIN Employee_Project AS ep
        ON e.employee_id = ep.employee_id
INNER JOIN Projects AS p
        ON ep.project_id = p.project_id
LEFT JOIN Departments AS d
       ON e.department_id = d.department_id
ORDER BY p.project_name, ep.hours_allocated DESC;

-- ============================================================================
-- 2. LEFT JOIN (ALL ROWS FROM LEFT TABLE + MATCHING ROWS FROM RIGHT TABLE)
-- ============================================================================

-- 2a. List ALL employees, including those without a department
SELECT
    e.employee_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    e.job_title,
    COALESCE(d.department_name, 'No Department Assigned') AS department_name
FROM Employees AS e
LEFT JOIN Departments AS d
       ON e.department_id = d.department_id
ORDER BY e.employee_id;

-- 2b. Left anti-join pattern: find employees NOT assigned to any project
SELECT
    e.employee_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    e.job_title,
    e.employment_status
FROM Employees AS e
LEFT JOIN Employee_Project AS ep
       ON e.employee_id = ep.employee_id
WHERE ep.project_id IS NULL
ORDER BY e.employee_id;

-- 2c. Find departments that have zero employees
SELECT
    d.department_id,
    d.department_name,
    d.location
FROM Departments AS d
LEFT JOIN Employees AS e
       ON d.department_id = e.department_id
WHERE e.employee_id IS NULL;

-- ============================================================================
-- 3. RIGHT JOIN (ALL ROWS FROM RIGHT TABLE + MATCHING ROWS FROM LEFT TABLE)
-- ============================================================================

-- 3a. List ALL departments (including Legal & Compliance with 0 employees)
--     paired with their employees
SELECT
    d.department_id,
    d.department_name,
    e.employee_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name
FROM Employees AS e
RIGHT JOIN Departments AS d
        ON e.department_id = d.department_id
ORDER BY d.department_id, e.employee_id;

-- 3b. List ALL projects, including projects with zero assigned employees
SELECT
    p.project_id,
    p.project_name,
    p.status,
    ep.employee_id,
    ep.role_name
FROM Employee_Project AS ep
RIGHT JOIN Projects AS p
        ON ep.project_id = p.project_id
ORDER BY p.project_id, ep.employee_id;

-- ============================================================================
-- 4. CROSS JOIN (CARTESIAN PRODUCT)
-- ============================================================================

-- 4a. Generate every (Department, Project Status) combination for reporting matrices
SELECT
    d.department_name,
    s.status_label
FROM Departments AS d
CROSS JOIN (
    SELECT 'Planned'     AS status_label UNION ALL
    SELECT 'In Progress' AS status_label UNION ALL
    SELECT 'Completed'   AS status_label UNION ALL
    SELECT 'On Hold'     AS status_label
) AS s
ORDER BY d.department_name, FIELD(s.status_label, 'Planned', 'In Progress', 'Completed', 'On Hold');

-- ============================================================================
-- 5. SELF JOIN (JOINING A TABLE TO ITSELF)
-- ============================================================================

-- 5a. Employee-to-Manager reporting hierarchy (LEFT JOIN retains top-level leads)
SELECT
    e.employee_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    e.job_title,
    COALESCE(CONCAT(m.first_name, ' ', m.last_name), 'Top-Level / No Manager') AS manager_name,
    m.job_title AS manager_title
FROM Employees AS e
LEFT JOIN Employees AS m
       ON e.manager_id = m.employee_id
ORDER BY m.employee_id IS NULL DESC, manager_name, e.employee_id;

-- 5b. Peer pairs: employees working in the same department (e1.id < e2.id avoids duplicates)
SELECT
    d.department_name,
    CONCAT(e1.first_name, ' ', e1.last_name) AS employee_one,
    CONCAT(e2.first_name, ' ', e2.last_name) AS employee_two
FROM Employees AS e1
INNER JOIN Employees AS e2
        ON e1.department_id = e2.department_id
       AND e1.employee_id < e2.employee_id
INNER JOIN Departments AS d
        ON e1.department_id = d.department_id
ORDER BY d.department_name, e1.employee_id, e2.employee_id;
