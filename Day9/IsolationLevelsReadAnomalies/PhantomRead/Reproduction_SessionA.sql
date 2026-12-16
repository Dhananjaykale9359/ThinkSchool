
/*
    DAY 9: ISOLATION LEVELS AND READ ANOMALIES

    EXPERIMENT: PHANTOM READ REPRODUCTION
    SESSION A: READ THE SAME RANGE TWICE

    OBJECTIVE:
    Retrieve all employees belonging to Engineering twice.
    Another session will insert a matching employee and commit
    between these two reads.

    EXPECTED RESULT:
    First read  = 2 Engineering employees.
    Second read = 3 Engineering employees.

    This demonstrates a PHANTOM READ using READ COMMITTED.
*/

USE ThinkSchoolDay9;
GO

-- STEP 1: Set the isolation level to READ COMMITTED.
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
GO

-- STEP 2: Start a transaction.
BEGIN TRANSACTION;
GO

-- STEP 3: FIRST RANGE READ.
-- Record the number of Engineering employees returned.
SELECT
    RecordId,
    EmployeeName,
    Department,
    Salary
FROM dbo.Employees
WHERE Department = 'Engineering'
ORDER BY RecordId;
GO

/*
    IMPORTANT:
    Keep this transaction open.

    Switch to Session B and execute Reproduction_SessionB.sql.
    Session B will insert another Engineering employee and commit.

    After Session B commits, return to Session A.
*/

-- STEP 4: SECOND RANGE READ.
-- Check whether an additional Engineering employee appears.
SELECT
    RecordId,
    EmployeeName,
    Department,
    Salary
FROM dbo.Employees
WHERE Department = 'Engineering'
ORDER BY RecordId;
GO

-- STEP 5: Complete the transaction.
COMMIT TRANSACTION;
GO
