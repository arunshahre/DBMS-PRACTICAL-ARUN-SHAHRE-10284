/*
 * Name: ARUN SHAHRE
 * Roll Number: RU-25-10284
 * Unit Number: Unit 3
 * Question Number: Q3.3
 * Practical Title: Views, Indexing, Set Operators & Transaction Control
 */

DROP SCHEMA IF EXISTS u3_q3_3 CASCADE;
CREATE SCHEMA u3_q3_3;
SET search_path TO u3_q3_3;

CREATE TABLE Member (
    member_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email     VARCHAR(120) UNIQUE NOT NULL
);

CREATE TABLE Book (
    book_id   SERIAL PRIMARY KEY,
    title     VARCHAR(150) NOT NULL,
    author    VARCHAR(100) NOT NULL,
    available BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE Issue_Record (
    issue_id   SERIAL PRIMARY KEY,
    book_id    INT NOT NULL REFERENCES Book(book_id),
    member_id  INT NOT NULL REFERENCES Member(member_id),
    issue_date DATE NOT NULL DEFAULT CURRENT_DATE,
    due_date   DATE NOT NULL,
    returned   BOOLEAN NOT NULL DEFAULT FALSE
);

INSERT INTO Member (full_name, email) VALUES
    ('D. Abhijay', 'd.abhijay@univ.edu'),
    ('Ayush Singh', 'ayush.singh@univ.edu');

INSERT INTO Book (title, author, available) VALUES
    ('Database System Concepts', 'Silberschatz', FALSE),
    ('Introduction to Algorithms', 'CLRS', TRUE),
    ('Python Crash Course', 'Eric Matthes', FALSE);

INSERT INTO Issue_Record (book_id, member_id, issue_date, due_date, returned) VALUES
    (1, 1, '2026-12-01', '2026-12-15', FALSE),
    (3, 2, '2026-12-05', '2026-12-19', FALSE);

-- 1. View of currently issued books
CREATE VIEW vw_issued_books AS
SELECT i.issue_id, b.title, m.full_name AS member_name, i.issue_date, i.due_date
FROM Issue_Record i
JOIN Book b ON i.book_id = b.book_id
JOIN Member m ON i.member_id = m.member_id
WHERE i.returned = FALSE;

SELECT * FROM vw_issued_books;

-- 2. Indexing & EXPLAIN comparison
EXPLAIN SELECT * FROM Book WHERE title = 'Introduction to Algorithms';
CREATE INDEX idx_book_title ON Book(title);
CREATE INDEX idx_issue_member ON Issue_Record(member_id);
EXPLAIN SELECT * FROM Book WHERE title = 'Introduction to Algorithms';

-- 3. Set Operators: UNION, INTERSECT, EXCEPT
SELECT member_id FROM Member
UNION
SELECT member_id FROM Issue_Record;

SELECT member_id FROM Member
INTERSECT
SELECT member_id FROM Issue_Record;

SELECT book_id FROM Book
EXCEPT
SELECT book_id FROM Issue_Record;

-- 4. Transaction Control (COMMIT & ROLLBACK)
BEGIN;
UPDATE Book SET available = FALSE WHERE book_id = 2;
INSERT INTO Issue_Record (book_id, member_id, issue_date, due_date)
VALUES (2, 1, CURRENT_DATE, CURRENT_DATE + 14);
COMMIT;

BEGIN;
UPDATE Book SET available = TRUE WHERE book_id = 2;
ROLLBACK; -- Cancelled update
