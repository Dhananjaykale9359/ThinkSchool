# Day 8 — Covering Indexes and Included Columns

## Objective

The objective of this task was to understand how a covering non-clustered index with included columns can help SQL Server retrieve the required columns without performing a Key Lookup.

I used an existing `CustomerId` non-clustered index, compared the execution plan, created a covering index using the `INCLUDE` clause, and analyzed its storage requirements, usage, and write-side maintenance impact.

## 1. Baseline Query — Before Covering Index

The baseline query retrieves only the six columns required by the application. It does not use `SELECT *`.

```sql
SELECT
    CustomerId,
    OrderDate,
    ProductName,
    Amount,
    City,
    Status
FROM dbo.SalesRecords
WHERE CustomerId = 424;
```

**Observed results:**

- Rows returned: 100
- Scan count: 1
- Logical reads: 4
- Physical reads: 2
- Read-ahead reads: 1
- CPU time: 0 ms
- Elapsed time: 73 ms

The initial execution plan and query were examined to identify the Key Lookup operation.

## 2. Creating the Covering Index

I created a non-clustered index on `CustomerId` and included the other columns required by the query.

```sql
CREATE NONCLUSTERED INDEX
    IX_SalesRecords_CustomerId_Covering
ON dbo.SalesRecords (CustomerId)
INCLUDE
(
    OrderDate,
    ProductName,
    Amount,
    City,
    Status
);
```

The included columns are stored at the leaf level of the non-clustered index. This allows SQL Server to retrieve the selected columns from the index without needing to look them up separately in the base table.

## 3. Verifying the Index Columns

I used SQL Server system catalog views to verify the index key and included columns.

The verification query checks:

- `KeyOrdinal`: identifies the index key column.
- `IsIncludedColumn`: identifies columns added through the `INCLUDE` clause.

This confirms that `CustomerId` is the key column and the remaining five selected columns are included columns.

## 4. Query Results — After Covering Index

I executed the same query again after creating the covering index.

**Observed results:**

- Rows returned: 100
- Scan count: 1
- Logical reads: 4
- Physical reads: 0
- Read-ahead reads: 0
- CPU time: 0 ms
- Elapsed time: 56 ms

The actual execution plan was examined to check whether SQL Server used the covering index without a Key Lookup.

## 5. Before and After Comparison

| Metric | Before | After |
|---|---:|---:|
| Rows returned | 100 | 100 |
| Scan count | 1 | 1 |
| Logical reads | 4 | 4 |
| Physical reads | 2 | 0 |
| Read-ahead reads | 1 | 0 |
| CPU time | 0 ms | 0 ms |
| Elapsed time | 73 ms | 56 ms |

**Important observation:**

Logical reads remained the same in these individual executions. The physical reads and elapsed time also depend on buffer-cache state and execution conditions. Therefore, these measurements do not establish a repeatable logical-read or elapsed-time reduction.

The primary objective is to verify the execution plan and understand how the covering index can avoid the Key Lookup.

## 6. Index Storage Analysis

I queried SQL Server's index-related DMVs to compare the storage used by the original and covering indexes.

| Index | Reserved Pages | Reserved Size | Used Pages | Used Size |
|---|---:|---:|---:|---:|
| Original CustomerId index | 273 | 2.13 MB | 189 | 1.48 MB |
| Covering CustomerId index | 969 | 7.57 MB | 891 | 6.96 MB |

**Additional storage:**

- Additional reserved storage: approximately 5.44 MB.
- Additional used storage: approximately 5.48 MB.
- The covering index uses approximately 3.56 times the reserved storage of the original index.

This demonstrates the storage trade-off of adding included columns.

## 7. Index Usage and Redundancy Analysis

I inspected the index usage statistics for both indexes.

| Index | User Seeks | User Scans | User Lookups | User Updates |
|---|---:|---:|---:|---:|
| Original CustomerId index | 4 | 0 | 0 | 0 |
| Covering CustomerId index | 1 | 0 | 0 | 0 |

Both indexes have recorded usage.

I retained the original index because it is narrower and may still be useful for queries that need only `CustomerId` or fewer columns.

The available usage counters represent recorded activity since the relevant SQL Server statistics were reset or the service restarted. They are not sufficient by themselves to conclude that the original index is redundant.

## 8. Write-Side Maintenance Analysis

I tested the impact of updating the `Amount` column with and without the covering index.

The test updated the 100 rows matching `CustomerId = 424`. Both tests were executed inside transactions and rolled back to preserve the original data.

**Update query:**

```sql
UPDATE dbo.SalesRecords
SET Amount = Amount + 0.01
WHERE CustomerId = 424;
```

### With covering index

- Rows affected: 100
- Logical reads: 1148
- Physical reads: 103
- Read-ahead reads: 53
- CPU time: 125 ms
- Elapsed time: 18663 ms
- Transaction: Rolled back

### Without covering index

- Rows affected: 100
- Logical reads: 917
- Physical reads: 0
- Read-ahead reads: 0
- CPU time: 0 ms
- Elapsed time: 17 ms
- Transaction: Rolled back

**Observation:**

Because `Amount` is an included column, updating it requires SQL Server to maintain the covering index.

The run with the covering index recorded 231 additional logical reads. However, the physical-read and elapsed-time conditions differed significantly, so the timings should not be treated as a controlled measurement of the index's write overhead.

The test demonstrates the additional index-maintenance consideration when included columns are updated.

## 9. Evidence

The `Evidence` folder contains the screenshots and output files used for this analysis.

| File | Description |
|---|---|
| `Before_CoveringIndex_Plan.png` | Actual execution plan before creating the covering index. |
| `After_CoveringIndex_Plan.png` | Actual execution plan after creating the covering index. |
| `Before_LogicalReads.png` | Messages output for the baseline query. |
| `After_LogicalReads.png` | Messages output for the query after creating the covering index. |
| `WriteMaintenance_WithCoveringIndex.txt` | Write-maintenance test results with the covering index. |
| `WriteMaintenance_WithoutCoveringIndex.txt` | Write-maintenance test results without the covering index. |

## 10. Conclusion

This task helped me understand how covering indexes and included columns work in SQL Server.

I used explicit column selection, created a covering non-clustered index, verified its key and included columns, and examined the actual execution plans.

I also evaluated the storage cost, index usage, possible redundancy of the original index, and write-side maintenance impact.

The key learning is that covering indexes can help avoid Key Lookups, but they introduce additional storage and maintenance costs. Index design should therefore consider both read and write workloads rather than focusing only on query performance.

## Git and Pull Request Details

- **Repository:** `thinkbridge-rnd/ThinkSchool--Dhananjay-Kale`
- **Task folder:** `Day8/CoveringIndexesIncludedColumns/`
- **Branch:** `day8-covering-indexes-review-improvements`
- **Target branch:** `practice`
- **PR title:** `Day 8: Covering Indexes and Included Columns — Mentor Feedback Improvements`
