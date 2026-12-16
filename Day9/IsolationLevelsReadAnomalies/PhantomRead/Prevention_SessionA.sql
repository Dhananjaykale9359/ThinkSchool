
-- Day 9: Phantom Read Prevention
-- Session A: SERIALIZABLE isolation level
-- Expected: Session B's INSERT is blocked until this transaction commits.

USE ThinkSchoolDay9;
GO

SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
GO

BEGIN TRANSACTION;
GO

-- STEP 1: Read all Engineering employees.
-- Expected: 2 rows.
SELECT RecordId, EmployeeName, Department, Salary
FROM dbo.Employees
WHERE Department = 'Engineering'
ORDER BY RecordId;
GO

-- IMPORTANT:
-- Keep this transaction OPEN.
-- Now execute Session B's INSERT.
-- It should block because SERIALIZABLE protects the range.
--
-- STEP 2: After Session B is blocked, execute this query:
SELECT RecordId, EmployeeName, Department, Salary
FROM dbo.Employees
WHERE Department = 'Engineering'
ORDER BY RecordId;
GO

-- Expected: Still 2 rows.
-- Session B's INSERT has not completed yet.

-- STEP 3: Release the range lock.
COMMIT TRANSACTION;
GO

SELECT @@TRANCOUNT AS OpenTransactionCount;
GO
