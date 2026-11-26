-- ====================================================================
-- DAY 20 OF SQL: THIRD NORMAL FORM (3NF) DEEP DIVE
-- Topic: Eliminating Transitive Dependencies (Few Lines of Code)
-- ====================================================================

-- --------------------------------------------------------------------
-- SETUP: DATABASE
-- --------------------------------------------------------------------
CREATE DATABASE IF NOT EXISTS day20_db;
USE day20_db;

DROP TABLE IF EXISTS employee_department_2nf;
DROP TABLE IF EXISTS employees_3nf;
DROP TABLE IF EXISTS departments_3nf;

-- ====================================================================
-- STEP 1: 2NF TABLE THAT VIOLATES 3NF (THE PROBLEM)
-- ====================================================================
-- Primary Key: emp_id (Single-column key, so already in 2NF)
-- Functional Dependencies:
--   emp_id  -> emp_name, salary, dept_id (Direct Dependency - OK)
--   dept_id -> dept_name, dept_head, dept_location (TRANSITIVE DEPENDENCY - VIOLATION!)
-- dept_name and dept_head depend on dept_id, which is NOT the Primary Key!
CREATE TABLE employee_department_2nf (
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(50) NOT NULL,
    salary DECIMAL(10, 2) NOT NULL,
    dept_id INT NOT NULL,                  -- Non-key column
    dept_name VARCHAR(50) NOT NULL,        -- Non-key depending on dept_id
    dept_head VARCHAR(50) NOT NULL,        -- Non-key depending on dept_id
    dept_location VARCHAR(50) NOT NULL     -- Non-key depending on dept_id
);

-- Insert data showing repetitive department info:
INSERT INTO employee_department_2nf VALUES
(101, 'Harish', 95000.00, 1, 'Engineering', 'Dr. Sharma', 'Tech Park'),
(102, 'Rahul',  72000.00, 1, 'Engineering', 'Dr. Sharma', 'Tech Park'),
(103, 'Priya',  58000.00, 2, 'Human Resources', 'Ms. Kapoor', 'Building A'),
(104, 'Amit',   88000.00, 1, 'Engineering', 'Dr. Sharma', 'Tech Park');

SELECT * FROM employee_department_2nf;
-- Notice: 'Engineering', 'Dr. Sharma', and 'Tech Park' are duplicated for every employee!


-- ====================================================================
-- STEP 2: DECOMPOSITION INTO THIRD NORMAL FORM (3NF)
-- Solution: Move transitive attributes into an independent parent table!
-- ====================================================================

-- Table 1: Independent Departments Table (3NF)
CREATE TABLE departments_3nf (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL UNIQUE,
    dept_head VARCHAR(50) NOT NULL,
    dept_location VARCHAR(50) NOT NULL
);

-- Table 2: Employees Table referencing departments via Foreign Key (3NF)
-- Now every non-key column depends ONLY on emp_id ("Nothing but the key")
CREATE TABLE employees_3nf (
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(50) NOT NULL,
    salary DECIMAL(10, 2) NOT NULL,
    dept_id INT NOT NULL,
    FOREIGN KEY (dept_id) REFERENCES departments_3nf(dept_id)
);


-- ====================================================================
-- STEP 3: INSERT CLEAN NORMALIZED DATA (ZERO DUPLICATION)
-- ====================================================================
INSERT INTO departments_3nf (dept_id, dept_name, dept_head, dept_location) VALUES
(1, 'Engineering',     'Dr. Sharma', 'Tech Park'),
(2, 'Human Resources', 'Ms. Kapoor', 'Building A'),
(3, 'Finance',         'Mr. Mehta',  'Building B'); -- Can add new department without employees!

INSERT INTO employees_3nf (emp_id, emp_name, salary, dept_id) VALUES
(101, 'Harish', 95000.00, 1),
(102, 'Rahul',  72000.00, 1),
(103, 'Priya',  58000.00, 2),
(104, 'Amit',   88000.00, 1);


-- ====================================================================
-- STEP 4: REASSEMBLING DATA WITH AN INNER JOIN
-- Full data reconstruction with zero transitive redundancy!
-- ====================================================================
SELECT 
    e.emp_id,
    e.emp_name,
    e.salary,
    d.dept_id,
    d.dept_name,
    d.dept_head,
    d.dept_location
FROM employees_3nf e
INNER JOIN departments_3nf d ON e.dept_id = d.dept_id
ORDER BY e.emp_id ASC;
