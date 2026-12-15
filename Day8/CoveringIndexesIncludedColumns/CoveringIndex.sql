
USE ThinkSchoolDay8;
GO

-- Enable logical read statistics
SET STATISTICS IO ON;
GO

-- BEFORE: Query using the existing CustomerId index
-- Expected plan: Index Seek + Key Lookup

SELECT *
FROM dbo.SalesRecords
WHERE CustomerId = 424;
GO

-- AFTER: Create a covering non-clustered index
-- INCLUDE columns required by SELECT *

CREATE NONCLUSTERED INDEX
    IX_SalesRecords_CustomerId_Covering
ON dbo.SalesRecords (CustomerId)
INCLUDE (OrderDate, ProductName, Amount, City, Status);
GO

-- AFTER: Run the exact same query again
-- Expected plan: Index Seek without Key Lookup

SELECT *
FROM dbo.SalesRecords
WHERE CustomerId = 424;
GO

SET STATISTICS IO OFF;
GO
