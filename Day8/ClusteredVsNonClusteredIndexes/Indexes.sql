USE ThinkSchoolDay8;
GO

-- Clustered index on RecordId
CREATE CLUSTERED INDEX CX_SalesRecords_RecordId
ON dbo.SalesRecords (RecordId);
GO

-- Non-clustered index on CustomerId
CREATE NONCLUSTERED INDEX IX_SalesRecords_CustomerId
ON dbo.SalesRecords (CustomerId);
GO

-- Non-clustered index on OrderDate
CREATE NONCLUSTERED INDEX IX_SalesRecords_OrderDate
ON dbo.SalesRecords (OrderDate);
GO
