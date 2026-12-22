/*
 * Name: ARUN SHAHRE
 * Roll Number: RU-25-10284
 * Unit Number: Unit 4
 * Question Number: Q4.3
 * Practical Title: Transaction Schedule & Concurrency Control Simulator
 */

-- Problem Schedule (Lost Update):
-- T1: R(A)                  W(A=A-200) COMMIT
-- T2:       R(A) W(A=A+500)            COMMIT
-- Precedence Graph: T1 -> T2 and T2 -> T1 (Cycle => NOT conflict serializable).
-- Fix: Strict 2PL / row-level locking (SELECT ... FOR UPDATE) or SERIALIZABLE isolation.

DROP SCHEMA IF EXISTS u4_q4_3 CASCADE;
CREATE SCHEMA u4_q4_3;
SET search_path TO u4_q4_3;

CREATE TABLE Bank_Account (
    account_id INT PRIMARY KEY,
    holder     VARCHAR(100) NOT NULL,
    balance    NUMERIC(12,2) NOT NULL CHECK (balance >= 0)
);

INSERT INTO Bank_Account VALUES
    (101, 'D. Abhijay', 5000.00),
    (102, 'Ayush Singh', 3000.00);

-- Safe transfer with row locking and COMMIT
BEGIN;
SELECT balance FROM Bank_Account WHERE account_id IN (101, 102) ORDER BY account_id FOR UPDATE;
UPDATE Bank_Account SET balance = balance - 500 WHERE account_id = 101;
UPDATE Bank_Account SET balance = balance + 500 WHERE account_id = 102;
COMMIT;

-- Aborted transaction with ROLLBACK (Atomicity demo)
BEGIN;
UPDATE Bank_Account SET balance = balance - 1000 WHERE account_id = 101;
ROLLBACK;

SELECT * FROM Bank_Account ORDER BY account_id;
