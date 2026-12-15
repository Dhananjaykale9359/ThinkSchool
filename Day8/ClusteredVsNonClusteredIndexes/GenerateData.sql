USE ThinkSchoolDay8;
GO

;WITH Numbers AS
(
    SELECT TOP (100000)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.all_objects a
    CROSS JOIN sys.all_objects b
)
INSERT INTO dbo.SalesRecords
(
    RecordId,
    CustomerId,
    OrderDate,
    ProductName,
    Amount,
    City,
    [Status]
)
SELECT
    n,
    ((n - 1) % 1000) + 1,
    DATEADD(DAY, (n - 1) % 365, '2024-01-01'),
    N'Product ' + CAST((n % 5) + 1 AS NVARCHAR(10)),
    CAST(10 + ((n * 17) % 99000) / 100.0 AS DECIMAL(10,2)),
    CASE n % 6
        WHEN 0 THEN N'Pune'
        WHEN 1 THEN N'Mumbai'
        WHEN 2 THEN N'Delhi'
        WHEN 3 THEN N'Chennai'
        WHEN 4 THEN N'Bangalore'
        ELSE N'Hyderabad'
    END,
    CASE n % 4
        WHEN 0 THEN 'Pending'
        WHEN 1 THEN 'Shipped'
        WHEN 2 THEN 'Delivered'
        ELSE 'Cancelled'
    END
FROM Numbers;
GO
