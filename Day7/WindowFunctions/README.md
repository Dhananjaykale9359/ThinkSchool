# Day 7 — SQL Window Functions

## Overview

This exercise demonstrates SQL window functions using SQLite. It explores ranking, sequencing, accessing adjacent rows, and calculating running totals without collapsing individual records.

## Project Structure

```text
WindowFunctions/
├── WindowFunctions.SqlRunner/
│   ├── Program.cs
│   └── WindowFunctions.SqlRunner.csproj
├── Schema.sql
├── Queries.sql
├── Results.txt
└── README.md
```

## Database Schema

The database contains two tables:

- **Authors:** Stores author IDs and unique author names.
- **Quotes:** Stores quote IDs, author IDs, quote text, and creation timestamps.

The sample dataset contains six authors and fourteen quotes. It includes authors with multiple quotes and timestamps with ties to demonstrate ranking behavior.

## Exercises

### 1. ROW_NUMBER() — Row Number by Author

Assigns a unique sequential number to each quote within its author's partition.

- Uses `PARTITION BY AuthorId`.
- Orders quotes by `CreatedAtUtc` and `QuoteId`.
- Restarts numbering for each author.

### 2. RANK() — Rank Quotes by Date

Ranks quotes by their creation date within each author.

- Uses `PARTITION BY AuthorId`.
- Quotes with identical timestamps receive the same rank.
- Leaves gaps in subsequent ranks when ties occur.

### 3. LEAD() — Get the Next Quote Date per Author

Retrieves the creation date of the next quote for each author.

- Uses `LEAD(CreatedAtUtc)`.
- Orders records chronologically within each author.
- Returns `NULL` when no subsequent quote exists.

### 4. Running Quote Count and Days Since Previous Quote

Uses a Common Table Expression (CTE) with multiple window functions.

- `SUM(1) OVER` calculates the running quote count for each author.
- `LAG(CreatedAtUtc)` retrieves the previous quote's timestamp.
- `julianday()` calculates the difference between consecutive quote dates.
- `CASE` handles the first quote, where no previous date exists.

## Technologies Used

- C#
- .NET 10
- SQLite
- Microsoft.Data.Sqlite
- SQL Window Functions

## How to Run

Run the following commands from the repository root:

```powershell
dotnet restore .\Day7\WindowFunctions\WindowFunctions.SqlRunner\WindowFunctions.SqlRunner.csproj

dotnet build .\Day7\WindowFunctions\WindowFunctions.SqlRunner\WindowFunctions.SqlRunner.csproj

dotnet run --project .\Day7\WindowFunctions\WindowFunctions.SqlRunner\WindowFunctions.SqlRunner.csproj
```

The runner reads `Schema.sql` and `Queries.sql`, initializes the SQLite database, executes all four exercises, and displays formatted results in the console.

## Execution Results

All four exercises execute successfully, returning fourteen rows each.

### Sample Output — Exercise 1: ROW_NUMBER()

```text
AuthorName           | QuoteId | QuoteText                              | CreatedAtUtc        | RowNumber
---------------------|---------|----------------------------------------|---------------------|----------
A. P. J. Abdul Kalam | 1       | Dream, dream, dream. Dreams transform... | 2026-01-01 09:00:00 | 1
A. P. J. Abdul Kalam | 2       | You have to dream before your dreams... | 2026-01-05 10:00:00 | 2
A. P. J. Abdul Kalam | 3       | Excellence is a continuous process...   | 2026-01-05 10:00:00 | 3
A. P. J. Abdul Kalam | 4       | Small aim is a crime; have great aim.    | 2026-01-12 11:00:00 | 4
```

### Sample Output — Exercise 2: RANK()

```text
AuthorName           | QuoteId | CreatedAtUtc        | QuoteRank
---------------------|---------|---------------------|----------
A. P. J. Abdul Kalam | 1       | 2026-01-01 09:00:00 | 1
A. P. J. Abdul Kalam | 2       | 2026-01-05 10:00:00 | 2
A. P. J. Abdul Kalam | 3       | 2026-01-05 10:00:00 | 2
A. P. J. Abdul Kalam | 4       | 2026-01-12 11:00:00 | 4
```

### Sample Output — Exercise 3: LEAD()

```text
AuthorName           | QuoteId | CreatedAtUtc        | NextQuoteDate
---------------------|---------|---------------------|---------------------
A. P. J. Abdul Kalam | 1       | 2026-01-01 09:00:00 | 2026-01-05 10:00:00
A. P. J. Abdul Kalam | 2       | 2026-01-05 10:00:00 | 2026-01-05 10:00:00
A. P. J. Abdul Kalam | 3       | 2026-01-05 10:00:00 | 2026-01-12 11:00:00
A. P. J. Abdul Kalam | 4       | 2026-01-12 11:00:00 | NULL
```

### Sample Output — Exercise 4: Running Count and Date Difference

```text
AuthorName           | QuoteId | RunningQuoteCount | DaysSincePreviousQuote
---------------------|---------|-------------------|----------------------
A. P. J. Abdul Kalam | 1       | 1                 | NULL
A. P. J. Abdul Kalam | 2       | 2                 | 4
A. P. J. Abdul Kalam | 3       | 3                 | 0
A. P. J. Abdul Kalam | 4       | 4                 | 7
```

*Note: Quote text is shortened in the sample output for readability. The complete execution output is saved in `Results.txt`.*
      Detailed output are available are in the Result.txt

## Key Learnings

- Difference between `ROW_NUMBER()` and `RANK()`.
- How `PARTITION BY` separates calculations by author.
- How `LEAD()` and `LAG()` access adjacent rows.
- How window frames calculate cumulative values.
- How CTEs organize complex SQL queries.
- How SQLite date functions calculate differences between timestamps.
