
/*
    DAY 9: ISOLATION LEVELS AND READ ANOMALIES

    EXPERIMENT: NON-REPEATABLE READ REPRODUCTION
    SESSION B: UPDATE AND COMMIT

    OBJECTIVE:
    Update Amit Sharma's salary and permanently save the change
    while Session A's transaction is still open.

    EXECUTION INSTRUCTIONS:
    1. First execute the first SELECT in Session A.
    2. Execute this script in Session B.
    3. Commit the salary update.
    4. Return to Session A and execute the second SELECT.

    EXPECTED RESULT:
    Session B updates the salary to 75000.00 and commits it.
*/

USE ThinkSchoolDay9;
GO

-- STEP 1: Set the isolation level to READ COMMITTED.
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
GO

-- STEP 2: Start a transaction.
BEGIN TRANSACTION;
GO

-- STEP 3: Update Amit Sharma's salary.
UPDATE dbo.Employees
SET Salary = 75000.00
WHERE RecordId = 1;
GO

-- STEP 4: Verify the updated salary in Session B.
SELECT
    RecordId,
    EmployeeName,
    Salary
FROM dbo.Employees
WHERE RecordId = 1;
GO

-- STEP 5: Commit the transaction.
-- This permanently saves the salary update.
COMMIT TRANSACTION;
GO
