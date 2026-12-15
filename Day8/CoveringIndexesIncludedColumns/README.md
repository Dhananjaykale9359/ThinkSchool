# Day 8 — Covering Indexes + Included Columns

## 1. Assignment Objective

The objective of this exercise was to understand how a covering index improves query performance by eliminating Key Lookups.

I started with a query that used an existing non-clustered index but performed a Key Lookup to retrieve the remaining required columns. I then created a covering index using the `INCLUDE` clause and compared the actual execution plans and logical reads.

**Database:** `ThinkSchoolDay8`

**Table:** `dbo.SalesRecords`

**Total Records:** 100,000

## 2. Understanding Covering Indexes

A covering index is a non-clustered index that contains all the columns required by a particular query.

When an existing non-clustered index does not contain all the requested columns, SQL Server may perform a Key Lookup to retrieve the missing columns from the clustered index.

Using the `INCLUDE` clause, additional columns can be stored in the non-clustered index. This allows SQL Server to retrieve the required data directly from the index and avoid the Key Lookup.

## 3. Before — Existing Index and Key Lookup

**Query:**

```sql
SELECT *
FROM dbo.SalesRecords
WHERE CustomerId = 424;
```

**Existing Index:**

`IX_SalesRecords_CustomerId`

**Execution Plan Observed:**
- Index Seek
- Key Lookup
- Nested Loops

**Statistics:**
- Scan Count: 1
- Logical Reads: 317

SQL Server used the existing non-clustered index to locate matching records but performed Key Lookups to retrieve the remaining columns.

## 4. Covering Index Implementation

Created a new non-clustered index with included columns:

```sql
CREATE NONCLUSTERED INDEX
    IX_SalesRecords_CustomerId_Covering
ON dbo.SalesRecords (CustomerId)
INCLUDE (OrderDate, ProductName, Amount, City, Status);
```

`CustomerId` is the index key, while the other required columns are included in the index. The clustered key `RecordId` is already carried by the non-clustered index.

## 5. After — Covering Index

Executed the same query again:

```sql
SELECT *
FROM dbo.SalesRecords
WHERE CustomerId = 424;
```

**Execution Plan Observed:**
- Index Seek using the covering index.
- Key Lookup eliminated.

**Statistics:**
- Scan Count: 1
- Logical Reads: 4

SQL Server retrieved the required columns directly from the covering index without performing an additional Key Lookup.

## 6. Performance Comparison

| Measurement | Before | After |
|---|---:|---:|
| Logical Reads | 317 | 4 |
| Scan Count | 1 | 1 |
| Key Lookup | Present | Eliminated |

**Logical Reads Saved:** 313

**Logical Reads Reduction:** 98.74%

Calculation:

`(317 - 4) / 317 × 100 = 98.74%`

The experiment demonstrated a significant reduction in logical reads after creating the covering index.

## 7. Evidence Screenshots

All execution-plan and logical-read screenshots are available in the `Evidence` folder.

| Screenshot | Description |
|---|---|
| `Before_KeyLookup_Plan.png` | Actual execution plan showing the Key Lookup. |
| `Before_LogicalReads.png` | Messages output showing 317 logical reads. |
| `After_CoveringIndex_Plan.png` | Actual execution plan showing the Key Lookup eliminated. |
| `After_LogicalReads.png` | Messages output showing 4 logical reads. |

## 8. Folder and File Structure

```text
Day8/
└── CoveringIndexesIncludedColumns/
    ├── CoveringIndex.sql
    ├── Results.txt
    ├── README.md
    └── Evidence/
        ├── Before_KeyLookup_Plan.png
        ├── Before_LogicalReads.png
        ├── After_CoveringIndex_Plan.png
        └── After_LogicalReads.png
```

### File Descriptions

- **CoveringIndex.sql:** Contains the baseline query, covering index creation statement, and after query.
- **Results.txt:** Records the before-and-after execution-plan observations and logical-read comparison.
- **README.md:** Explains the assignment objective, implementation, findings, evidence, and conclusion.
- **Evidence/:** Contains screenshots proving the before-and-after execution plans and logical reads.

## 9. Conclusion

By creating a covering non-clustered index with included columns, I eliminated the Key Lookup from the execution plan and reduced logical reads from 317 to 4.

This exercise demonstrated how an appropriately designed covering index can improve query performance and reduce additional data-access operations.

## 10. Git and Pull Request Details

**Assignment:** Day 8 — Covering Indexes + Included Columns

**Branch Name:** `day8-covering-indexes-included-columns`

**Target Branch:** `practice`

**Repository:** `thinkbridge-rnd/ThinkSchool--Dhananjay-Kale`

**PR Title:** Day 8: Covering Indexes and Included Columns

**PR Link:** To be added after creating the pull request.

**Status:** Implementation and evidence preparation completed; pending final review and PR submission.