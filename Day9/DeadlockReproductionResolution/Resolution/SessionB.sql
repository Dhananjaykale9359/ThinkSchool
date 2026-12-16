
-- Day 9: Deadlock Resolution
-- SESSION B
-- Always acquire locks in ascending ResourceId order.

USE ThinkSchoolDay9Deadlock;
GO

SET DEADLOCK_PRIORITY NORMAL;
SET LOCK_TIMEOUT -1;
GO

BEGIN TRANSACTION;

PRINT 'Session B: Updating Resource A first';

UPDATE dbo.DeadlockResources
SET Balance = Balance + 200
WHERE ResourceId = 1;

PRINT 'Session B: Resource A locked.';

-- Give Session A time to continue its transaction.
WAITFOR DELAY '00:00:05';

PRINT 'Session B: Updating Resource B second';

UPDATE dbo.DeadlockResources
SET Balance = Balance + 200
WHERE ResourceId = 2;

PRINT 'Session B: Both resources updated.';

COMMIT TRANSACTION;

PRINT 'Session B: Transaction committed.';
GO
