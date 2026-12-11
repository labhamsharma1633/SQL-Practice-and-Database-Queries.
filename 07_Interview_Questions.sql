-- ============================================================================
-- File:        07_Interview_Questions.sql
-- Topic:       22 Commonly Asked MySQL 8 SQL Interview Problems & Solutions
-- Prerequisite: Execute `database/sample_data.sql` first.
-- ============================================================================

USE employee_management;

-- ============================================================================
-- Q1. Find employees earning more than 60,000.
-- ============================================================================
SELECT
    employee_id,
    CONCAT(first_name, ' ', last_name) AS employee_name,
    job_title,
    salary
FROM Employees
WHERE salary > 60000.00
ORDER BY salary DESC;

-- ============================================================================
-- Q2. Find the second-highest salary in the company.
--     Approach A: Scalar subquery (returns NULL cleanly if < 2 distinct values).
-- ============================================================================
SELECT MAX(salary) AS second_highest_salary
FROM Employees
WHERE salary < (SELECT MAX(salary) FROM Employees);

-- Approach B: Window function DENSE_RANK() (handles ties and generalizes to Nth)
WITH RankedSalaries AS (
    SELECT
        salary,
        DENSE_RANK() OVER (ORDER BY salary DESC) AS salary_rank
    FROM Employees
)
SELECT DISTINCT salary AS second_highest_salary
FROM RankedSalaries
WHERE salary_rank = 2;

-- ============================================================================
-- Q3. Find the Nth highest salary (e.g., 3rd highest distinct salary).
-- ============================================================================
WITH SalaryRanks AS (
    SELECT
        employee_id,
        CONCAT(first_name, ' ', last_name) AS employee_name,
        salary,
        DENSE_RANK() OVER (ORDER BY salary DESC) AS rnk
    FROM Employees
)
SELECT employee_id, employee_name, salary
FROM SalaryRanks
WHERE rnk = 3;

-- ============================================================================
-- Q4. Find the top three highest-paid employees.
--     Note: Uses DENSE_RANK() so tied earners at the 3rd tier are not dropped.
-- ============================================================================
WITH TopEarners AS (
    SELECT
        employee_id,
        CONCAT(first_name, ' ', last_name) AS employee_name,
        job_title,
        salary,
        DENSE_RANK() OVER (ORDER BY salary DESC) AS salary_rank
    FROM Employees
)
SELECT employee_id, employee_name, job_title, salary, salary_rank
FROM TopEarners
WHERE salary_rank <= 3
ORDER BY salary DESC, employee_id ASC;

-- ============================================================================
-- Q5. Find duplicate records (and deduplicate a staging table).
--     Part A: Find employees sharing the same (first_name, last_name)
-- ============================================================================
SELECT
    first_name,
    last_name,
    COUNT(*) AS occurrence_count
FROM Employees
GROUP BY first_name, last_name
HAVING COUNT(*) > 1;

-- Part B: Classic interview scenario — detect and remove duplicate email rows
--         from an unindexed staging import using ROW_NUMBER().
--         (Uses a standard staging table cleaned up afterward, since MySQL
--          cannot reference a TEMPORARY table twice in a single DELETE.)
DROP TABLE IF EXISTS Staging_Candidate_Import;

CREATE TABLE Staging_Candidate_Import (
    import_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email     VARCHAR(120) NOT NULL
);

INSERT INTO Staging_Candidate_Import (full_name, email) VALUES
    ('Sanya Gupta',  'sanya@example.com'),
    ('Sanya Gupta',  'sanya@example.com'),
    ('Devansh Roy',  'devansh@example.com'),
    ('Devansh Roy',  'devansh@example.com'),
    ('Devansh Roy',  'devansh@example.com'),
    ('Ira Nair',     'ira@example.com');

-- Identify duplicate emails
SELECT email, COUNT(*) AS duplicate_count
FROM Staging_Candidate_Import
GROUP BY email
HAVING COUNT(*) > 1;

-- Delete duplicates while keeping the earliest import_id per email
DELETE ci
FROM Staging_Candidate_Import AS ci
JOIN (
    SELECT
        import_id,
        ROW_NUMBER() OVER (PARTITION BY email ORDER BY import_id ASC) AS rn
    FROM Staging_Candidate_Import
) AS ranked
  ON ci.import_id = ranked.import_id
WHERE ranked.rn > 1;

SELECT * FROM Staging_Candidate_Import ORDER BY import_id;
DROP TABLE IF EXISTS Staging_Candidate_Import;

