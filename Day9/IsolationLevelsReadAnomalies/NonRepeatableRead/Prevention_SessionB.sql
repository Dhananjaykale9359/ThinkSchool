
/*
    DAY 9: ISOLATION LEVELS AND READ ANOMALIES

    EXPERIMENT: NON-REPEATABLE READ PREVENTION
    SESSION B: UPDATE ATTEMPT

    OBJECTIVE:
    Attempt to update Amit Sharma's salary while Session A
    holds a shared lock under REPEATABLE READ.

    EXECUTION INSTRUCTIONS:
    1. First execute the first SELECT in Session A.
    2. Execute this script in Session B.
    3. The UPDATE should wait because Session A holds a shared lock.
    4. Return to Session A and execute the second SELECT and COMMIT.
    5. Session B should resume and commit its update.

    EXPECTED RESULT:
    Session A reads 60000.00 twice.
    Session B eventually updates the salary to 75000.00.
*/

USE ThinkSchoolDay9;
GO

-- STEP 1: Set the isolation level to READ COMMITTED.
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
GO

-- STEP 2: Start a transaction.
BEGIN TRANSACTION;
GO

-- STEP 3: Attempt to update Amit Sharma's salary.
-- This UPDATE waits while Session A holds its shared lock.
UPDATE dbo.Employees
SET Salary = 75000.00
WHERE RecordId = 1;
GO

-- STEP 4: Verify the updated salary after the UPDATE resumes.
SELECT
    RecordId,
    EmployeeName,
    Salary
FROM dbo.Employees
WHERE RecordId = 1;
GO

-- STEP 5: Commit the update.
COMMIT TRANSACTION;
GO

-- STEP 6: Verify that no transaction remains open.
SELECT @@TRANCOUNT AS OpenTransactionCount;
GO
