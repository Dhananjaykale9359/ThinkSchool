
/*
    DAY 9: ISOLATION LEVELS AND READ ANOMALIES

    EXPERIMENT: DIRTY READ PREVENTION
    SESSION B: READ USING READ COMMITTED

    OBJECTIVE:
    Attempt to read the employee's salary while Session A
    has an uncommitted UPDATE transaction.

    EXECUTION INSTRUCTIONS:
    1. First execute Prevention_SessionA.sql in Session A.
    2. Ensure Session A has updated the salary to 80000.00.
    3. Execute this script in Session B.
    4. The SELECT statement should be blocked while
       Session A's transaction remains open.
    5. After Session A executes ROLLBACK, this query
       should resume automatically.

    EXPECTED RESULT:
    Session B should read Salary = 60000.00 after
    Session A rolls back.

    CONCLUSION:
    READ COMMITTED prevents dirty reads.
*/

USE ThinkSchoolDay9;
GO

-- STEP 1: Set the isolation level to READ COMMITTED.
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
GO

-- STEP 2: Attempt to read Amit Sharma's salary.
-- This query waits while Session A holds its uncommitted update.
SELECT
    RecordId,
    EmployeeName,
    Salary
FROM dbo.Employees
WHERE RecordId = 1;
GO

-- EXPECTED RESULT AFTER SESSION A ROLLBACK:
-- RecordId: 1
-- EmployeeName: Amit Sharma
-- Salary: 60000.00
