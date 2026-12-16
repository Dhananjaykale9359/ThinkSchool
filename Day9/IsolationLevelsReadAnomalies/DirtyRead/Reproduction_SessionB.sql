
-- ============================================================
-- DAY 9: DIRTY READ - REPRODUCTION
-- SESSION B
-- Purpose: Read uncommitted data from Session A.
-- ============================================================

USE ThinkSchoolDay9;
GO

-- Allow reading uncommitted changes.
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
GO

-- Read Amit Sharma's salary.
SELECT
    RecordId,
    EmployeeName,
    Salary
FROM dbo.Employees
WHERE RecordId = 1;
GO

-- Restore the default isolation level for this session.
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
GO
