# Day 7 – SQL Set Operations

## Objective

Use SQL set operators to solve three data retrieval problems using the `Authors`, `Quotes`, `Tags`, and `QuoteTags` tables.

This exercise demonstrates how `EXCEPT`, `INTERSECT`, and `UNION` operate on two result sets to retrieve, compare, and combine data.

## Database Schema

The exercise uses four tables:

- **Authors:** Stores author information.
- **Quotes:** Stores quotes written by authors.
- **Tags:** Stores tag names and their categories.
- **QuoteTags:** Maps quotes to their associated tags.

### Sample Database Data

The following records are inserted through `Schema.sql` to demonstrate the set operations.

**1. Authors**

| AuthorId | AuthorName |
|---:|---|
| 1 | A. P. J. Abdul Kalam |
| 2 | Mahatma Gandhi |
| 3 | Nelson Mandela |
| 4 | Albert Einstein |
| 5 | Ratan Tata |
| 6 | Steve Jobs |

**2. Quotes**

| QuoteId | AuthorId | QuoteText |
|---:|---:|---|
| 1 | 1 | Dream, dream, dream. |
| 2 | 1 | Excellence is a continuous process. |
| 3 | 2 | Be the change you wish to see. |
| 4 | 2 | The future depends on what you do today. |
| 5 | 3 | It always seems impossible until it is done. |
| 6 | 4 | Imagination is more important than knowledge. |
| 7 | 5 | None can destroy iron, but its own rust can. |
| 8 | 6 | Stay hungry, stay foolish. |

**3. Tags**

| TagId | TagName | Category |
|---:|---|---|
| 1 | Motivation | classic |
| 2 | Wisdom | classic |
| 3 | Leadership | classic |
| 4 | Innovation | modern |
| 5 | Motivation | modern |
| 6 | Technology | modern |
| 7 | Wisdom | modern |

**4. QuoteTags**

| QuoteId | TagId |
|---:|---:|
| 1 | 1 |
| 1 | 5 |
| 2 | 2 |
| 3 | 1 |
| 4 | 3 |
| 5 | 2 |
| 6 | 4 |
| 7 | 5 |

**Data Observations:**

- Steve Jobs has a quote but no associated tag.
- A. P. J. Abdul Kalam has quotes associated with both classic and modern categories.
- Motivation and Wisdom appear in both tag categories.

---

## Exercise 1: Table 1 EXCEPT Table 2

**Table 1:** Authors with Quotes

**Table 2:** Authors with Tagged Quotes

**Expected:** Authors who have quotes but no tags.

**Operator:** `EXCEPT`

### SQL Query

```sql
SELECT AuthorName
FROM Authors
WHERE AuthorId IN (
    SELECT AuthorId
    FROM Quotes
)

EXCEPT

SELECT AuthorName
FROM Authors
WHERE AuthorId IN (
    SELECT q.AuthorId
    FROM Quotes q
    INNER JOIN QuoteTags qt
        ON q.QuoteId = qt.QuoteId
);
```

### Query Execution Result

| AuthorName |
|---|
| Steve Jobs |

**Rows Returned:** 1

**Status:** SUCCESS

### Explanation

`EXCEPT` returns distinct rows present in the first result set but absent from the second result set.

Here, Table 1 contains authors who have quotes, while Table 2 contains authors who have at least one tagged quote.

The operation excludes authors with tagged quotes and returns Steve Jobs because he has a quote without any tag association.

---

## Exercise 2: Table 1 INTERSECT Table 2

**Table 1:** Authors with Classic Tags

**Table 2:** Authors with Modern Tags

**Expected:** Authors who appear in both categories.

**Operator:** `INTERSECT`

### SQL Query

```sql
SELECT DISTINCT a.AuthorName
FROM Authors a
INNER JOIN Quotes q
    ON a.AuthorId = q.AuthorId
INNER JOIN QuoteTags qt
    ON q.QuoteId = qt.QuoteId
INNER JOIN Tags t
    ON qt.TagId = t.TagId
WHERE t.Category = 'classic'

INTERSECT

SELECT DISTINCT a.AuthorName
FROM Authors a
INNER JOIN Quotes q
    ON a.AuthorId = q.AuthorId
INNER JOIN QuoteTags qt
    ON q.QuoteId = qt.QuoteId
INNER JOIN Tags t
    ON qt.TagId = t.TagId
WHERE t.Category = 'modern';
```

### Query Execution Result

| AuthorName |
|---|
| A. P. J. Abdul Kalam |

**Rows Returned:** 1

**Status:** SUCCESS

### Explanation

`INTERSECT` returns only the distinct rows common to both result sets.

Here, Table 1 contains authors associated with classic tags, and Table 2 contains authors associated with modern tags.

The operation identifies authors appearing in both categories. A. P. J. Abdul Kalam is returned because his quotes have associations with both classic and modern tags.

---

## Exercise 3: Table 1 UNION Table 2

**Table 1:** Classic Category Tags

**Table 2:** Modern Category Tags

**Expected:** A combined distinct tag list across both categories.

**Operator:** `UNION`

### SQL Query

```sql
SELECT TagName
FROM Tags
WHERE Category = 'classic'

UNION

SELECT TagName
FROM Tags
WHERE Category = 'modern';
```

### Query Execution Result

| TagName |
|---|
| Innovation |
| Leadership |
| Motivation |
| Technology |
| Wisdom |

**Rows Returned:** 5

**Status:** SUCCESS

### Explanation

`UNION` combines the rows from both result sets and automatically removes duplicate values.

Here, Table 1 contains tag names from the classic category, while Table 2 contains tag names from the modern category.

The operation returns one combined distinct list. Motivation and Wisdom appear in both categories but are included only once in the final result.

---

## Execution Instructions

Run the project from the repository root:

```powershell
dotnet run --project .\Day7\SetOperations\SetOperations.SqlRunner\SetOperations.SqlRunner.csproj
```

The runner performs the following operations:

1. Locates `Schema.sql` and `Queries.sql`.
2. Initializes the SQLite database using the schema and sample data.
3. Reads and executes the three SQL exercises.
4. Displays each exercise title, description, query results, row count, and execution status.

### Execution Summary

| Exercise | Set Operator | Rows Returned | Status |
|---|---|---:|---|
| Authors with Quotes but No Tags | EXCEPT | 1 | SUCCESS |
| Authors in Both Categories | INTERSECT | 1 | SUCCESS |
| Combined Distinct Tag List | UNION | 5 | SUCCESS |

**Overall Execution Status:** All 3 exercises executed successfully.

## Project Structure

```text
SetOperations/
│
├── README.md
├── Schema.sql
├── Queries.sql
├── Results.txt
│
└── SetOperations.SqlRunner/
    ├── Program.cs
    └── SetOperations.SqlRunner.csproj
```

## Key Learnings

- **EXCEPT:** Retrieves rows available in the first result set but not in the second.
- **INTERSECT:** Retrieves only common rows between two result sets.
- **UNION:** Combines two result sets and removes duplicate rows.
- Set operators require compatible result sets with the same number of columns and compatible data types.
- `UNION`, `INTERSECT`, and `EXCEPT` return distinct results by default.

**Conclusion:** Successfully implemented and executed three SQL set-operation exercises using SQLite, demonstrating how to compare and combine data from multiple result sets.