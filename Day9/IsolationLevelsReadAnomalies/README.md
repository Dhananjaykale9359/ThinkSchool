# Day 9 – SQL Server Transaction Isolation Levels and Read Anomalies

## 1. Overview

This task demonstrates how SQL Server transaction isolation levels control concurrent transactions and prevent inconsistent reads.

I implemented three read-anomaly experiments using two independent SQL Server Management Studio (SSMS) sessions:

1. Dirty Read
2. Non-Repeatable Read
3. Phantom Read

For each anomaly, I performed two experiments:

- **Reproduction:** Demonstrated how the anomaly occurs using a lower isolation level.
- **Prevention:** Changed the isolation level to demonstrate how SQL Server prevents the anomaly.

The experiments use the `ThinkSchoolDay9` database and the `dbo.Employees` table.

## 2. Environment and Configuration

- Database: `ThinkSchoolDay9`
- Database engine: Microsoft SQL Server
- Query tool: SQL Server Management Studio (SSMS)
- Table: `dbo.Employees`
- Concurrent sessions: Session A and Session B
- Initial employee records: 5
- Isolation levels demonstrated:
  - `READ UNCOMMITTED`
  - `READ COMMITTED`
  - `REPEATABLE READ`
  - `SERIALIZABLE`

### Initial Database Records

The `dbo.Employees` table contains the following five records:

| RecordId | EmployeeName | Department | Salary |
|---|---|---|---:|
| 1 | Amit Sharma | Engineering | 60000.00 |
| 2 | Priya Patil | Engineering | 65000.00 |
| 3 | Rahul Verma | HR | 45000.00 |
| 4 | Sneha Kulkarni | Finance | 55000.00 |
| 5 | Neha Joshi | Finance | 58000.00 |

## 3. Complete Folder and File Structure

```text
Day9/
└── IsolationLevelsReadAnomalies/
    │
    ├── README.md
    ├── Results.md
    ├── Setup.sql
    │
    ├── DirtyRead/
    │   ├── Reproduction_SessionA.sql
    │   ├── Reproduction_SessionB.sql
    │   ├── Prevention_SessionA.sql
    │   └── Prevention_SessionB.sql
    │
    ├── NonRepeatableRead/
    │   ├── Reproduction_SessionA.sql
    │   ├── Reproduction_SessionB.sql
    │   ├── Prevention_SessionA.sql
    │   └── Prevention_SessionB.sql
    │
    ├── PhantomRead/
    │   ├── Reproduction_SessionA.sql
    │   ├── Reproduction_SessionB.sql
    │   ├── Prevention_SessionA.sql
    │   └── Prevention_SessionB.sql
    │
    └── Evidence/
        ├── DirtyRead_AfterRollback.png
        ├── DirtyRead_Prevention_SessionA.png
        ├── DirtyRead_Prevention_SessionB.png
        ├── DirtyRead_SessionA.png
        ├── DirtyRead_SessionB.png
        ├── NonRepeatableRead_Prevention_SessionA_FirstRead.png
        ├── NonRepeatableRead_Prevention_SessionA_SecondRead.png
        ├── NonRepeatableRead_Prevention_SessionB_UpdateCommit.png
        ├── NonRepeatableRead_SessionA_FirstRead.png
        ├── NonRepeatableRead_SessionA_SecondRead.png
        ├── NonRepeatableRead_SessionB_UpdateCommit.png
        ├── PhantomRead_Prevention_SessionA_FirstRead.png
        ├── PhantomRead_Prevention_SessionA_SecondRead.png
        ├── PhantomRead_Prevention_SessionB_InsertCommit.png
        ├── PhantomRead_SessionA_FirstRead.png
        ├── PhantomRead_SessionA_SecondRead.png
        └── PhantomRead_SessionB_InsertCommit.png
```

### Explanation of the Files

**Setup.sql**

Creates the `ThinkSchoolDay9` database and the `dbo.Employees` table. Inserts the five initial employee records and creates an index to support department-based queries.

**DirtyRead folder**

Contains four SQL scripts:

- `Reproduction_SessionA.sql`: Starts a transaction and updates Amit Sharma's salary without committing.
- `Reproduction_SessionB.sql`: Uses `READ UNCOMMITTED` to read the uncommitted salary.
- `Prevention_SessionA.sql`: Uses `READ COMMITTED` and keeps the salary update transaction open.
- `Prevention_SessionB.sql`: Attempts to read the employee's salary while Session A holds the uncommitted update.

**NonRepeatableRead folder**

Contains four SQL scripts:

