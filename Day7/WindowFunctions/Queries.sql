
-- Exercise : ROW_NUMBER() - Row Number by Author
SELECT
    a.AuthorName,
    q.QuoteId,
    q.QuoteText,
    q.CreatedAtUtc,
    ROW_NUMBER() OVER (
        PARTITION BY q.AuthorId
        ORDER BY q.CreatedAtUtc, q.QuoteId
    ) AS RowNumber
FROM Quotes q
INNER JOIN Authors a ON a.AuthorId = q.AuthorId
ORDER BY a.AuthorName, q.CreatedAtUtc, q.QuoteId;

-- Exercise : RANK() - Rank Quotes by Date
SELECT
    a.AuthorName,
    q.QuoteId,
    q.CreatedAtUtc,
    RANK() OVER (
        PARTITION BY q.AuthorId
        ORDER BY q.CreatedAtUtc
    ) AS QuoteRank
FROM Quotes q
INNER JOIN Authors a ON a.AuthorId = q.AuthorId
ORDER BY a.AuthorName, q.CreatedAtUtc, q.QuoteId;

-- Exercise : LEAD() - Get the next quote date per author
SELECT
    a.AuthorName,
    q.QuoteId,
    q.CreatedAtUtc,
    LEAD(q.CreatedAtUtc) OVER (
        PARTITION BY q.AuthorId
        ORDER BY q.CreatedAtUtc, q.QuoteId
    ) AS NextQuoteDate
FROM Quotes q
INNER JOIN Authors a ON a.AuthorId = q.AuthorId
ORDER BY a.AuthorName, q.CreatedAtUtc, q.QuoteId;

-- Exercise : Main exercise - Running Quote Count and Days Since Previous Quote
WITH QuoteHistory AS (
    SELECT
        a.AuthorName,
        q.AuthorId,
        q.QuoteId,
        q.QuoteText,
        q.CreatedAtUtc,

        SUM(1) OVER (
            PARTITION BY q.AuthorId
            ORDER BY q.CreatedAtUtc, q.QuoteId
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS RunningCount,

        LAG(q.CreatedAtUtc) OVER (
            PARTITION BY q.AuthorId
            ORDER BY q.CreatedAtUtc, q.QuoteId
        ) AS PreviousQuoteDate

    FROM Quotes q
    INNER JOIN Authors a ON a.AuthorId = q.AuthorId
)
SELECT
    AuthorName,
    QuoteId,
    QuoteText,
    CreatedAtUtc,
    RunningCount,
    PreviousQuoteDate,
    CASE
        WHEN PreviousQuoteDate IS NULL THEN NULL
        ELSE CAST(
            julianday(CreatedAtUtc) - julianday(PreviousQuoteDate)
            AS INTEGER
        )
    END AS GapInDays
FROM QuoteHistory
ORDER BY AuthorName, CreatedAtUtc, QuoteId;
