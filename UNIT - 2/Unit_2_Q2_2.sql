/*
 * Name: ARUN SHAHRE
 * Roll Number: RU-25-10284
 * Unit Number: Unit 2
 * Question Number: Q2.2
 * Practical Title: Relational Model, Keys & Integrity Constraints
 */

DROP SCHEMA IF EXISTS u2_q2_2 CASCADE;
CREATE SCHEMA u2_q2_2;
SET search_path TO u2_q2_2;

CREATE TABLE Student (
    student_id SERIAL PRIMARY KEY,       -- PK (Candidate keys: student_id, roll_no, email)
    roll_no    VARCHAR(20) NOT NULL UNIQUE,
    email      VARCHAR(120) NOT NULL UNIQUE,
    full_name  VARCHAR(100) NOT NULL
);

CREATE TABLE Subject (
    subject_id   SERIAL PRIMARY KEY,     -- PK (Candidate keys: subject_id, subject_code)
    subject_code VARCHAR(15) NOT NULL UNIQUE,
    subject_name VARCHAR(100) NOT NULL
);

CREATE TABLE Exam (
    exam_id    SERIAL PRIMARY KEY,
    subject_id INT NOT NULL REFERENCES Subject(subject_id),
    exam_date  DATE NOT NULL,
    max_marks  INT NOT NULL CHECK (max_marks > 0)
);

CREATE TABLE Question (
    question_id SERIAL PRIMARY KEY,
    exam_id     INT NOT NULL REFERENCES Exam(exam_id) ON DELETE CASCADE,
    q_text      TEXT NOT NULL,
    marks       INT NOT NULL CHECK (marks > 0)
);

CREATE TABLE Student_Response (
    student_id  INT NOT NULL REFERENCES Student(student_id),
    question_id INT NOT NULL REFERENCES Question(question_id),
    answer_text TEXT NOT NULL,
    score       INT NOT NULL CHECK (score >= 0),
    PRIMARY KEY (student_id, question_id)  -- Composite PK
);

INSERT INTO Student (roll_no, email, full_name) VALUES
    ('RU-25-10435', 'd.abhijay@univ.edu', 'D. Abhijay');
INSERT INTO Subject (subject_code, subject_name) VALUES
    ('CS301', 'Database Management Systems');
INSERT INTO Exam (subject_id, exam_date, max_marks) VALUES
    (1, '2026-12-22', 100);
INSERT INTO Question (exam_id, q_text, marks) VALUES
    (1, 'Explain BCNF with an example.', 10);
INSERT INTO Student_Response (student_id, question_id, answer_text, score) VALUES
    (1, 1, 'Every determinant must be a superkey.', 9);

-- Invalid cases demonstrating integrity constraints (uncomment to test):
-- Case 1 (Referential integrity violation - non-existent student_id 99):
-- INSERT INTO Student_Response VALUES (99, 1, 'Invalid student', 5);
-- Case 2 (Domain integrity violation - negative score):
-- UPDATE Student_Response SET score = -2 WHERE student_id = 1 AND question_id = 1;
-- Case 3 (Entity integrity violation - NULL primary key component):
-- INSERT INTO Student_Response VALUES (NULL, 1, 'Null PK', 5);