- `Reproduction_SessionA.sql`: Reads the same employee record twice under `READ COMMITTED`.
- `Reproduction_SessionB.sql`: Updates Amit Sharma's salary and commits the change between Session A's reads.
- `Prevention_SessionA.sql`: Uses `REPEATABLE READ` to retain the shared lock on the previously read employee record.
- `Prevention_SessionB.sql`: Attempts to update the same employee record while Session A's transaction remains open.

**PhantomRead folder**

Contains four SQL scripts:

- `Reproduction_SessionA.sql`: Executes the same department-based range query twice under `READ COMMITTED`.
- `Reproduction_SessionB.sql`: Inserts a new Engineering employee and commits the transaction.
- `Prevention_SessionA.sql`: Uses `SERIALIZABLE` to protect the Engineering department's key range.
- `Prevention_SessionB.sql`: Attempts to insert a new Engineering employee while Session A holds the serializable transaction open.

**Results.md**

Contains the experiment results, observations, isolation-level comparison, and evidence references.

**Evidence folder**

Contains 17 screenshots documenting the query outputs, transaction behavior, blocking, commits, and rollback results.

## 4. Database Setup and Supporting Index

The setup script creates the employee table with these columns:

- `RecordId`: Primary key with identity generation.
- `EmployeeName`: Employee name.
- `Department`: Department name.
- `Salary`: Employee salary.

It also creates the following index:

```sql
CREATE INDEX IX_Employees_Department_RecordId
ON dbo.Employees (Department, RecordId);
```

### Why this index was created

The phantom-read experiment filters records using:

```sql
WHERE Department = 'Engineering'
```

The index begins with the `Department` column, allowing SQL Server to locate and protect the relevant department key range efficiently during the `SERIALIZABLE` experiment.

## 5. Experiment 1 – Dirty Read

### Objective

Demonstrate how one transaction can read data modified by another transaction before that modification is committed.

### A. Reproduction using READ UNCOMMITTED

**Session A – Uncommitted Update**

```sql
USE ThinkSchoolDay9;
GO

BEGIN TRANSACTION;

UPDATE dbo.Employees
SET Salary = 80000.00
WHERE RecordId = 1;

SELECT RecordId, EmployeeName, Salary
FROM dbo.Employees
WHERE RecordId = 1;
```

**Explanation:**

Session A changes Amit Sharma's salary from `60000.00` to `80000.00`.

The transaction is intentionally left open without executing `COMMIT`.

**Session B – Reading Uncommitted Data**

```sql
USE ThinkSchoolDay9;
GO

SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
GO

SELECT RecordId, EmployeeName, Salary
FROM dbo.Employees
WHERE RecordId = 1;
GO

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
GO
```

**Explanation:**

`READ UNCOMMITTED` allows Session B to read data modified by Session A even though Session A has not committed its transaction.

**Observed result:**

| Session | Salary |
|---|---:|
| Initial committed salary | 60000.00 |
| Session A after UPDATE | 80000.00 |
| Session B reads uncommitted value | 80000.00 |

Session B reads `80000.00`, even though this value is not permanently committed.

**Rollback in Session A**

```sql
ROLLBACK TRANSACTION;
```

Verify the restored value:

```sql
SELECT RecordId, EmployeeName, Salary
FROM dbo.Employees
WHERE RecordId = 1;
```

**Observed result:** The salary returns to `60000.00`.

This demonstrates a dirty read because Session B read a value that was subsequently rolled back.

### B. Prevention using READ COMMITTED

**Session A**

```sql
USE ThinkSchoolDay9;
GO

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
GO

BEGIN TRANSACTION;

UPDATE dbo.Employees
SET Salary = 80000.00
WHERE RecordId = 1;

SELECT RecordId, EmployeeName, Salary
FROM dbo.Employees
WHERE RecordId = 1;
```

Keep the transaction open.

**Session B**

```sql
USE ThinkSchoolDay9;
GO

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
GO

SELECT RecordId, EmployeeName, Salary
FROM dbo.Employees
WHERE RecordId = 1;
GO
```

**Explanation of the result:**

Session B's SELECT blocks because Session A holds an exclusive lock on the updated employee record.

Session A then executes:

```sql
ROLLBACK TRANSACTION;
```

After the rollback, Session B resumes and reads the original committed salary of `60000.00`.

**Conclusion:**

`READ COMMITTED` prevents dirty reads by ensuring that a transaction cannot read another transaction's uncommitted changes.

## 6. Experiment 2 – Non-Repeatable Read

### Objective

Demonstrate how the same row can return different values when another transaction updates and commits it between two reads.

### A. Reproduction using READ COMMITTED

**Session A – First Read**

```sql
USE ThinkSchoolDay9;
GO

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
GO

BEGIN TRANSACTION;

SELECT RecordId, EmployeeName, Salary
FROM dbo.Employees
WHERE RecordId = 1;
```

