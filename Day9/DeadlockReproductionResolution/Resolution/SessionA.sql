
-- Day 9: Deadlock Resolution
-- SESSION A
-- Always acquire locks in ascending ResourceId order.

USE ThinkSchoolDay9Deadlock;
GO

SET DEADLOCK_PRIORITY NORMAL;
SET LOCK_TIMEOUT -1;
GO

BEGIN TRANSACTION;

PRINT 'Session A: Updating Resource A first';

UPDATE dbo.DeadlockResources
SET Balance = Balance + 100
WHERE ResourceId = 1;

PRINT 'Session A: Resource A locked.';

-- Give Session B time to attempt the same first resource.
WAITFOR DELAY '00:00:05';

PRINT 'Session A: Updating Resource B second';

UPDATE dbo.DeadlockResources
SET Balance = Balance + 100
WHERE ResourceId = 2;

PRINT 'Session A: Both resources updated.';

COMMIT TRANSACTION;

PRINT 'Session A: Transaction committed.';
GO
