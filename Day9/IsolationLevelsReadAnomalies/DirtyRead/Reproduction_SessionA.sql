
-- ============================================================
-- DAY 9: DIRTY READ - REPRODUCTION
-- SESSION A
-- Purpose: Update salary without committing the transaction.
-- ============================================================

USE ThinkSchoolDay9;
GO

-- Start a transaction.
BEGIN TRANSACTION;

-- Temporarily change Amit Sharma's salary.
UPDATE dbo.Employees
SET Salary = 80000.00
WHERE RecordId = 1;

-- Verify the uncommitted change inside Session A.
SELECT
    RecordId,
    EmployeeName,
    Salary
FROM dbo.Employees
WHERE RecordId = 1;

-- IMPORTANT:
-- Do not COMMIT or ROLLBACK yet.
-- Keep this transaction open.
-- Now execute Session B.
