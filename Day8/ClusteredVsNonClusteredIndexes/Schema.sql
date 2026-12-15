USE ThinkSchoolDay8;
GO

CREATE TABLE dbo.SalesRecords
(
    RecordId INT NOT NULL,
    CustomerId INT NOT NULL,
    OrderDate DATE NOT NULL,
    ProductName NVARCHAR(50) NOT NULL,
    Amount DECIMAL(10,2) NOT NULL,
    City NVARCHAR(50) NOT NULL,
    [Status] VARCHAR(20) NOT NULL
);
GO
