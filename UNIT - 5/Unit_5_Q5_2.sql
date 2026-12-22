/*
 * Name: ARUN SHAHRE
 * Roll Number: RU-25-10284
 * Unit Number: Unit 5
 * Question Number: Q5.2
 * Practical Title: Automated Audit Trail Using Triggers
 */

DROP SCHEMA IF EXISTS u5_q5_2 CASCADE;
CREATE SCHEMA u5_q5_2;
SET search_path TO u5_q5_2;

CREATE TABLE Product (
    product_id SERIAL PRIMARY KEY,
    sku        VARCHAR(30) NOT NULL UNIQUE,
    name       VARCHAR(100) NOT NULL,
    price      NUMERIC(10,2) NOT NULL CHECK (price >= 0),
    stock      INT NOT NULL CHECK (stock >= 0)
);

CREATE TABLE Product_Audit (
    audit_id   BIGSERIAL PRIMARY KEY,
    product_id INT,
    operation  VARCHAR(10) NOT NULL CHECK (operation IN ('UPDATE', 'DELETE')),
    old_data   JSONB,
    new_data   JSONB,
    changed_by TEXT NOT NULL DEFAULT current_user,
    changed_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE OR REPLACE FUNCTION fn_product_audit()
RETURNS TRIGGER
LANGUAGE plpgsql AS $$
BEGIN
    IF TG_OP = 'UPDATE' THEN
        IF OLD.price IS DISTINCT FROM NEW.price OR OLD.stock IS DISTINCT FROM NEW.stock THEN
            INSERT INTO Product_Audit (product_id, operation, old_data, new_data)
            VALUES (OLD.product_id, 'UPDATE', to_jsonb(OLD), to_jsonb(NEW));
        END IF;
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO Product_Audit (product_id, operation, old_data, new_data)
        VALUES (OLD.product_id, 'DELETE', to_jsonb(OLD), NULL);
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$;

CREATE TRIGGER trg_product_audit
AFTER UPDATE OR DELETE ON Product
FOR EACH ROW
EXECUTE FUNCTION fn_product_audit();

INSERT INTO Product (sku, name, price, stock) VALUES
    ('KB-01', 'Mechanical Keyboard', 3499.00, 25),
    ('MS-02', 'Wireless Mouse',      1299.00, 40);

UPDATE Product SET price = 3199.00, stock = 20 WHERE sku = 'KB-01';
DELETE FROM Product WHERE sku = 'MS-02';
SELECT * FROM Product_Audit ORDER BY audit_id;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'db_admin_role') THEN
        CREATE ROLE db_admin_role NOLOGIN;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'inventory_manager_role') THEN
        CREATE ROLE inventory_manager_role NOLOGIN;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'read_only_auditor_role') THEN
        CREATE ROLE read_only_auditor_role NOLOGIN;
    END IF;
END $$;

GRANT USAGE ON SCHEMA u5_q5_2 TO db_admin_role, inventory_manager_role, read_only_auditor_role;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA u5_q5_2 TO db_admin_role;
GRANT SELECT, INSERT, UPDATE ON Product TO inventory_manager_role;
GRANT SELECT ON Product_Audit TO read_only_auditor_role;
