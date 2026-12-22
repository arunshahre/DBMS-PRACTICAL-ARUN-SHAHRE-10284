/*
 * Name: ARUN SHAHRE
 * Roll Number: RU-25-10284
 * Unit Number: Unit 3
 * Question Number: Q3.1
 * Practical Title: Academic Records: DDL, DML & Constraints
 */

DROP SCHEMA IF EXISTS u3_q3_1 CASCADE;
CREATE SCHEMA u3_q3_1;
SET search_path TO u3_q3_1;

CREATE TABLE Department (
    dept_id   SERIAL PRIMARY KEY,
    dept_code VARCHAR(10) NOT NULL UNIQUE,
    dept_name VARCHAR(100) NOT NULL
);

CREATE TABLE Faculty (
    faculty_id SERIAL PRIMARY KEY,
    dept_id    INT NOT NULL REFERENCES Department(dept_id) ON DELETE RESTRICT,
    full_name  VARCHAR(100) NOT NULL,
    email      VARCHAR(120) NOT NULL UNIQUE
);

CREATE TABLE Student (
    student_id SERIAL PRIMARY KEY,
    roll_no    VARCHAR(20) NOT NULL UNIQUE,
    dept_id    INT NOT NULL REFERENCES Department(dept_id) ON DELETE RESTRICT,
    full_name  VARCHAR(100) NOT NULL,
    semester   SMALLINT NOT NULL CHECK (semester BETWEEN 1 AND 8)
);

CREATE TABLE Course (
    course_id   SERIAL PRIMARY KEY,
    course_code VARCHAR(15) NOT NULL UNIQUE,
    title       VARCHAR(120) NOT NULL,
    credits     SMALLINT NOT NULL CHECK (credits BETWEEN 1 AND 6),
    faculty_id  INT NOT NULL REFERENCES Faculty(faculty_id) ON DELETE RESTRICT
);

CREATE TABLE Enrollment (
    enrollment_id SERIAL PRIMARY KEY,
    student_id    INT NOT NULL REFERENCES Student(student_id) ON DELETE CASCADE,
    course_id     INT NOT NULL REFERENCES Course(course_id) ON DELETE RESTRICT,
    grade         VARCHAR(2) CHECK (grade IN ('O','A+','A','B+','B','C','P','F')),
    UNIQUE (student_id, course_id)
);

INSERT INTO Department (dept_code, dept_name) VALUES
    ('CSE-DS', 'Computer Science & Engineering (Data Science)'),
    ('ECE',    'Electronics & Communication Engineering'),
    ('MAT',    'Mathematics & Statistics');

INSERT INTO Faculty (dept_id, full_name, email) VALUES
    (1, 'Dr. R. Verma',    'r.verma@univ.edu'),
    (1, 'Prof. S. Nair',   's.nair@univ.edu'),
    (2, 'Dr. A. Kulkarni', 'a.kulkarni@univ.edu'),
    (3, 'Dr. P. Joshi',    'p.joshi@univ.edu');

INSERT INTO Student (roll_no, dept_id, full_name, semester) VALUES
    ('RU-25-10435', 1, 'D. Abhijay',   3),
    ('RU-25-10356', 1, 'Ayush Singh',  3),
    ('RU-25-10332', 1, 'Atul Kumar',   3),
    ('RU-25-11012', 1, 'Prince Gupta', 3),
    ('RU-25-10302', 1, 'Aryan Yadav',  3),
    ('RU-25-10401', 2, 'Neha Sharma',  3),
    ('RU-25-10402', 2, 'Rohan Das',    3),
    ('RU-25-10403', 3, 'Kavita Rao',   3);

INSERT INTO Course (course_code, title, credits, faculty_id) VALUES
    ('CS301', 'Database Management Systems', 4, 1),
    ('CS302', 'Data Structures & Algorithms', 4, 2),
    ('CS303', 'Python Programming', 3, 2),
    ('EC301', 'Signals & Systems', 4, 3),
    ('MA301', 'Probability & Statistics', 4, 4),
    ('MA302', 'Linear Algebra', 3, 4);

INSERT INTO Enrollment (student_id, course_id, grade) VALUES
    (1, 1, 'A+'), (1, 2, 'A'),  (1, 5, 'A+'),
    (2, 1, 'A'),  (2, 3, 'B+'), (3, 1, 'A'),
    (4, 2, 'B+'), (5, 3, 'A'),  (6, 4, 'A'),
    (7, 4, 'B'),  (8, 5, 'O'),  (8, 6, 'A+');

ALTER TABLE Student ADD COLUMN phone VARCHAR(15);
ALTER TABLE Course ALTER COLUMN title TYPE VARCHAR(160);

UPDATE Enrollment SET grade = 'O' WHERE student_id = 1 AND course_id = 1;
DELETE FROM Enrollment WHERE student_id = 7 AND course_id = 4;

SELECT s.roll_no, s.full_name, c.course_code, e.grade
FROM Enrollment e
JOIN Student s ON e.student_id = s.student_id
JOIN Course c  ON e.course_id = c.course_id
ORDER BY s.roll_no, c.course_code;
