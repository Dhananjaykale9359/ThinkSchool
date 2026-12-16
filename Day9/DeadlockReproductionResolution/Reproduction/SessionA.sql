
-- Day 9: Deadlock Reproduction
-- SESSION A
-- Locks Resource A first, then requests Resource B.

USE ThinkSchoolDay9Deadlock;
GO

SET DEADLOCK_PRIORITY NORMAL;
SET LOCK_TIMEOUT -1;
GO

BEGIN TRANSACTION;

PRINT 'Session A: Updating Resource A';

UPDATE dbo.DeadlockResources
SET Balance = Balance + 100
WHERE ResourceId = 1;

PRINT 'Session A: Resource A locked.';

-- Allow Session B to lock Resource B.
WAITFOR DELAY '00:00:10';

PRINT 'Session A: Requesting Resource B';

UPDATE dbo.DeadlockResources
SET Balance = Balance + 100
WHERE ResourceId = 2;

PRINT 'Session A: Both resources updated.';

COMMIT TRANSACTION;

PRINT 'Session A: Transaction committed.';
GO
