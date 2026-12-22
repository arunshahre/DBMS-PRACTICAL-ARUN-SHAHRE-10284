# DBMS Practical Assignment — ARUN SHAHRE

- **Name:** ARUN SHAHRE
- **Roll Number / ERP:** RU-25-10284
- **Database Platform / Version:** PostgreSQL 16+ (`psql` / PL/pgSQL)
- **Repository:** `DBMS-Practical-ARUN-SHAHRE-RU-25-10284`

## Attempted Practicals (2 per Unit — 10 Total)

| Unit | Attempted Questions | SQL Scripts |
| :--- | :--- | :--- |
| Unit 1 | Q1.1, Q1.2 | `Unit_1/Unit_1_Q1_1.sql`, `Unit_1/Unit_1_Q1_2.sql` |
| Unit 2 | Q2.1, Q2.2 | `Unit_2/Unit_2_Q2_1.sql`, `Unit_2/Unit_2_Q2_2.sql` |
| Unit 3 | Q3.1, Q3.3 | `Unit_3/Unit_3_Q3_1.sql`, `Unit_3/Unit_3_Q3_3.sql` |
| Unit 4 | Q4.2, Q4.3 | `Unit_4/Unit_4_Q4_2.sql`, `Unit_4/Unit_4_Q4_3.sql` |
| Unit 5 | Q5.1, Q5.2 | `Unit_5/Unit_5_Q5_1.sql`, `Unit_5/Unit_5_Q5_2.sql` |

## Execution Instructions

1. Create a database and connect via `psql`:
   ```bash
   createdb dbms_practicals
   psql -d dbms_practicals
   ```
2. Run any script from the repository root:
   ```sql
   \i Unit_3/Unit_3_Q3_1.sql
   ```
3. To save output logs directly into each unit's `outputs/` folder:
   ```bash
   psql -d dbms_practicals -f Unit_3/Unit_3_Q3_1.sql > Unit_3/outputs/q3_1_dml_ddl_output.txt
   ```
4. For **Unit 5 Q5.2**, connect as a PostgreSQL superuser (`postgres`) first so role creation (`CREATE ROLE`) succeeds, then test least-privilege permissions using `SET ROLE`.

