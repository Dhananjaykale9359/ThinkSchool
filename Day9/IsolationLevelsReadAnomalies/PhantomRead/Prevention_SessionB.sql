
-- Day 9: Phantom Read Prevention
-- Session B: Attempts to insert an Engineering employee.
-- Expected: INSERT blocks until Session A commits.

USE ThinkSchoolDay9;
GO

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
GO

BEGIN TRANSACTION;
GO

INSERT INTO dbo.Employees (EmployeeName, Department, Salary)
VALUES ('Karan Mehta', 'Engineering', 70000.00);
GO

-- This runs after the INSERT completes.
SELECT RecordId, EmployeeName, Department, Salary
FROM dbo.Employees
WHERE Department = 'Engineering'
ORDER BY RecordId;
GO

COMMIT TRANSACTION;
GO

SELECT @@TRANCOUNT AS OpenTransactionCount;
GO
