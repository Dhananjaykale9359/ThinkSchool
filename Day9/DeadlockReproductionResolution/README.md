# Day 9 – Reproduce and Resolve a Deadlock

## Objective

Demonstrate a classic SQL Server deadlock using two concurrent sessions, capture the deadlock victim error, and resolve the issue through consistent lock ordering.

## Folder Structure

```text
DeadlockReproductionResolution/
├── Setup.sql
├── Reproduction/
│   ├── SessionA.sql
│   └── SessionB.sql
├── Resolution/
│   ├── SessionA.sql
│   └── SessionB.sql
├── Evidence/
│   ├── Deadlock_SessionA_Success.png
│   ├── Deadlock_SessionB_Victim.png
│   ├── Deadlock_FinalState_AfterReproduction.png
│   ├── Fixed_SessionA.png
│   ├── Fixed_SessionB.png
│   └── Fixed_FinalState.png
├── README.md
└── Results.txt
```

## Database Setup

Database: `ThinkSchoolDay9Deadlock`

Table: `dbo.DeadlockResources`

Initial data:

| Resource   | Initial Balance |
| ---------- | --------------: |
| Resource A |            1000 |
| Resource B |            2000 |

## 1. Deadlock Reproduction

Two separate SSMS sessions were executed concurrently.

- Session A updated Resource A first and then requested Resource B.
- Session B updated Resource B first and then requested Resource A.
- Each session held a lock required by the other session.
- SQL Server detected the circular wait and selected Session B as the deadlock victim.

### Observed Result

- Session A completed successfully.
- Session B received SQL Server error 1205.
- Session B's transaction was rolled back.

### Evidence

- `Deadlock_SessionA_Success.png`
- `Deadlock_SessionB_Victim.png`
- `Deadlock_FinalState_AfterReproduction.png`

## 2. Deadlock Resolution

Both sessions were modified to acquire resources in the same order:

1. Resource A (ResourceId = 1)
2. Resource B (ResourceId = 2)

### Observed Result

- Session A committed successfully.
- Session B committed successfully.
- Neither session encountered error 1205.

### Why the Fix Works

Consistent lock ordering prevents circular waiting because both transactions request resources in the same sequence.

### Evidence

- `Fixed_SessionA.png`
- `Fixed_SessionB.png`
- `Fixed_FinalState.png`

## 3. Final Results

| Test                      | Result                |
| ------------------------- | --------------------- |
| Deadlock reproduction     | Successful            |
| Deadlock victim detection | Session B, Error 1205 |
| Consistent lock ordering  | Implemented           |
| Session A after fix       | Committed             |
| Session B after fix       | Committed             |
| Deadlock after fix        | Not observed          |

## Key Learning

Deadlocks occur when concurrent transactions hold locks that the other transactions need. Acquiring resources in a consistent order helps prevent circular waits and reduces deadlock risk.
