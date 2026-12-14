
PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS QuoteTags;
DROP TABLE IF EXISTS Quotes;
DROP TABLE IF EXISTS Tags;
DROP TABLE IF EXISTS Authors;

CREATE TABLE Authors (
    AuthorId INTEGER PRIMARY KEY AUTOINCREMENT,
    AuthorName TEXT NOT NULL UNIQUE
);

CREATE TABLE Quotes (
    QuoteId INTEGER PRIMARY KEY AUTOINCREMENT,
    AuthorId INTEGER NOT NULL,
    QuoteText TEXT NOT NULL,
    CreatedAtUtc TEXT NOT NULL,
    FOREIGN KEY (AuthorId) REFERENCES Authors(AuthorId)
);

CREATE TABLE Tags (
    TagId INTEGER PRIMARY KEY AUTOINCREMENT,
    TagName TEXT NOT NULL,
    Category TEXT NOT NULL
);

CREATE TABLE QuoteTags (
    QuoteId INTEGER NOT NULL,
    TagId INTEGER NOT NULL,
    PRIMARY KEY (QuoteId, TagId),
    FOREIGN KEY (QuoteId) REFERENCES Quotes(QuoteId),
    FOREIGN KEY (TagId) REFERENCES Tags(TagId)
);

-- Authors
INSERT INTO Authors (AuthorName) VALUES
('A. P. J. Abdul Kalam'),
('Mahatma Gandhi'),
('Nelson Mandela'),
('Albert Einstein'),
('Ratan Tata'),
('Steve Jobs');

-- Quotes
INSERT INTO Quotes (AuthorId, QuoteText, CreatedAtUtc) VALUES
(1, 'Dream, dream, dream.', '2026-01-01 09:00:00'),
(1, 'Excellence is a continuous process.', '2026-01-05 10:00:00'),
(2, 'Be the change you wish to see.', '2026-01-02 08:30:00'),
(2, 'The future depends on what you do today.', '2026-01-08 12:00:00'),
(3, 'It always seems impossible until it is done.', '2026-01-03 13:00:00'),
(4, 'Imagination is more important than knowledge.', '2026-01-04 15:00:00'),
(5, 'None can destroy iron, but its own rust can.', '2026-01-06 10:30:00'),
(6, 'Stay hungry, stay foolish.', '2026-01-09 11:00:00');

-- Tags: classic and modern categories
INSERT INTO Tags (TagName, Category) VALUES
('Motivation', 'classic'),
('Wisdom', 'classic'),
('Leadership', 'classic'),
('Innovation', 'modern'),
('Motivation', 'modern'),
('Technology', 'modern'),
('Wisdom', 'modern');

-- QuoteTags
INSERT INTO QuoteTags (QuoteId, TagId) VALUES
(1, 1),
(1, 5),
(2, 2),
(3, 1),
(4, 3),
(5, 2),
(6, 4),
(7, 5);