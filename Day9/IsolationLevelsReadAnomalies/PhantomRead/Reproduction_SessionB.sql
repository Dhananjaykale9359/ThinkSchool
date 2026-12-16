
/*
    DAY 9: ISOLATION LEVELS AND READ ANOMALIES

    EXPERIMENT: PHANTOM READ REPRODUCTION
    SESSION B: INSERT A MATCHING ROW

    OBJECTIVE:
    Insert a new employee into the Engineering department
    while Session A's transaction is still open.

    EXECUTION INSTRUCTIONS:
    1. First execute the initial range SELECT in Session A.
    2. Execute this script in Session B.
    3. Commit the INSERT.
    4. Return to Session A and execute the second range SELECT.

    EXPECTED RESULT:
    A third Engineering employee is inserted and committed.
*/

USE ThinkSchoolDay9;
GO

-- STEP 1: Set the isolation level to READ COMMITTED.
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
GO

-- STEP 2: Start a transaction.
BEGIN TRANSACTION;
GO

-- STEP 3: Insert a new Engineering employee.
INSERT INTO dbo.Employees
(
    EmployeeName,
    Department,
    Salary
)
VALUES
(
    'Karan Mehta',
    'Engineering',
    70000.00
);
GO

-- STEP 4: Verify the Engineering employee records.
SELECT
    RecordId,
    EmployeeName,
    Department,
    Salary
FROM dbo.Employees
WHERE Department = 'Engineering'
ORDER BY RecordId;
GO

-- STEP 5: Commit the INSERT permanently.
COMMIT TRANSACTION;
GO
