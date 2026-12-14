# Day 7 — SQL Joins and CTEs

## Objective

Practice SQL JOIN operations and Common Table Expressions (CTEs) using a SQLite database. Execute the queries through a .NET 10 console application using `Microsoft.Data.Sqlite`.

## Project Structure

```text
Day7/
└── JoinsAndCTEs/
    ├── Schema.sql
    ├── Queries.sql
    ├── Results.txt
    ├── day7.db
    ├── README.md
    └── Day7.SqlRunner/
        ├── Day7.SqlRunner.csproj
        └── Program.cs
```

## Database Schema

The database contains two related tables:

- **Authors**: Stores author IDs and unique author names.
- **Quotes**: Stores quote IDs, author IDs, quote text, and creation timestamps.

The relationship is one-to-many: one author can have multiple quotes. Steve Jobs is included as an author without any quotes to demonstrate LEFT JOIN behavior.

## SQL Exercises

### 1. INNER JOIN

Combines Authors and Quotes using their matching AuthorId values. Returns only authors who have quotes.

### 2. LEFT JOIN

Returns all authors, including those without quotes. Authors without matching quote records have NULL values in the quote columns.

### 3. CROSS JOIN

Produces a Cartesian product between Authors and Quotes. The exercise uses LIMIT 10 to keep the output manageable.

### 4. Non-Recursive CTE

Uses a CTE named `AuthorQuoteCounts` to calculate the number of quotes for each author. The result includes authors with zero quotes.

### 5. Recursive CTE

Uses a recursive CTE named `NumberSeries` to generate a sequence of integers from 1 to 10.

### 6. Combined CTE and Window Function

Uses two CTEs:

- `QuoteCounts`: Calculates the total number of quotes per author.
- `RankedQuotes`: Uses `ROW_NUMBER()` partitioned by author and ordered by the newest quote timestamp.

The final query combines these results to return each author's quote count and most recent quote.

**Why use CTEs instead of correlated subqueries?**

CTEs separate complex logic into readable, reusable query sections. This makes the quote-counting and ranking steps easier to understand, maintain, and test independently.

## Running the Project

Run these commands from the repository root.

### Initialize the database

```powershell
dotnet run --project .\Day7\JoinsAndCTEs\Day7.SqlRunner\Day7.SqlRunner.csproj -- --init
```

### Execute all SQL exercises

```powershell
dotnet run --project .\Day7\JoinsAndCTEs\Day7.SqlRunner\Day7.SqlRunner.csproj --no-build
```

The runner reads `Queries.sql`, executes each exercise, prints the results, and saves the output to `Results.txt`.

**Note:** Database initialization recreates the Authors and Quotes tables. It should be used when intentionally resetting the exercise database.

## Results Summary

| Exercise | SQL Concept | Rows Returned |
|---|---|---:|
| 1 | INNER JOIN | 12 |
| 2 | LEFT JOIN | 13 |
| 3 | CROSS JOIN | 10 |
| 4 | Non-Recursive CTE | 6 |
| 5 | Recursive CTE | 10 |
| 6 | Multiple CTEs and ROW_NUMBER | 6 |

All six exercises executed successfully against the initialized SQLite database.

## Technologies

- C#
- .NET 10
- SQLite
- Microsoft.Data.Sqlite
- SQL JOINs
- Common Table Expressions (CTEs)
- Window Functions
