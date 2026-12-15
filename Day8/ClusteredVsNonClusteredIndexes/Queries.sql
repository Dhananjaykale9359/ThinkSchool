USE ThinkSchoolDay8;
GO

-- 1. Clustered index test: RecordId
SET STATISTICS IO ON;

SELECT *
FROM dbo.SalesRecords
WHERE RecordId BETWEEN 50000 AND 50020;

-- 2. Non-clustered index test: CustomerId
SELECT *
FROM dbo.SalesRecords
WHERE CustomerId = 424;

-- 3. Non-clustered index test: OrderDate
SELECT *
FROM dbo.SalesRecords
WHERE OrderDate = '2024-06-01';

SET STATISTICS IO OFF;
GO
