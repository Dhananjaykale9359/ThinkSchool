-- =====================================================
-- DAY 7: JOINS AND COMMON TABLE EXPRESSIONS (CTEs)
-- Database: SQLite
-- Tables: Authors, Quotes
-- =====================================================


-- Exercise 1: INNER JOIN (Authors + Quotes)
-- Returns only authors who have at least one quote.

SELECT
    a.AuthorName,
    q.QuoteText,
    q.CreatedAtUtc
FROM Authors a
INNER JOIN Quotes q
    ON a.AuthorId = q.AuthorId
ORDER BY a.AuthorName, q.CreatedAtUtc;


-- Exercise 2: LEFT JOIN (Authors + Quotes)
-- Returns every author, including authors without quotes.

SELECT
    a.AuthorName,
    q.QuoteText
FROM Authors a
LEFT JOIN Quotes q
    ON a.AuthorId = q.AuthorId
ORDER BY a.AuthorName;


-- Exercise 3: CROSS JOIN (Authors x Quotes)
-- Produces every possible author and quote combination.
-- This is a Cartesian product.

SELECT
    a.AuthorName,
    q.QuoteId
FROM Authors a
CROSS JOIN Quotes q
ORDER BY a.AuthorName, q.QuoteId
LIMIT 10;


-- Exercise 4: NON-RECURSIVE CTE (Author Quote Counts)
-- Calculates the number of quotes written by each author.

WITH AuthorQuoteCounts AS (
    SELECT
        AuthorId,
        COUNT(*) AS QuoteCount
    FROM Quotes
    GROUP BY AuthorId
)
SELECT
    a.AuthorName,
    COALESCE(c.QuoteCount, 0) AS QuoteCount
FROM Authors a
LEFT JOIN AuthorQuoteCounts c
    ON a.AuthorId = c.AuthorId
ORDER BY a.AuthorName;


-- Exercise 5: RECURSIVE CTE (Number Series 1 to 10)
-- Generates numbers from 1 to 10.

WITH RECURSIVE NumberSeries(Number) AS (
    SELECT 1

    UNION ALL

    SELECT Number + 1
    FROM NumberSeries
    WHERE Number < 10
)
SELECT Number
FROM NumberSeries;

-- Exercise 6: MULTIPLE CTEs + ROW_NUMBER (Latest Quote per Author)
-- Return each author, their quote count,
-- and their most recent quote.
--
-- QuoteCounts: calculates the total quotes per author.
-- RankedQuotes: ranks quotes from newest to oldest.
-- RowNumber = 1 identifies the most recent quote.

WITH QuoteCounts AS (
    SELECT
        AuthorId,
        COUNT(*) AS QuoteCount
    FROM Quotes
    GROUP BY AuthorId
),
RankedQuotes AS (
    SELECT
        QuoteId,
        AuthorId,
        QuoteText,
        CreatedAtUtc,
        ROW_NUMBER() OVER (
            PARTITION BY AuthorId
            ORDER BY CreatedAtUtc DESC, QuoteId DESC
        ) AS RowNumber
    FROM Quotes
)
SELECT
    a.AuthorName,
    COALESCE(qc.QuoteCount, 0) AS QuoteCount,
    rq.QuoteText AS MostRecentQuote
FROM Authors a
LEFT JOIN QuoteCounts qc
    ON a.AuthorId = qc.AuthorId
LEFT JOIN RankedQuotes rq
    ON a.AuthorId = rq.AuthorId
    AND rq.RowNumber = 1
ORDER BY a.AuthorName
LIMIT 10;
