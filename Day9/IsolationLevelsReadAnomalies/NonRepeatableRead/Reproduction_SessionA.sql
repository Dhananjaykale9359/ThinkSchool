
/*
    DAY 9: ISOLATION LEVELS AND READ ANOMALIES

    EXPERIMENT: NON-REPEATABLE READ REPRODUCTION
    SESSION A: READ THE SAME ROW TWICE

    OBJECTIVE:
    Read an employee's salary twice within the same transaction.
    Another session will update and commit the salary between
    these two reads.

    EXPECTED RESULT:
    First read  = 60000.00
    Second read = 75000.00

    This demonstrates a NON-REPEATABLE READ using READ COMMITTED.
*/

USE ThinkSchoolDay9;
GO

-- STEP 1: Set the isolation level to READ COMMITTED.
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
GO

-- STEP 2: Start a transaction.
BEGIN TRANSACTION;
GO

-- STEP 3: First read of Amit Sharma's salary.
-- Record this result before proceeding to Session B.
SELECT
    RecordId,
    EmployeeName,
    Salary
FROM dbo.Employees
WHERE RecordId = 1;
GO

/*
    IMPORTANT:
    Keep this transaction open.

    Now switch to Session B and execute
    Reproduction_SessionB.sql.

    After Session B commits its UPDATE, return to Session A
    and execute the SECOND READ section below.
*/

-- STEP 4: Second read after Session B commits its UPDATE.
SELECT
    RecordId,
    EmployeeName,
    Salary
FROM dbo.Employees
WHERE RecordId = 1;
GO

-- STEP 5: Complete the transaction.
COMMIT TRANSACTION;
GO
