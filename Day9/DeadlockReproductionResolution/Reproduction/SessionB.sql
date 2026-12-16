
-- Day 9: Deadlock Reproduction
-- SESSION B
-- Locks Resource B first, then requests Resource A.

USE ThinkSchoolDay9Deadlock;
GO

SET DEADLOCK_PRIORITY NORMAL;
SET LOCK_TIMEOUT -1;
GO

BEGIN TRANSACTION;

PRINT 'Session B: Updating Resource B';

UPDATE dbo.DeadlockResources
SET Balance = Balance + 200
WHERE ResourceId = 2;

PRINT 'Session B: Resource B locked.';

-- Allow Session A to lock Resource A.
WAITFOR DELAY '00:00:10';

PRINT 'Session B: Requesting Resource A';

UPDATE dbo.DeadlockResources
SET Balance = Balance + 200
WHERE ResourceId = 1;

PRINT 'Session B: Both resources updated.';

COMMIT TRANSACTION;

PRINT 'Session B: Transaction committed.';
GO
