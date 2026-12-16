
/*
    DAY 9: ISOLATION LEVELS AND READ ANOMALIES

    EXPERIMENT: NON-REPEATABLE READ PREVENTION
    SESSION A: REPEATABLE READ

    OBJECTIVE:
    Read the same employee record twice while another session
    attempts to update the salary.

    EXECUTION INSTRUCTIONS:
    1. Execute STEP 1 through STEP 3 in Session A.
    2. Keep the transaction open.
    3. Execute Prevention_SessionB.sql in Session B.
    4. Session B should be blocked while attempting the UPDATE.
    5. Return to Session A and execute STEP 4 and STEP 5.

    EXPECTED RESULT:
    Both reads in Session A should return 60000.00.
    Session B should resume after Session A commits.
*/

USE ThinkSchoolDay9;
GO

-- STEP 1: Set the isolation level to REPEATABLE READ.
SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
GO

-- STEP 2: Start a transaction.
BEGIN TRANSACTION;
GO

-- STEP 3: FIRST READ of Amit Sharma's salary.
-- REPEATABLE READ keeps the shared lock until the transaction ends.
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

    Now execute Prevention_SessionB.sql in Session B.
    Session B's UPDATE should be blocked.
*/

-- STEP 4: SECOND READ of the same employee record.
-- Expected salary is still 60000.00.
SELECT
    RecordId,
    EmployeeName,
    Salary
FROM dbo.Employees
WHERE RecordId = 1;
GO

-- STEP 5: Commit the transaction.
-- This releases the shared lock and allows Session B to continue.
COMMIT TRANSACTION;
GO

-- STEP 6: Verify that no transaction remains open.
SELECT @@TRANCOUNT AS OpenTransactionCount;
GO
