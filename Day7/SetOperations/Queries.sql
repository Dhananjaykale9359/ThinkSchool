
-- Exercise 1: Table 1 EXCEPT Table 2
-- Table 1: Authors with Quotes
-- Table 2: Authors with Tagged Quotes
-- Expected: Authors who have quotes but no tags
-- Operator: EXCEPT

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


-- Exercise 2: Table 1 INTERSECT Table 2
-- Table 1: Authors with Classic Tags
-- Table 2: Authors with Modern Tags
-- Expected: Authors appearing in both sets
-- Operator: INTERSECT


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


-- Exercise 3: Table 1 UNION Table 2
-- Table 1: Classic Category Tags
-- Table 2: Modern Category Tags
-- Expected: Combined distinct tag list
-- Operator: UNION

SELECT TagName
FROM Tags
WHERE Category = 'classic'

UNION

SELECT TagName
FROM Tags
WHERE Category = 'modern';
