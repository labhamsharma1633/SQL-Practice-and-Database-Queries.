# SQL Practice & Database Queries (MySQL 8)

## Project Overview

This repository is a structured **MySQL 8** learning and practice portfolio built around a relational **Employee Management** database (`employee_management`). It organizes core DDL, DML, data integrity constraints, aggregations, multi-table joins, subqueries, and 22 commonly asked SQL interview problems into clean, executable `.sql` modules.

## Purpose of the Repository

- Provide a well-documented, reproducible reference for foundational and intermediate-to-advanced MySQL 8 querying.
- Demonstrate practical relational schema design, referential integrity, transactional safety, and analytical query writing for software engineering interviews.
- Keep every example self-contained, logically consistent with the seed schema, and verified directly against MySQL 8.0.

## Technologies Used

- **MySQL 8.0** (InnoDB storage engine, `CHECK` constraints, CTEs with `WITH`, window functions such as `DENSE_RANK()`, `ROW_NUMBER()`, `RANK()`, and `SUM() OVER`)
- **SQL** (DDL, DML, DQL, TCL)

## Repository Structure

```text
SQL-Practice-and-Database-Queries/
├── README.md
├── 01_Database_Basics.sql
├── 02_CRUD_Operations.sql
├── 03_Constraints.sql
├── 04_Aggregate_Functions.sql
├── 05_Joins.sql
├── 06_Subqueries.sql
├── 07_Interview_Questions.sql
└── database/
    └── sample_data.sql
```

## Database Schema (`employee_management`)

The core database models four normalized tables with explicit primary keys, foreign keys, `UNIQUE`, `NOT NULL`, `DEFAULT`, and `CHECK` constraints:

- **`Departments`** — Department metadata, office location, and budget.
- **`Employees`** — Employee details, salary, hire date, status, nullable `department_id` (supporting unassigned staff), and self-referencing `manager_id`.
- **`Projects`** — Project timeline, budget, status, and owning department.
- **`Employee_Project`** — Many-to-many junction table mapping employees to projects with role and weekly hour allocations.

## Topics Covered

| File | Topics Covered |
| :--- | :--- |
| [`database/sample_data.sql`](database/sample_data.sql) | Schema creation (`Departments`, `Employees`, `Projects`, `Employee_Project`) and realistic seed data inside a transaction |
| [`01_Database_Basics.sql`](01_Database_Basics.sql) | `CREATE DATABASE`, `USE`, `CREATE TABLE`, MySQL data types (`INT`, `BIGINT`, `DECIMAL`, `CHAR`, `VARCHAR`, `TEXT`, `DATE`, `DATETIME`, `TIMESTAMP`, `BOOLEAN`, `ENUM`, `JSON`), `ALTER TABLE`, `DROP TABLE` |
| [`02_CRUD_Operations.sql`](02_CRUD_Operations.sql) | `INSERT`, `SELECT`, `WHERE`, `UPDATE`, `DELETE`, `ORDER BY`, `LIMIT`/`OFFSET`, `DISTINCT`, and `START TRANSACTION` / `SAVEPOINT` / `ROLLBACK` |
| [`03_Constraints.sql`](03_Constraints.sql) | `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `NOT NULL`, `DEFAULT`, `CHECK`, `INFORMATION_SCHEMA` inspection, and documented constraint-violation references |
| [`04_Aggregate_Functions.sql`](04_Aggregate_Functions.sql) | `COUNT`, `SUM`, `AVG`, `MIN`, `MAX`, `GROUP BY`, `HAVING`, and `WITH ROLLUP` |
| [`05_Joins.sql`](05_Joins.sql) | `INNER JOIN`, `LEFT JOIN` (including anti-joins), `RIGHT JOIN`, `CROSS JOIN`, and `SELF JOIN` |
| [`06_Subqueries.sql`](06_Subqueries.sql) | Single-row subqueries, multiple-row subqueries (`IN`, `ANY`, `ALL`), `EXISTS` / `NOT EXISTS`, correlated subqueries, and derived tables |
| [`07_Interview_Questions.sql`](07_Interview_Questions.sql) | 22 SQL interview problems covering Nth-highest salaries, deduplication, department averages, self-joins, atomic value swaps, running totals, window ranking, conditional aggregation, and workload analysis |

## How to Execute the SQL Files

### Execution Order

1. Run `database/sample_data.sql` **first** to initialize the `employee_management` database and populate the seed records.
2. Run `01_Database_Basics.sql` (uses an isolated `sql_basics_demo` database and cleans up after itself, so it can also be run standalone).
3. Run `02_CRUD_Operations.sql` through `07_Interview_Questions.sql` in numerical order. Mutation examples in `02`, `03`, and `07` run inside transactions (`ROLLBACK`) or temporary tables so the baseline dataset stays intact.

### Option 1: MySQL Command-Line Client

From the repository root:

```bash
mysql -u root -p < database/sample_data.sql
mysql -u root -p < 01_Database_Basics.sql
mysql -u root -p < 02_CRUD_Operations.sql
mysql -u root -p < 03_Constraints.sql
mysql -u root -p < 04_Aggregate_Functions.sql
mysql -u root -p < 05_Joins.sql
mysql -u root -p < 06_Subqueries.sql
mysql -u root -p < 07_Interview_Questions.sql
```

Or inside an interactive `mysql` session using `SOURCE`:

```sql
SOURCE database/sample_data.sql;
SOURCE 01_Database_Basics.sql;
SOURCE 02_CRUD_Operations.sql;
SOURCE 03_Constraints.sql;
SOURCE 04_Aggregate_Functions.sql;
SOURCE 05_Joins.sql;
SOURCE 06_Subqueries.sql;
SOURCE 07_Interview_Questions.sql;
```

### Option 2: MySQL Workbench

1. Connect to your local MySQL 8 server instance.
2. Open `database/sample_data.sql` (`File` -> `Open SQL Script...`) and execute the full script (`Ctrl+Shift+Enter`).
3. Open and execute `01_Database_Basics.sql` through `07_Interview_Questions.sql` sequentially.

## Skills Demonstrated

- **Relational Schema Design**: Normalized 1:N and M:N relationships, surrogate and composite primary keys, cascading foreign-key rules, and `CHECK` constraints.
- **Query Writing & Optimization Awareness**: Multi-table joins, NULL-safe `NOT EXISTS` anti-joins, correlated subqueries, and `WHERE` vs. `HAVING` filtering.
- **Analytical SQL (MySQL 8)**: Window functions (`DENSE_RANK()`, `RANK()`, `ROW_NUMBER()`, `SUM() OVER`, `AVG() OVER`), Common Table Expressions (`WITH`), `GROUP BY ... WITH ROLLUP`, and conditional aggregation.
- **Transactional Integrity**: Safe DML testing using `START TRANSACTION`, `SAVEPOINT`, and `ROLLBACK`, as well as MySQL-specific atomic swap patterns.
