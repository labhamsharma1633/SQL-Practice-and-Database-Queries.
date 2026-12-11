-- ============================================================================
-- File:        database/sample_data.sql
-- Description: Creates the `employee_management` schema and populates realistic
--              sample data for MySQL 8 practice, joins, aggregations,
--              subqueries, and interview problem solving.
-- Execution:   Run this file FIRST before modules 02 through 07.
-- MySQL Ver:   8.0+
-- ============================================================================

DROP DATABASE IF EXISTS employee_management;
CREATE DATABASE employee_management
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE employee_management;

-- ----------------------------------------------------------------------------
-- 1. Departments Table
-- ----------------------------------------------------------------------------
CREATE TABLE Departments (
    department_id   INT AUTO_INCREMENT PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL UNIQUE,
    location        VARCHAR(100) NOT NULL DEFAULT 'Bengaluru',
    budget          DECIMAL(14, 2) NOT NULL,
    created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_department_budget CHECK (budget > 0)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 2. Employees Table
--    Note: `department_id` allows NULL to support unassigned/onboarding staff
--          and LEFT/RIGHT JOIN practice. `manager_id` self-references
--          `employee_id` to model reporting hierarchies.
-- ----------------------------------------------------------------------------
CREATE TABLE Employees (
    employee_id       INT AUTO_INCREMENT PRIMARY KEY,
    first_name        VARCHAR(50) NOT NULL,
    last_name         VARCHAR(50) NOT NULL,
    email             VARCHAR(120) NOT NULL UNIQUE,
    phone             VARCHAR(20) NULL,
    job_title         VARCHAR(100) NOT NULL,
    department_id     INT NULL,
    manager_id        INT NULL,
    salary            DECIMAL(10, 2) NOT NULL,
    hire_date         DATE NOT NULL,
    employment_status ENUM('Active', 'On Leave', 'Resigned') NOT NULL DEFAULT 'Active',
    CONSTRAINT chk_employee_salary CHECK (salary > 0),
    CONSTRAINT fk_emp_department
        FOREIGN KEY (department_id) REFERENCES Departments(department_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE,
    CONSTRAINT fk_emp_manager
        FOREIGN KEY (manager_id) REFERENCES Employees(employee_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 3. Projects Table
-- ----------------------------------------------------------------------------
CREATE TABLE Projects (
    project_id    INT AUTO_INCREMENT PRIMARY KEY,
    project_name  VARCHAR(120) NOT NULL UNIQUE,
    department_id INT NULL,
    start_date    DATE NOT NULL,
    end_date      DATE NULL,
    budget        DECIMAL(14, 2) NOT NULL DEFAULT 0.00,
    status        ENUM('Planned', 'In Progress', 'Completed', 'On Hold') NOT NULL DEFAULT 'Planned',
    CONSTRAINT chk_project_budget CHECK (budget >= 0),
    CONSTRAINT chk_project_dates CHECK (end_date IS NULL OR end_date >= start_date),
    CONSTRAINT fk_proj_department
        FOREIGN KEY (department_id) REFERENCES Departments(department_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 4. Employee_Project Junction Table (Many-to-Many)
-- ----------------------------------------------------------------------------
CREATE TABLE Employee_Project (
    employee_id     INT NOT NULL,
    project_id      INT NOT NULL,
    role_name       VARCHAR(80) NOT NULL DEFAULT 'Contributor',
    assigned_date   DATE NOT NULL DEFAULT (CURRENT_DATE),
    hours_allocated DECIMAL(5, 2) NOT NULL DEFAULT 20.00,
    PRIMARY KEY (employee_id, project_id),
    CONSTRAINT chk_hours_allocated CHECK (hours_allocated > 0 AND hours_allocated <= 60.00),
    CONSTRAINT fk_ep_employee
        FOREIGN KEY (employee_id) REFERENCES Employees(employee_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_ep_project
        FOREIGN KEY (project_id) REFERENCES Projects(project_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ============================================================================
-- Seed Data
-- ============================================================================
START TRANSACTION;

-- ----------------------------------------------------------------------------
-- Departments (6 departments; Legal & Compliance intentionally has 0 employees)
-- ----------------------------------------------------------------------------
INSERT INTO Departments (department_id, department_name, location, budget) VALUES
    (1, 'Engineering',        'Bengaluru', 2500000.00),
    (2, 'Product & Design',   'Bengaluru',  900000.00),
    (3, 'Data & Analytics',   'Hyderabad', 1200000.00),
    (4, 'Sales & Marketing',  'Mumbai',    1100000.00),
    (5, 'Human Resources',    'Delhi NCR',  450000.00),
    (6, 'Legal & Compliance', 'Mumbai',     400000.00);

-- ----------------------------------------------------------------------------
-- Employees (20 employees inserted in hierarchy order so manager_id FKs resolve)
--   - Engineering (dept 1): 7 employees (supports > 5 employees queries)
--   - Product & Design (dept 2): 3 employees
--   - Data & Analytics (dept 3): 3 employees
--   - Sales & Marketing (dept 4): 3 employees
--   - Human Resources (dept 5): 2 employees
--   - Unassigned (department_id IS NULL): 2 employees
--   - Current-year hires use DATE_FORMAT(CURDATE(), ...) so year-to-date
--     queries always return realistic results regardless of execution year.
-- ----------------------------------------------------------------------------
INSERT INTO Employees (
    employee_id, first_name, last_name, email, phone, job_title,
    department_id, manager_id, salary, hire_date, employment_status
) VALUES
    -- Executive & Department Leads (Top of reporting tree)
    (1,  'Aarav',   'Mehta',    'aarav.mehta@company.internal',    '+91-98100-10001', 'VP of Engineering',          1, NULL, 165000.00, '2020-03-15', 'Active'),
    (2,  'Priya',   'Nair',     'priya.nair@company.internal',     '+91-98100-10002', 'Engineering Manager',        1, 1,    135000.00, '2021-06-01', 'Active'),
    (3,  'Rohan',   'Kapoor',   'rohan.kapoor@company.internal',   '+91-98100-10003', 'Head of Product',            2, NULL, 145000.00, '2020-09-10', 'Active'),
    (4,  'Sneha',   'Iyer',     'sneha.iyer@company.internal',     '+91-98100-10004', 'Lead Data Scientist',        3, NULL, 135000.00, '2021-02-20', 'Active'),
    (5,  'Vikram',  'Rao',      'vikram.rao@company.internal',     '+91-98100-10005', 'Sales Director',             4, NULL, 125000.00, '2021-11-05', 'Active'),
    (6,  'Ananya',  'Verma',    'ananya.verma@company.internal',   '+91-98100-10006', 'HR Manager',                 5, NULL,  92000.00, '2022-01-12', 'Active'),

    -- Engineering Team (reporting to Priya Nair / Aarav Mehta)
    (7,  'Kabir',   'Sharma',   'kabir.sharma@company.internal',   '+91-98100-10007', 'Senior Backend Engineer',    1, 2,    112000.00, '2022-04-18', 'Active'),
    (8,  'Meera',   'Joshi',    'meera.joshi@company.internal',    '+91-98100-10008', 'Senior Frontend Engineer',   1, 2,    108000.00, '2022-08-22', 'Active'),
    (9,  'Arjun',   'Desai',    'arjun.desai@company.internal',    '+91-98100-10009', 'Software Engineer II',       1, 2,     84000.00, '2023-05-08', 'Active'),
    (10, 'Divya',   'Menon',    'divya.menon@company.internal',    '+91-98100-10010', 'Software Engineer I',        1, 2,     58000.00, DATE_FORMAT(CURDATE(), '%Y-01-01'), 'Active'),
    (11, 'Karan',   'Malhotra', 'karan.malhotra@company.internal', '+91-98100-10011', 'DevOps Engineer',            1, 1,     96000.00, '2023-09-14', 'On Leave'),

    -- Product & Design Team (reporting to Rohan Kapoor)
    (12, 'Neha',    'Kulkarni', 'neha.kulkarni@company.internal',  '+91-98100-10012', 'Senior Product Manager',     2, 3,    118000.00, '2022-10-03', 'Active'),
    (13, 'Aditya',  'Bhatia',   'aditya.bhatia@company.internal',  NULL,              'UI/UX Designer',             2, 3,     68000.00, '2024-02-19', 'Active'),

    -- Data & Analytics Team (reporting to Sneha Iyer)
    (14, 'Ishita',  'Sen',      'ishita.sen@company.internal',     '+91-98100-10014', 'Data Engineer',              3, 4,     98000.00, '2023-01-25', 'Active'),
    (15, 'Siddharth','Gupta',   'siddharth.gupta@company.internal','+91-98100-10015', 'Data Analyst',               3, 4,     62000.00, DATE_SUB(CURDATE(), INTERVAL 45 DAY), 'Active'),

    -- Sales & Marketing Team (reporting to Vikram Rao)
    (16, 'Pooja',   'Reddy',    'pooja.reddy@company.internal',    '+91-98100-10016', 'Account Executive',          4, 5,     78000.00, '2023-07-11', 'Active'),
    (17, 'Nikhil',  'Chopra',   'nikhil.chopra@company.internal',  '+91-98100-10017', 'Growth Marketing Specialist',4, 5,     54000.00, '2024-06-01', 'Resigned'),

    -- Human Resources Team (reporting to Ananya Verma)
    (18, 'Riya',    'Bansal',   'riya.bansal@company.internal',    '+91-98100-10018', 'Talent Acquisition Partner', 5, 6,     52000.00, '2024-03-10', 'Active'),

    -- Unassigned / Newly Onboarded Employees (department_id IS NULL)
    -- Also includes an intentional same-name pair ('Aarav Mehta') in different roles
    -- and an employee earning more than their manager for interview query tests.
    (19, 'Tanvi',   'Saxena',   'tanvi.saxena@company.internal',   NULL,              'Associate Software Engineer',NULL, 2,    48000.00, CURDATE(), 'Active'),
    (20, 'Aarav',   'Mehta',    'aarav.mehta.jr@company.internal', '+91-98100-10020', 'Principal Solutions Architect',NULL, 2, 142000.00, '2024-08-15', 'Active');

-- ----------------------------------------------------------------------------
-- Projects (6 projects; Project 6 intentionally has 0 assigned employees)
-- ----------------------------------------------------------------------------
INSERT INTO Projects (project_id, project_name, department_id, start_date, end_date, budget, status) VALUES
    (1, 'Core API Modernization',     1, '2024-01-15', '2025-06-30', 450000.00, 'In Progress'),
    (2, 'Customer Analytics Hub',     3, '2024-03-01', '2025-03-31', 320000.00, 'In Progress'),
    (3, 'Design System v2',           2, '2023-10-01', '2024-08-30', 180000.00, 'Completed'),
    (4, 'Enterprise CRM Rollout',     4, '2024-05-10', NULL,         260000.00, 'In Progress'),
    (5, 'Cloud Cost Optimization',    1, '2024-07-01', '2025-01-31', 150000.00, 'On Hold'),
    (6, 'GDPR Compliance Audit',      6, '2025-02-01', NULL,         120000.00, 'Planned');

-- ----------------------------------------------------------------------------
-- Employee_Project Assignments
--   - Some employees work on multiple projects (supports >1 project queries)
--   - Some employees exceed 40 allocated hours/week (supports workload queries)
--   - Some employees (e.g., 17, 18, 19) have no project assignments
-- ----------------------------------------------------------------------------
INSERT INTO Employee_Project (employee_id, project_id, role_name, assigned_date, hours_allocated) VALUES
    (1,  1, 'Executive Sponsor',   '2024-01-15', 10.00),
    (2,  1, 'Tech Lead',           '2024-01-15', 25.00),
    (2,  5, 'Architecture Advisor','2024-07-01', 15.00),
    (7,  1, 'Lead Backend Dev',    '2024-01-20', 30.00),
    (7,  5, 'Performance Lead',    '2024-07-05', 15.00),
    (8,  1, 'Frontend Lead',       '2024-01-20', 25.00),
    (8,  3, 'UI Engineering Lead', '2023-10-05', 20.00),
    (9,  1, 'Backend Developer',   '2024-02-01', 35.00),
    (10, 1, 'Junior Developer',    '2025-01-10', 30.00),
    (11, 5, 'Cloud Engineer',      '2024-07-01', 30.00),
    (12, 3, 'Product Owner',       '2023-10-01', 20.00),
    (12, 4, 'Product Strategist',  '2024-05-15', 20.00),
    (13, 3, 'Lead Designer',       '2023-10-01', 35.00),
    (4,  2, 'Analytics Lead',      '2024-03-01', 20.00),
    (14, 2, 'ETL Pipeline Lead',   '2024-03-05', 30.00),
    (14, 4, 'Data Integration',    '2024-06-01', 15.00),
    (15, 2, 'BI Analyst',          '2024-04-01', 30.00),
    (5,  4, 'Business Sponsor',    '2024-05-10', 10.00),
    (16, 4, 'CRM Champion',        '2024-05-15', 25.00),
    (20, 1, 'Solutions Architect', '2024-08-20', 20.00);

COMMIT;
