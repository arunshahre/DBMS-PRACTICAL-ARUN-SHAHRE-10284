/*
 * Name: ARUN SHAHRE
 * Roll Number: RU-25-10284
 * Unit Number: Unit 1
 * Question Number: Q1.2
 * Practical Title: Relational Database Design for a Clinic
 */

DROP SCHEMA IF EXISTS u1_q1_2 CASCADE;
CREATE SCHEMA u1_q1_2;
SET search_path TO u1_q1_2;

-- Schema definitions (Database Schema = blueprint/structure)
CREATE TABLE Patient (
    patient_id SERIAL PRIMARY KEY,
    full_name  VARCHAR(100) NOT NULL,
    dob        DATE NOT NULL,
    phone      VARCHAR(15) NOT NULL UNIQUE
);

CREATE TABLE Doctor (
    doctor_id      SERIAL PRIMARY KEY,
    full_name      VARCHAR(100) NOT NULL,
    specialization VARCHAR(80) NOT NULL,
    phone          VARCHAR(15) UNIQUE
);

CREATE TABLE Appointment (
    appointment_id SERIAL PRIMARY KEY,
    patient_id     INT NOT NULL REFERENCES Patient(patient_id),
    doctor_id      INT NOT NULL REFERENCES Doctor(doctor_id),
    appt_time      TIMESTAMPTZ NOT NULL,
    status         VARCHAR(20) NOT NULL DEFAULT 'Scheduled'
                   CHECK (status IN ('Scheduled', 'Completed', 'Cancelled'))
);

CREATE TABLE Prescription (
    prescription_id SERIAL PRIMARY KEY,
    appointment_id  INT NOT NULL UNIQUE REFERENCES Appointment(appointment_id),
    medication      TEXT NOT NULL,
    dosage          TEXT NOT NULL,
    notes           TEXT
);

CREATE TABLE Billing (
    bill_id        SERIAL PRIMARY KEY,
    appointment_id INT NOT NULL UNIQUE REFERENCES Appointment(appointment_id),
    amount         NUMERIC(10,2) NOT NULL CHECK (amount >= 0),
    payment_status VARCHAR(15) NOT NULL DEFAULT 'Pending'
                   CHECK (payment_status IN ('Pending', 'Paid', 'Waived'))
);

-- Sample records (Database Instance = snapshot of data at a point in time)
INSERT INTO Patient (full_name, dob, phone) VALUES
    ('Ravi Kumar',   '1998-04-12', '9876543210'),
    ('Meera Sharma', '2001-09-25', '9876543211');

INSERT INTO Doctor (full_name, specialization, phone) VALUES
    ('Dr. Ananya Rao', 'General Medicine', '9123456780'),
    ('Dr. Vikram Sen', 'Cardiology',       '9123456781');

INSERT INTO Appointment (patient_id, doctor_id, appt_time, status) VALUES
    (1, 1, '2026-12-20 10:00:00+05:30', 'Completed'),
    (2, 2, '2026-12-21 11:30:00+05:30', 'Scheduled');

INSERT INTO Prescription (appointment_id, medication, dosage, notes) VALUES
    (1, 'Paracetamol 500mg', '1 tablet twice daily for 3 days', 'After meals');

INSERT INTO Billing (appointment_id, amount, payment_status) VALUES
    (1, 500.00, 'Paid'),
    (2, 800.00, 'Pending');

SELECT a.appointment_id, p.full_name AS patient, d.full_name AS doctor,
       a.status, b.amount, b.payment_status
FROM Appointment a
JOIN Patient p ON a.patient_id = p.patient_id
JOIN Doctor d  ON a.doctor_id = d.doctor_id
JOIN Billing b ON a.appointment_id = b.appointment_id;