**Observed result:** Amit Sharma's salary is `60000.00`.

Session A keeps its transaction open.

**Session B – Update and Commit**

```sql
USE ThinkSchoolDay9;
GO

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
GO

BEGIN TRANSACTION;

UPDATE dbo.Employees
SET Salary = 75000.00
WHERE RecordId = 1;

SELECT RecordId, EmployeeName, Salary
FROM dbo.Employees
WHERE RecordId = 1;

COMMIT TRANSACTION;
```

**Explanation:**

Session B updates the salary to `75000.00` and commits the transaction.

**Session A – Second Read**

```sql
SELECT RecordId, EmployeeName, Salary
FROM dbo.Employees
WHERE RecordId = 1;

COMMIT TRANSACTION;
```

**Observed result:**

| Read | Salary |
|---|---:|
| Session A – First read | 60000.00 |
| Session B – Updated and committed value | 75000.00 |
| Session A – Second read | 75000.00 |

**Explanation of the result:**

Under `READ COMMITTED`, shared locks from a read statement are normally released when that statement finishes.

Therefore, Session B can update and commit the row between Session A's two SELECT statements.

When Session A executes its second SELECT, it sees the newly committed value.

This is a non-repeatable read.

### B. Prevention using REPEATABLE READ

**Session A – First Read**

```sql
USE ThinkSchoolDay9;
GO

SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
GO

BEGIN TRANSACTION;

SELECT RecordId, EmployeeName, Salary
FROM dbo.Employees
WHERE RecordId = 1;
```

Keep the transaction open.

**Session B – Attempted Update**

```sql
USE ThinkSchoolDay9;
GO

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
GO

BEGIN TRANSACTION;

UPDATE dbo.Employees
SET Salary = 75000.00
WHERE RecordId = 1;

SELECT RecordId, EmployeeName, Salary
FROM dbo.Employees
WHERE RecordId = 1;

COMMIT TRANSACTION;
```

**Explanation:**

Session B's UPDATE blocks because Session A's `REPEATABLE READ` transaction retains its shared lock on the row.

**Session A – Second Read**

```sql
SELECT RecordId, EmployeeName, Salary
FROM dbo.Employees
WHERE RecordId = 1;

COMMIT TRANSACTION;
```

**Observed result:**

Session A reads `60000.00` again.

After Session A commits, Session B resumes and completes its update to `75000.00`.

**Conclusion:**

`REPEATABLE READ` prevents non-repeatable reads by retaining shared locks on rows already read until the transaction completes.

## 7. Experiment 3 – Phantom Read

### Objective

Demonstrate how repeating a range query can return additional rows when another transaction inserts and commits a record matching the same filter condition.

### A. Reproduction using READ COMMITTED

**Session A – First Range Read**

```sql
USE ThinkSchoolDay9;
GO

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
GO

BEGIN TRANSACTION;

SELECT RecordId, EmployeeName, Department, Salary
FROM dbo.Employees
WHERE Department = 'Engineering'
ORDER BY RecordId;
```

**Observed result:** Two Engineering employees are returned:

- Amit Sharma
- Priya Patil

Keep Session A's transaction open.

**Session B – Insert a New Employee**

```sql
USE ThinkSchoolDay9;
GO

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
GO

BEGIN TRANSACTION;

INSERT INTO dbo.Employees (EmployeeName, Department, Salary)
VALUES ('Karan Mehta', 'Engineering', 70000.00);

SELECT RecordId, EmployeeName, Department, Salary
FROM dbo.Employees
WHERE Department = 'Engineering'
ORDER BY RecordId;

COMMIT TRANSACTION;
```

**Explanation:**

Session B inserts Karan Mehta into the Engineering department and commits the transaction.

**Session A – Second Range Read**

```sql
SELECT RecordId, EmployeeName, Department, Salary
FROM dbo.Employees
WHERE Department = 'Engineering'
ORDER BY RecordId;

COMMIT TRANSACTION;
```

**Observed result:**

| Read | Engineering employee count |
|---|---:|
| Session A – First read | 2 |
| Session B – After INSERT | 3 |
| Session A – Second read | 3 |

**Explanation of the result:**

The first SELECT returns two Engineering employees.

Session B inserts and commits a third employee who satisfies the same WHERE condition.

When Session A repeats the query, it sees the newly committed row.

The additional row is called a phantom row, and the behavior is a phantom read.

### B. Prevention using SERIALIZABLE

**Session A – First Range Read**

```sql
USE ThinkSchoolDay9;
GO

SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
GO

BEGIN TRANSACTION;

SELECT RecordId, EmployeeName, Department, Salary
FROM dbo.Employees
WHERE Department = 'Engineering'
ORDER BY RecordId;
```