-- ============================================================================
-- Q6. Find employees earning more than their department's average salary.
-- ============================================================================
WITH DeptAverages AS (
    SELECT
        department_id,
        ROUND(AVG(salary), 2) AS dept_avg_salary
    FROM Employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id
)
SELECT
    e.employee_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    d.department_name,
    e.salary,
    da.dept_avg_salary
FROM Employees AS e
JOIN Departments AS d  ON e.department_id = d.department_id
JOIN DeptAverages AS da ON e.department_id = da.department_id
WHERE e.salary > da.dept_avg_salary
ORDER BY d.department_name, e.salary DESC;

-- ============================================================================
-- Q7. Find the highest salary in each department.
-- ============================================================================
WITH DeptSalaryRank AS (
    SELECT
        e.employee_id,
        CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
        d.department_name,
        e.salary,
        DENSE_RANK() OVER (PARTITION BY e.department_id ORDER BY e.salary DESC) AS rnk
    FROM Employees AS e
    JOIN Departments AS d ON e.department_id = d.department_id
)
SELECT department_name, employee_id, employee_name, salary AS highest_salary
FROM DeptSalaryRank
WHERE rnk = 1
ORDER BY salary DESC;

-- ============================================================================
-- Q8. Find employees who joined in the current year.
-- ============================================================================
SELECT
    employee_id,
    CONCAT(first_name, ' ', last_name) AS employee_name,
    job_title,
    hire_date
FROM Employees
WHERE YEAR(hire_date) = YEAR(CURDATE())
ORDER BY hire_date DESC;

-- ============================================================================
-- Q9. Swap two column values (MySQL-safe patterns inside a transaction).
--     Important MySQL detail: `UPDATE t SET a = b, b = a` evaluates left-to-right
--     in MySQL, so `b` would receive the *new* value of `a` instead of swapping!
--     Safe Pattern A: Swap two columns on the same row using a session variable.
--     Safe Pattern B: Swap a single column's values between two rows using CASE.
-- ============================================================================
START TRANSACTION;

-- Pattern A: Safely swap `first_name` and `last_name` for employee_id = 19
UPDATE Employees
SET first_name = (@prev_first := first_name),
    first_name = last_name,
    last_name  = @prev_first
WHERE employee_id = 19;

SELECT employee_id, first_name, last_name
FROM Employees
WHERE employee_id = 19;

-- Pattern B: Swap `job_title` values between two employees (9 and 10)
--            Capture values first so MySQL's row-by-row UPDATE doesn't read a mutated row.
SELECT job_title INTO @jt_9  FROM Employees WHERE employee_id = 9;
SELECT job_title INTO @jt_10 FROM Employees WHERE employee_id = 10;

UPDATE Employees
SET job_title = CASE employee_id
    WHEN 9  THEN @jt_10
    WHEN 10 THEN @jt_9
END
WHERE employee_id IN (9, 10);

SELECT employee_id, first_name, last_name, job_title
FROM Employees
WHERE employee_id IN (9, 10);

ROLLBACK;

-- ============================================================================
-- Q10. Find departments with more than five employees.
-- ============================================================================
SELECT
    d.department_id,
    d.department_name,
    COUNT(e.employee_id) AS employee_count
FROM Departments AS d
JOIN Employees AS e ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name
HAVING COUNT(e.employee_id) > 5
ORDER BY employee_count DESC;

-- ============================================================================
-- Q11. Find employees without a department.
-- ============================================================================
SELECT
    employee_id,
    CONCAT(first_name, ' ', last_name) AS employee_name,
    job_title,
    hire_date
FROM Employees
WHERE department_id IS NULL
ORDER BY employee_id;

-- ============================================================================
-- Q12. Find departments that have no employees.
-- ============================================================================
SELECT
    d.department_id,
    d.department_name,
    d.location
FROM Departments AS d
LEFT JOIN Employees AS e ON d.department_id = e.department_id
WHERE e.employee_id IS NULL;

-- ============================================================================
-- Q13. Find employees who earn more than their direct manager.
-- ============================================================================
SELECT
    e.employee_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    e.salary                               AS employee_salary,
    CONCAT(m.first_name, ' ', m.last_name) AS manager_name,
    m.salary                               AS manager_salary
FROM Employees AS e
JOIN Employees AS m ON e.manager_id = m.employee_id
WHERE e.salary > m.salary;

-- ============================================================================
-- Q14. Rank employees within each department by salary (ROW_NUMBER, RANK, DENSE_RANK).
-- ============================================================================
SELECT
    d.department_name,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    e.salary,
    ROW_NUMBER() OVER (PARTITION BY d.department_id ORDER BY e.salary DESC, e.employee_id) AS row_num,
    RANK()       OVER (PARTITION BY d.department_id ORDER BY e.salary DESC)                AS dept_rank,
    DENSE_RANK() OVER (PARTITION BY d.department_id ORDER BY e.salary DESC)                AS dept_dense_rank
