
/*
    DAY 9: ISOLATION LEVELS AND READ ANOMALIES

    EXPERIMENT: DIRTY READ PREVENTION
    SESSION A: UPDATE AND ROLLBACK

    OBJECTIVE:
    Update an employee's salary inside an uncommitted transaction.
    Session A can see its own uncommitted change.

    EXECUTION INSTRUCTIONS:
    1. Execute this script in Session A.
    2. Keep the transaction open after the UPDATE.
    3. Switch to Session B and execute Prevention_SessionB.sql.
    4. Session B should be blocked because READ COMMITTED
       cannot read Session A's uncommitted change.
    5. Return to Session A and execute the ROLLBACK section below.

    EXPECTED RESULT:
    Session A sees Salary = 80000.00 before rollback.
    After rollback, the salary returns to 60000.00.
*/

USE ThinkSchoolDay9;
GO

-- STEP 1: Set the isolation level to READ COMMITTED.
-- This prevents other sessions from reading uncommitted changes.
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
GO

-- STEP 2: Start a transaction.
BEGIN TRANSACTION;
GO

-- STEP 3: Update Amit Sharma's salary.
-- This change is not permanently saved until COMMIT.
UPDATE dbo.Employees
SET Salary = 80000.00
WHERE RecordId = 1;
GO

-- STEP 4: Verify the updated salary in Session A.
-- Session A can read its own uncommitted changes.
SELECT
    RecordId,
    EmployeeName,
    Salary
FROM dbo.Employees
WHERE RecordId = 1;
GO

/*
    IMPORTANT:
    Do not execute ROLLBACK yet.

    First, execute Prevention_SessionB.sql in Session B.
    Session B's SELECT should remain blocked until this
    transaction is completed.

    STEP 5: After Session B becomes blocked, execute
    the following ROLLBACK command in Session A.
*/

-- ROLLBACK TRANSACTION;
-- GO

/*
    STEP 6: Verify that the transaction is closed.
    Expected OpenTransactionCount = 0.
*/

-- SELECT @@TRANCOUNT AS OpenTransactionCount;
-- GO
