# 📘 Day 20 of SQL: Third Normal Form (3NF) Deep Dive

Welcome to **Day 20 of SQL**! 🚀

Today is dedicated entirely to **Third Normal Form (3NF)**: understanding why non-key dependencies cause severe data anomalies, how to detect **Transitive Dependencies**, and the step-by-step decomposition process to achieve 3NF compliance with a few clean lines of code.

---

## 📑 Table of Contents
1. [What is Third Normal Form (3NF)?](#1-what-is-third-normal-form-3nf)
2. [The Core Rules of 3NF](#2-the-core-rules-of-3nf)
3. [Understanding Transitive Dependency](#3-understanding-transitive-dependency)
4. [Bill Kent's Golden Mnemonic for 3NF](#4-bill-kents-golden-mnemonic-for-3nf)
5. [Real-World Example: 3NF Violation Breakdown](#5-real-world-example-3nf-violation-breakdown)
6. [The Three Anomalies of Violating 3NF](#6-the-three-anomalies-of-violating-3nf)
7. [Step-by-Step 3NF Decomposition Guide](#7-step-by-step-3nf-decomposition-guide)
8. [Hands-on Practice Queries (A Few Concise Lines)](#8-hands-on-practice-queries-a-few-concise-lines)
9. [3NF Summary Checklist](#9-3nf-summary-checklist)

---

## 1. What is Third Normal Form (3NF)?

A relation is in **Third Normal Form (3NF)** if and only if:
1. It is already in **Second Normal Form (2NF)**.
2. It has **NO Transitive Dependency** for non-prime attributes.

### Formal Mathematical Definition:
A relation $R$ is in 3NF if for every non-trivial functional dependency $X \longrightarrow Y$, at least one of the following is true:
- **$X$ is a Super Key**, OR
- **$Y$ is a Prime Attribute** (a member of any candidate key).

In simple terms: **Non-key columns must not depend on other non-key columns!**

---

## 2. The Core Rules of 3NF

```
┌──────────────────────────────────────────────────────────┐
│                   3NF PREREQUISITES                      │
├──────────────────────────────────────────────────────────┤
│ 1. Must satisfy 1NF (Atomic cells, unique primary key).  │
│ 2. Must satisfy 2NF (No partial dependencies).           │
│ 3. No transitive dependencies (Non-key -> Non-key).      │
│ 4. Non-key columns depend DIRECTLY on the Primary Key.   │
└──────────────────────────────────────────────────────────┘
```

---

## 3. Understanding Transitive Dependency

A **Transitive Dependency** occurs when an indirect functional relationship exists between three attributes:

$$\text{Primary Key } (A) \longrightarrow \text{Non-Key Column } (B) \longrightarrow \text{Non-Key Column } (C)$$

Since $A$ determines $B$, and $B$ determines $C$, attribute $C$ is **transitively dependent** on $A$ through $B$:

```
   emp_id (PK) ──────► dept_id (Non-Key) ──────► dept_name (Non-Key)
      │                                                ▲
      └────────────────────────────────────────────────┘
                 Transitive Dependency (VIOLATION!)
```

`dept_name` depends directly on `dept_id`, which is **not** a candidate key of the table!

---

## 4. Bill Kent's Golden Mnemonic for 3NF

In 1983, William (Bill) Kent coined the phrase that captures all three foundational normal forms:

> ⭐ **"Every non-key attribute must provide a fact about the key (1NF), the whole key (2NF), and NOTHING BUT THE KEY (3NF), so help me Codd."**
>
> - **The key** $\longrightarrow$ **1NF** (Atomic values identified by a Primary Key).
> - **The whole key** $\longrightarrow$ **2NF** (No partial dependencies on composite keys).
> - **Nothing but the key** $\longrightarrow$ **3NF** (No transitive dependencies on other non-key columns).

---

## 5. Real-World Example: 3NF Violation Breakdown

Consider an employee table that is already in 2NF:

```
❌ Table in 2NF but VIOLATES 3NF:
+--------+----------+----------+---------+-----------------+------------+---------------+
| emp_id | emp_name | salary   | dept_id | dept_name       | dept_head  | dept_location |
+--------+----------+----------+---------+-----------------+------------+---------------+
| 101    | Harish   | 95000.00 | 1       | Engineering     | Dr. Sharma | Tech Park     |
| 102    | Rahul    | 72000.00 | 1       | Engineering     | Dr. Sharma | Tech Park     |
| 103    | Priya    | 58000.00 | 2       | Human Resources | Ms. Kapoor | Building A    |
| 104    | Amit     | 88000.00 | 1       | Engineering     | Dr. Sharma | Tech Park     |
+--------+----------+----------+---------+-----------------+------------+---------------+
Primary Key: emp_id
```

### Dependency Analysis:
1. `emp_id` $\longrightarrow$ `emp_name, salary, dept_id` $\rightarrow$ **Direct Dependency (Valid)**
2. `dept_id` $\longrightarrow$ `dept_name, dept_head, dept_location` $\rightarrow$ **Transitive Dependency (VIOLATION!)**

---

## 6. The Three Anomalies of Violating 3NF

1. **Insertion Anomaly**: If the company creates a new "Finance" department (`dept_id = 3`) with location "Building B", we **cannot insert** it because no employee is currently assigned to it and `emp_id` (Primary Key) cannot be `NULL`!
2. **Update Anomaly**: If Engineering's head changes from "Dr. Sharma" to "Dr. Rao", we must update multiple rows. If row 101 is updated but row 104 is missed, the database becomes corrupt and contradictory.
3. **Deletion Anomaly**: If Priya (`emp_id 103`) is the only employee in Human Resources and resigns, deleting her record **completely destroys all records of the Human Resources department**!

---

## 7. Step-by-Step 3NF Decomposition Guide

To resolve 3NF violations, **separate the transitively dependent attributes** into their own dedicated parent table:

```
Step 1: Department Entity Table (Parent Table)
        departments (dept_id [PK], dept_name, dept_head, dept_location)

Step 2: Employee Entity Table (Child Table)
        employees (emp_id [PK], emp_name, salary, dept_id [FK])
```

Now:
- Every non-key column in `departments` depends on `dept_id`.
- Every non-key column in `employees` depends on `emp_id`.
- **Zero transitive dependencies exist!**

---

## 8. Hands-on Practice Queries (A Few Concise Lines)

The companion file [day20_3nf.sql](day20_3nf.sql) contains clean, runnable queries:

```sql
-- 1. Create Parent Departments Table (3NF)
CREATE TABLE departments_3nf (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL UNIQUE,
    dept_head VARCHAR(50) NOT NULL,
    dept_location VARCHAR(50) NOT NULL
);

-- 2. Create Child Employees Table (3NF)
CREATE TABLE employees_3nf (
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(50) NOT NULL,
    salary DECIMAL(10, 2) NOT NULL,
    dept_id INT NOT NULL,
    FOREIGN KEY (dept_id) REFERENCES departments_3nf(dept_id)
);

-- 3. Insert Clean Normalized Records
INSERT INTO departments_3nf VALUES
(1, 'Engineering', 'Dr. Sharma', 'Tech Park'),
(2, 'Human Resources', 'Ms. Kapoor', 'Building A');

INSERT INTO employees_3nf VALUES
(101, 'Harish', 95000.00, 1),
(102, 'Rahul',  72000.00, 1),
(103, 'Priya',  58000.00, 2);

-- 4. Reassemble Data with an Inner Join
SELECT 
    e.emp_id,
    e.emp_name,
    e.salary,
    d.dept_name,
    d.dept_head,
    d.dept_location
FROM employees_3nf e
INNER JOIN departments_3nf d ON e.dept_id = d.dept_id;
```

---

## 9. 3NF Summary Checklist

```
+-------------------------------------------------------------------------------+
| 3NF Quick Evaluation Checklist                                                |
+-------------------------------------------------------------------------------+
| [✓] Is the table already in 2NF (and 1NF)?                                    |
| [✓] Are there any non-key columns that determine other non-key columns?      |
|     (e.g., zip_code -> city, or dept_id -> dept_name)                        |
| [✓] Have all transitive attributes been moved to their own lookup table?      |
| [✓] Does every non-key column depend directly and strictly on the Primary Key |
|     ("nothing but the key")?                                                  |
+-------------------------------------------------------------------------------+
```

---

⭐ **Stay tuned for Day 21!** Keep practicing and writing queries.
