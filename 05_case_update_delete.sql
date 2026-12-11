-- C01: rental duration segment.
SELECT rental_id,CASE WHEN end_at-start_at >= INTERVAL '6 days' THEN 'long'
 WHEN end_at-start_at >= INTERVAL '4 days' THEN 'medium' ELSE 'short' END AS duration_segment
FROM rentals ORDER BY rental_id LIMIT 20;
-- C02: customer value by collected payments.
SELECT u.customer_id,CASE WHEN COALESCE(SUM(p.amount_kzt),0)>=500000 THEN 'VIP'
 WHEN COALESCE(SUM(p.amount_kzt),0)>=100000 THEN 'regular' ELSE 'new' END AS segment
FROM customers u LEFT JOIN rentals r USING(customer_id)
LEFT JOIN payments p ON p.rental_id=r.rental_id AND p.status='paid'
GROUP BY u.customer_id ORDER BY u.customer_id LIMIT 20;
-- C03: maintenance priority.
SELECT car_id,CASE WHEN MAX(next_due_date)<DATE '2025-12-31' THEN 'overdue'
 WHEN MAX(next_due_date)<DATE '2026-03-01' THEN 'due soon' ELSE 'scheduled' END AS service_priority
FROM maintenance GROUP BY car_id ORDER BY car_id LIMIT 20;
-- C04: payment collection state.
SELECT r.rental_id,CASE WHEN COUNT(p.payment_id) FILTER (WHERE p.status='paid')>0 THEN 'collected'
 WHEN COUNT(p.payment_id)>0 THEN 'awaiting payment' ELSE 'unbilled' END AS collection_state
FROM rentals r LEFT JOIN payments p USING(rental_id) GROUP BY r.rental_id ORDER BY r.rental_id LIMIT 20;

-- Safe DML/DDL demonstration on a temporary copy, never on operational rows.
BEGIN;
CREATE TEMP TABLE demo_rental_ops ON COMMIT DROP AS
SELECT rental_id,status,daily_rate_kzt FROM rentals WHERE rental_id<=5;
ALTER TABLE demo_rental_ops ADD COLUMN review_note text DEFAULT '';
ALTER TABLE demo_rental_ops RENAME COLUMN review_note TO audit_note;
UPDATE demo_rental_ops SET status='active',audit_note='Handover confirmed' WHERE rental_id=1;
UPDATE demo_rental_ops SET daily_rate_kzt=daily_rate_kzt*1.05 WHERE rental_id=2;
DELETE FROM demo_rental_ops WHERE rental_id=5;
SELECT * FROM demo_rental_ops ORDER BY rental_id;
DROP TABLE demo_rental_ops;
COMMIT;
