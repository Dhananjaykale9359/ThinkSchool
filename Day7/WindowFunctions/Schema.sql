
PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS Quotes;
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

INSERT INTO Authors (AuthorName) VALUES
('A. P. J. Abdul Kalam'),
('Mahatma Gandhi'),
('Nelson Mandela'),
('Albert Einstein'),
('Ratan Tata'),
('Steve Jobs');

INSERT INTO Quotes (AuthorId, QuoteText, CreatedAtUtc) VALUES
(1, 'Dream, dream, dream. Dreams transform into thoughts and thoughts result in action.', '2026-01-01 09:00:00'),
(1, 'You have to dream before your dreams can come true.', '2026-01-05 10:00:00'),
(1, 'Excellence is a continuous process and not an accident.', '2026-01-05 10:00:00'),
(1, 'Small aim is a crime; have great aim.', '2026-01-12 11:00:00'),

(2, 'Be the change that you wish to see in the world.', '2026-01-02 08:30:00'),
(2, 'The future depends on what you do today.', '2026-01-08 12:00:00'),
(2, 'Live as if you were to die tomorrow.', '2026-01-15 09:00:00'),

(3, 'It always seems impossible until it is done.', '2026-01-03 13:00:00'),
(3, 'Education is the most powerful weapon which you can use to change the world.', '2026-01-12 14:00:00'),

(4, 'Life is like riding a bicycle. To keep your balance, you must keep moving.', '2026-01-04 15:00:00'),
(4, 'Imagination is more important than knowledge.', '2026-01-09 16:00:00'),
(4, 'Strive not to be a success, but rather to be of value.', '2026-01-14 17:00:00'),

(5, 'Take the stones people throw at you, and use them to build a monument.', '2026-01-06 10:30:00'),
(5, 'None can destroy iron, but its own rust can.', '2026-01-15 18:00:00');
