
-- Day 9: Deadlock Reproduction and Resolution
-- Database setup

IF DB_ID('ThinkSchoolDay9Deadlock') IS NULL
BEGIN
    CREATE DATABASE ThinkSchoolDay9Deadlock;
END;
GO

USE ThinkSchoolDay9Deadlock;
GO

-- Create the table if it does not exist.
IF OBJECT_ID('dbo.DeadlockResources', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.DeadlockResources
    (
        ResourceId INT PRIMARY KEY,
        ResourceName VARCHAR(50) NOT NULL,
        Balance INT NOT NULL
    );
END;
GO

-- Reset the test data for a clean experiment.
DELETE FROM dbo.DeadlockResources;
GO

INSERT INTO dbo.DeadlockResources
    (ResourceId, ResourceName, Balance)
VALUES
    (1, 'Resource A', 1000),
    (2, 'Resource B', 2000);
GO

-- Verify initial data.
SELECT
    ResourceId,
    ResourceName,
    Balance
FROM dbo.DeadlockResources
ORDER BY ResourceId;
GO
