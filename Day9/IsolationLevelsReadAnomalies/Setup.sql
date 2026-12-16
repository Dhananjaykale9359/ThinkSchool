
-- ============================================================
-- THINKSCHOOL DAY 9
-- Topic: Isolation Levels and Read Anomalies
-- File: Setup.sql
-- Purpose: Create database, table, index and sample data
-- ============================================================

USE master;
GO

-- Create database if it does not exist.
IF DB_ID('ThinkSchoolDay9') IS NULL
BEGIN
    CREATE DATABASE ThinkSchoolDay9;
END;
GO

USE ThinkSchoolDay9;
GO

-- Remove the previous table if setup is being rerun.
-- Do not execute this script during active experiments.
DROP TABLE IF EXISTS dbo.Employees;
GO

-- Create Employees table.
CREATE TABLE dbo.Employees
(
    RecordId INT IDENTITY(1,1) PRIMARY KEY,
    EmployeeName VARCHAR(100) NOT NULL,
    Department VARCHAR(50) NOT NULL,
    Salary DECIMAL(10,2) NOT NULL
);
GO

-- Create an index for department range queries.
CREATE INDEX IX_Employees_Department_RecordId
ON dbo.Employees (Department, RecordId);
GO

-- Insert initial sample employee records.
INSERT INTO dbo.Employees
    (EmployeeName, Department, Salary)
VALUES
    ('Amit Sharma', 'Engineering', 60000.00),
    ('Priya Patil', 'Engineering', 65000.00),
    ('Rahul Verma', 'HR', 45000.00),
    ('Sneha Kulkarni', 'Finance', 55000.00),
    ('Neha Joshi', 'Finance', 58000.00);
GO

-- Verify employee records.
SELECT
    RecordId,
    EmployeeName,
    Department,
    Salary
FROM dbo.Employees
ORDER BY RecordId;
GO

-- Verify isolation configuration.
SELECT
    name,
    is_read_committed_snapshot_on,
    snapshot_isolation_state_desc
FROM sys.databases
WHERE name = 'ThinkSchoolDay9';
GO

-- Verify indexes.
EXEC sys.sp_helpindex 'dbo.Employees';
GO

PRINT 'Day 9 database setup completed successfully.';
GO