FROM Employees AS e
JOIN Departments AS d ON e.department_id = d.department_id
ORDER BY d.department_name, e.salary DESC;

-- ============================================================================
-- Q15. Calculate a running total of company payroll ordered by hire date.
-- ============================================================================
SELECT
    employee_id,
    CONCAT(first_name, ' ', last_name) AS employee_name,
    hire_date,
    salary,
    SUM(salary) OVER (ORDER BY hire_date ASC, employee_id ASC) AS cumulative_payroll
FROM Employees
ORDER BY hire_date ASC, employee_id ASC;

-- ============================================================================
-- Q16. Show each employee's salary vs. their department average using window AVG().
-- ============================================================================
SELECT
    e.employee_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    d.department_name,
    e.salary,
    ROUND(AVG(e.salary) OVER (PARTITION BY e.department_id), 2) AS dept_avg_salary,
    ROUND(e.salary - AVG(e.salary) OVER (PARTITION BY e.department_id), 2) AS diff_from_dept_avg
FROM Employees AS e
JOIN Departments AS d ON e.department_id = d.department_id
ORDER BY d.department_name, diff_from_dept_avg DESC;

-- ============================================================================
-- Q17. Find employees working on more than one project.
-- ============================================================================
SELECT
    e.employee_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    COUNT(ep.project_id)                   AS project_count,
    SUM(ep.hours_allocated)                AS total_weekly_hours
FROM Employees AS e
JOIN Employee_Project AS ep ON e.employee_id = ep.employee_id
GROUP BY e.employee_id, e.first_name, e.last_name
HAVING COUNT(ep.project_id) > 1
ORDER BY project_count DESC, total_weekly_hours DESC;

-- ============================================================================
-- Q18. Find projects with no employees assigned.
-- ============================================================================
SELECT
    p.project_id,
    p.project_name,
    p.status,
    p.budget
FROM Projects AS p
LEFT JOIN Employee_Project AS ep ON p.project_id = ep.project_id
WHERE ep.employee_id IS NULL;

-- ============================================================================
-- Q19. Find employees whose total allocated project hours exceed 40 hrs/week.
-- ============================================================================
SELECT
    e.employee_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    SUM(ep.hours_allocated)                AS total_hours_per_week
FROM Employees AS e
JOIN Employee_Project AS ep ON e.employee_id = ep.employee_id
GROUP BY e.employee_id, e.first_name, e.last_name
HAVING SUM(ep.hours_allocated) > 40.00
ORDER BY total_hours_per_week DESC;

-- ============================================================================
-- Q20. Find employees hired within the last 90 days.
-- ============================================================================
SELECT
    employee_id,
    CONCAT(first_name, ' ', last_name) AS employee_name,
    job_title,
    hire_date
FROM Employees
WHERE hire_date >= DATE_SUB(CURDATE(), INTERVAL 90 DAY)
  AND hire_date <= CURDATE()
ORDER BY hire_date DESC;

-- ============================================================================
-- Q21. Pivot / Conditional Aggregation: Count employees by status per department.
-- ============================================================================
SELECT
    d.department_name,
    COUNT(e.employee_id)                                              AS total_staff,
    SUM(CASE WHEN e.employment_status = 'Active'   THEN 1 ELSE 0 END) AS active_count,
    SUM(CASE WHEN e.employment_status = 'On Leave' THEN 1 ELSE 0 END) AS on_leave_count,
    SUM(CASE WHEN e.employment_status = 'Resigned' THEN 1 ELSE 0 END) AS resigned_count
FROM Departments AS d
LEFT JOIN Employees AS e ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name
ORDER BY total_staff DESC;

-- ============================================================================
-- Q22. Find the manager(s) with the most direct reports.
-- ============================================================================
WITH ManagerCounts AS (
    SELECT
        m.employee_id AS manager_id,
        CONCAT(m.first_name, ' ', m.last_name) AS manager_name,
        m.job_title,
        COUNT(e.employee_id) AS direct_reports,
        DENSE_RANK() OVER (ORDER BY COUNT(e.employee_id) DESC) AS rnk
    FROM Employees AS m
    JOIN Employees AS e ON e.manager_id = m.employee_id
    GROUP BY m.employee_id, m.first_name, m.last_name, m.job_title
)
SELECT manager_id, manager_name, job_title, direct_reports
FROM ManagerCounts
WHERE rnk = 1;
