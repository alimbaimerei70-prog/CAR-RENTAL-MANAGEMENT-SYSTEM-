# Validation log

Executed on PGlite 0.6.3 (PostgreSQL WASM) against a fresh in-memory database.

| Step | Result |
|---|---|
| `01_create_tables.sql` | PASS |
| `02_insert_data.sql` | PASS |
| `03_constraints.sql` (without `btree_gist` and exclusion constraint) | PASS |
| `01_basic_queries.sql` | PASS — 4 statements |
| `02_filtering.sql` | PASS — 8 statements |
| `03_aggregation.sql` | PASS — 7 statements |
| `04_joins.sql` | PASS — 8 statements |
| `05_case_update_delete.sql` | PASS — 14 statements |
| `06_business_analysis.sql` | PASS — 10 statements |

Counts: customers 180; rentals 600; rental_details 1200; payments 500; insurance 120; maintenance 90; repairs 70; fines 45. A self-join of non-cancelled rental intervals found **0 overlaps**. Collected revenue: **76,674,000 KZT**.

PGlite does not provide `btree_gist`, so it cannot execute `rentals_no_car_overlap`. The unchanged source `03_constraints.sql` must be run on server PostgreSQL 15+ to verify this final constraint. The collected PDF and JSON show actual PGlite query outputs; they are not a server PostgreSQL execution log.
