/*
 * Name: ARUN SHAHRE
 * Roll Number: RU-25-10284
 * Unit Number: Unit 5
 * Question Number: Q5.1
 * Practical Title: PL/pgSQL Stored Procedure & Function Toolkit
 */

DROP SCHEMA IF EXISTS u5_q5_1 CASCADE;
CREATE SCHEMA u5_q5_1;
SET search_path TO u5_q5_1;

CREATE TABLE Employee (
    emp_id     SERIAL PRIMARY KEY,
    dept_code  VARCHAR(15) NOT NULL,
    full_name  VARCHAR(100) NOT NULL,
    basic_pay  NUMERIC(12,2) NOT NULL CHECK (basic_pay > 0),
    allowances NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (allowances >= 0),
    deductions NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (deductions >= 0)
);

CREATE TABLE Salary_Transaction (
    txn_id     SERIAL PRIMARY KEY,
    emp_id     INT NOT NULL REFERENCES Employee(emp_id),
    pay_month  DATE NOT NULL,
    net_salary NUMERIC(12,2) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (emp_id, pay_month)
);

INSERT INTO Employee (dept_code, full_name, basic_pay, allowances, deductions) VALUES
    ('ENG', 'Aarav Mehta', 50000, 12000, 4500),
    ('ENG', 'Diya Sen',    62000, 15000, 6000),
    ('HR',  'Karan Verma', 40000,  7000, 3000);

CREATE OR REPLACE FUNCTION calc_net_salary(
    p_basic NUMERIC,
    p_allowances NUMERIC,
    p_deductions NUMERIC
) RETURNS NUMERIC
LANGUAGE plpgsql AS $$
BEGIN
    IF p_basic <= 0 OR p_allowances < 0 OR p_deductions < 0 THEN
        RAISE EXCEPTION 'Invalid salary components: basic=%, allow=%, ded=%',
            p_basic, p_allowances, p_deductions;
    END IF;
    RETURN ROUND((p_basic + p_allowances - p_deductions)::NUMERIC, 2);
END;
$$;

CREATE OR REPLACE PROCEDURE process_dept_payroll(
    p_dept_code VARCHAR,
    p_pay_month DATE
)
LANGUAGE plpgsql AS $$
DECLARE
    emp_cur CURSOR FOR
        SELECT emp_id, basic_pay, allowances, deductions
        FROM Employee
        WHERE dept_code = p_dept_code;
    rec RECORD;
    v_net NUMERIC(12,2);
BEGIN
    OPEN emp_cur;
    LOOP
        FETCH emp_cur INTO rec;
        EXIT WHEN NOT FOUND;

        BEGIN
            v_net := calc_net_salary(rec.basic_pay, rec.allowances, rec.deductions);
            IF v_net < 0 THEN
                RAISE EXCEPTION 'Negative net salary for emp_id %', rec.emp_id;
            END IF;

            INSERT INTO Salary_Transaction (emp_id, pay_month, net_salary)
            VALUES (rec.emp_id, p_pay_month, v_net)
            ON CONFLICT (emp_id, pay_month) DO UPDATE
            SET net_salary = EXCLUDED.net_salary, created_at = now();
        EXCEPTION WHEN OTHERS THEN
            RAISE NOTICE 'Skipped emp_id % due to error: %', rec.emp_id, SQLERRM;
        END;
    END LOOP;
    CLOSE emp_cur;
END;
$$;

CALL process_dept_payroll('ENG', DATE '2026-12-01');
SELECT * FROM Salary_Transaction ORDER BY emp_id;