**Observed result:** Two Engineering employees are returned.

Keep the transaction open.

**Session B – Attempted Insert**

```sql
USE ThinkSchoolDay9;
GO

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
GO

BEGIN TRANSACTION;

INSERT INTO dbo.Employees (EmployeeName, Department, Salary)
VALUES ('Karan Mehta', 'Engineering', 70000.00);

SELECT RecordId, EmployeeName, Department, Salary
FROM dbo.Employees
WHERE Department = 'Engineering'
ORDER BY RecordId;

COMMIT TRANSACTION;
```

**Explanation:**

Session B's INSERT blocks because Session A's `SERIALIZABLE` transaction protects the range of keys matching the Engineering department condition.

The department index supports the range-locking operation.

**Session A – Second Range Read**

Execute the same SELECT again while Session B is blocked.

**Observed result:** The query still returns two Engineering employees.

Then Session A executes:

```sql
COMMIT TRANSACTION;
```

Session B resumes, completes the INSERT, and commits.

**Conclusion:**

`SERIALIZABLE` prevents phantom reads by protecting the range of rows matching the query predicate until the transaction finishes.

## 8. Isolation Level Comparison

| Isolation level | Dirty read | Non-repeatable read | Phantom read |
|---|---|---|---|
| READ UNCOMMITTED | Possible | Possible | Possible |
| READ COMMITTED | Prevented | Possible | Possible |
| REPEATABLE READ | Prevented | Prevented | Possible |
| SERIALIZABLE | Prevented | Prevented | Prevented |

### Lowest Isolation Level Required to Prevent Each Anomaly

| Anomaly | Lowest preventing isolation level | Reason |
|---|---|---|
| Dirty Read | READ COMMITTED | Prevents reading uncommitted changes. |
| Non-Repeatable Read | REPEATABLE READ | Retains locks on rows already read. |
| Phantom Read | SERIALIZABLE | Protects the predicate range against qualifying inserts. |

## 9. Evidence and Screenshot Details

The `Evidence` folder contains 17 screenshots.

### Dirty Read – 5 Screenshots

1. `DirtyRead_SessionA.png` – Session A shows the uncommitted salary update.
2. `DirtyRead_SessionB.png` – Session B reads the uncommitted salary under READ UNCOMMITTED.
3. `DirtyRead_AfterRollback.png` – Salary returns to 60000.00 after rollback.
4. `DirtyRead_Prevention_SessionA.png` – Session A performs the update under READ COMMITTED.
5. `DirtyRead_Prevention_SessionB.png` – Session B waits and then reads the committed value after rollback.

### Non-Repeatable Read – 6 Screenshots

1. `NonRepeatableRead_SessionA_FirstRead.png` – First read returns 60000.00.
2. `NonRepeatableRead_SessionB_UpdateCommit.png` – Session B updates and commits 75000.00.
3. `NonRepeatableRead_SessionA_SecondRead.png` – Second read returns 75000.00.
4. `NonRepeatableRead_Prevention_SessionA_FirstRead.png` – First read under REPEATABLE READ.
5. `NonRepeatableRead_Prevention_SessionB_UpdateCommit.png` – Session B's update waits for Session A.
6. `NonRepeatableRead_Prevention_SessionA_SecondRead.png` – Session A reads the unchanged 60000.00 before committing.

### Phantom Read – 6 Screenshots

1. `PhantomRead_SessionA_FirstRead.png` – First range query returns two Engineering employees.
2. `PhantomRead_SessionB_InsertCommit.png` – Session B inserts and commits Karan Mehta.
3. `PhantomRead_SessionA_SecondRead.png` – Second range query returns three Engineering employees.
4. `PhantomRead_Prevention_SessionA_FirstRead.png` – First range query under SERIALIZABLE returns two employees.
5. `PhantomRead_Prevention_SessionB_InsertCommit.png` – Session B's insert waits until Session A commits and then completes.
6. `PhantomRead_Prevention_SessionA_SecondRead.png` – Second range query still returns two employees while Session A's transaction is open.


## 10. Final Conclusion

All three read anomalies were reproduced using two concurrent SSMS sessions and then prevented using the appropriate isolation levels.

The experiments demonstrate the trade-off between data consistency and transaction concurrency.

The lowest isolation levels that prevent the three anomalies are:

- Dirty Read: `READ COMMITTED`
- Non-Repeatable Read: `REPEATABLE READ`
- Phantom Read: `SERIALIZABLE`

The implementation includes the database setup script, six-session experiment pairs for reproduction and prevention, result documentation, and 17 screenshots as evidence.