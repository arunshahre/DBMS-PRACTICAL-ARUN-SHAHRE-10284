/*
 * Name: ARUN SHAHRE
 * Roll Number: RU-25-10284
 * Unit Number: Unit 1
 * Question Number: Q1.1
 * Practical Title: University Database Blueprint
 */

-- ============================================================
-- 1. Database Users, Responsibilities & Required Data
-- ============================================================
-- - DBA (Database Administrator): Schema management, backups,
--   security, roles, indexing, performance tuning.
-- - Faculty: View enrolled students, manage course details,
--   enter/update grades for assigned courses.
-- - Student: Read-only access to own profile, enrolled courses,
--   timetable, and published grades.
-- - Examination Cell: Manage exam schedules, lock final grades,
--   generate transcripts and result summaries.

-- ============================================================
-- 2. Three-Schema Architecture (ANSI/SPARC)
-- ============================================================
-- [External Level]  -> Student_Portal_View, Faculty_Roster_View, Exam_Cell_View
--         |
-- [Conceptual Level]-> Department, Student, Course, Enrollment (Logical Schema)
--         |
-- [Internal Level]  -> Heap tables, B-Tree indexes, TOAST, WAL, tablespaces

DROP SCHEMA IF EXISTS u1_q1_1 CASCADE;
CREATE SCHEMA u1_q1_1;
SET search_path TO u1_q1_1;

CREATE TABLE Department (
    dept_id   SERIAL PRIMARY KEY,
    dept_code VARCHAR(10) NOT NULL UNIQUE,
    dept_name VARCHAR(100) NOT NULL
);

CREATE TABLE Student (
    student_id SERIAL PRIMARY KEY,
    roll_no    VARCHAR(20) NOT NULL UNIQUE,
    full_name  VARCHAR(100) NOT NULL,
    email      VARCHAR(120) UNIQUE,
    dept_id    INT NOT NULL REFERENCES Department(dept_id)
);

CREATE TABLE Course (
    course_id   SERIAL PRIMARY KEY,
    course_code VARCHAR(15) NOT NULL UNIQUE,
    title       VARCHAR(120) NOT NULL,
    credits     SMALLINT NOT NULL CHECK (credits BETWEEN 1 AND 6),
    dept_id     INT NOT NULL REFERENCES Department(dept_id)
);

CREATE TABLE Enrollment (
    enrollment_id SERIAL PRIMARY KEY,
    student_id    INT NOT NULL REFERENCES Student(student_id),
    course_id     INT NOT NULL REFERENCES Course(course_id),
    semester      VARCHAR(15) NOT NULL,
    grade         VARCHAR(2),
    UNIQUE (student_id, course_id, semester)
);

-- External-level views (Logical Data Independence example)
CREATE VIEW Student_Portal_View AS
SELECT s.roll_no, s.full_name, d.dept_name, c.course_code, c.title, e.semester, e.grade
FROM Student s
JOIN Department d ON s.dept_id = d.dept_id
JOIN Enrollment e ON s.student_id = e.student_id
JOIN Course c ON e.course_id = c.course_id;

-- Sample data
INSERT INTO Department (dept_code, dept_name) VALUES
    ('CSE-DS', 'Computer Science & Engineering (Data Science)'),
    ('ECE',    'Electronics & Communication Engineering');

INSERT INTO Student (roll_no, full_name, email, dept_id) VALUES
    ('RU-25-10435', 'D. Abhijay',  'd.abhijay@univ.edu', 1),
    ('RU-25-10356', 'Ayush Singh', 'ayush.singh@univ.edu', 1);

INSERT INTO Course (course_code, title, credits, dept_id) VALUES
    ('CS301', 'Database Management Systems', 4, 1),
    ('CS302', 'Data Structures & Algorithms', 4, 1);

INSERT INTO Enrollment (student_id, course_id, semester, grade) VALUES
    (1, 1, 'Sem-3', 'A+'),
    (2, 1, 'Sem-3', 'A');

SELECT * FROM Student_Portal_View;

-- Logical Data Independence: Adding Student.phone does not break Student_Portal_View.
-- Physical Data Independence: Creating an index below does not change any SQL query.
CREATE INDEX idx_student_dept ON Student(dept_id);
