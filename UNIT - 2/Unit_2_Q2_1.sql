/*
 * Name: ARUN SHAHRE
 * Roll Number: RU-25-10284
 * Unit Number: Unit 2
 * Question Number: Q2.1
 * Practical Title: ER Model for a Campus Placement System
 */

-- ER-to-Relational Mapping:
-- Entities: Department, Student, Company, Job
-- Associative Entity (resolving Student M:N Job): Application
-- Dependent Entity: Interview (1:N from Application)
-- Multivalued Attribute resolved: Student_Skill(student_id, skill)
-- Derived Attribute (computed in view): cgpa_band / interview_count

DROP SCHEMA IF EXISTS u2_q2_1 CASCADE;
CREATE SCHEMA u2_q2_1;
SET search_path TO u2_q2_1;

CREATE TABLE Department (
    dept_id   SERIAL PRIMARY KEY,
    dept_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Student (
    student_id SERIAL PRIMARY KEY,
    roll_no    VARCHAR(20) NOT NULL UNIQUE,
    first_name VARCHAR(50) NOT NULL,
    last_name  VARCHAR(50) NOT NULL,
    dob        DATE NOT NULL,
    cgpa       NUMERIC(3,2) NOT NULL CHECK (cgpa BETWEEN 0.00 AND 10.00),
    dept_id    INT NOT NULL REFERENCES Department(dept_id)
);

-- Multivalued attribute table
CREATE TABLE Student_Skill (
    student_id INT NOT NULL REFERENCES Student(student_id) ON DELETE CASCADE,
    skill      VARCHAR(50) NOT NULL,
    PRIMARY KEY (student_id, skill)
);

CREATE TABLE Company (
    company_id   SERIAL PRIMARY KEY,
    company_name VARCHAR(120) NOT NULL UNIQUE,
    industry     VARCHAR(80)
);

CREATE TABLE Job (
    job_id     SERIAL PRIMARY KEY,
    company_id INT NOT NULL REFERENCES Company(company_id),
    role_title VARCHAR(100) NOT NULL,
    ctc_lpa    NUMERIC(6,2) NOT NULL CHECK (ctc_lpa > 0),
    min_cgpa   NUMERIC(3,2) NOT NULL DEFAULT 6.00
);

-- Associative entity resolving M:N between Student and Job
CREATE TABLE Application (
    application_id SERIAL PRIMARY KEY,
    student_id     INT NOT NULL REFERENCES Student(student_id),
    job_id         INT NOT NULL REFERENCES Job(job_id),
    applied_on     DATE NOT NULL DEFAULT CURRENT_DATE,
    status         VARCHAR(20) NOT NULL DEFAULT 'Applied'
                   CHECK (status IN ('Applied','Shortlisted','Rejected','Selected')),
    UNIQUE (student_id, job_id)
);

CREATE TABLE Interview (
    interview_id   SERIAL PRIMARY KEY,
    application_id INT NOT NULL REFERENCES Application(application_id) ON DELETE CASCADE,
    round_no       SMALLINT NOT NULL CHECK (round_no >= 1),
    scheduled_at   TIMESTAMPTZ NOT NULL,
    result         VARCHAR(20) CHECK (result IN ('Pending','Passed','Failed')),
    UNIQUE (application_id, round_no)
);

INSERT INTO Department (dept_name) VALUES ('CSE (Data Science)');
INSERT INTO Student (roll_no, first_name, last_name, dob, cgpa, dept_id) VALUES
    ('RU-25-10435', 'D.', 'Abhijay', '2008-05-10', 8.75, 1);
INSERT INTO Student_Skill (student_id, skill) VALUES (1, 'Python'), (1, 'SQL');
INSERT INTO Company (company_name, industry) VALUES ('TechNova Labs', 'Software');
INSERT INTO Job (company_id, role_title, ctc_lpa, min_cgpa) VALUES (1, 'Data Analyst Intern', 6.50, 7.00);
INSERT INTO Application (student_id, job_id, status) VALUES (1, 1, 'Shortlisted');
INSERT INTO Interview (application_id, round_no, scheduled_at, result)
VALUES (1, 1, '2026-12-28 14:00:00+05:30', 'Pending');

SELECT s.roll_no, s.first_name || ' ' || s.last_name AS student,
       c.company_name, j.role_title, a.status, i.round_no, i.result
FROM Application a
JOIN Student s   ON a.student_id = s.student_id
JOIN Job j       ON a.job_id = j.job_id
JOIN Company c   ON j.company_id = c.company_id
LEFT JOIN Interview i ON a.application_id = i.application_id;
