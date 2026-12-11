-- BA01: idle time within the observed 2025-01-01 to 2025-07-01 window.
-- Each car's rental intervals do not overlap (03_constraints.sql).
WITH period AS (SELECT TIMESTAMP '2025-01-01' AS from_at,TIMESTAMP '2025-07-01' AS to_at),
occupied AS (
 SELECT r.car_id,SUM(EXTRACT(EPOCH FROM LEAST(r.end_at,w.to_at)-GREATEST(r.start_at,w.from_at))/86400.0) AS booked_days
 FROM rentals r CROSS JOIN period w WHERE r.status<>'cancelled' AND r.start_at<w.to_at AND r.end_at>w.from_at
 GROUP BY r.car_id)
SELECT c.car_id,c.plate_number,ROUND((EXTRACT(EPOCH FROM w.to_at-w.from_at)/86400.0 - COALESCE(o.booked_days,0))::numeric,1) AS idle_days,
 ROUND((COALESCE(o.booked_days,0)/EXTRACT(EPOCH FROM w.to_at-w.from_at)*86400*100)::numeric,1) AS utilization_pct
FROM cars c CROSS JOIN period w LEFT JOIN occupied o USING(car_id) ORDER BY idle_days DESC,c.car_id LIMIT 20;

-- BA02: top models by actually collected rental cash, excluding deposits and pending payments.
SELECT b.brand_name,m.model_name,COUNT(DISTINCT r.rental_id) AS rentals,
 COALESCE(SUM(p.amount_kzt),0) AS collected_kzt
FROM car_models m JOIN car_brands b USING(brand_id) JOIN cars c USING(model_id)
JOIN rentals r USING(car_id) LEFT JOIN payments p ON p.rental_id=r.rental_id AND p.status='paid'
GROUP BY b.brand_name,m.model_id,m.model_name ORDER BY collected_kzt DESC LIMIT 10;

-- BA03: maintenance and repair spending by branch; pre-aggregate to avoid fan-out.
WITH svc AS (SELECT car_id,SUM(cost_kzt) AS service_cost FROM maintenance GROUP BY car_id),
fix AS (SELECT car_id,SUM(cost_kzt) AS repair_cost FROM repairs GROUP BY car_id)
SELECT b.city,COALESCE(SUM(s.service_cost),0) AS maintenance_kzt,
 COALESCE(SUM(f.repair_cost),0) AS repairs_kzt,
 COALESCE(SUM(s.service_cost),0)+COALESCE(SUM(f.repair_cost),0) AS total_kzt
FROM branches b JOIN cars c USING(branch_id) LEFT JOIN svc s USING(car_id) LEFT JOIN fix f USING(car_id)
GROUP BY b.branch_id,b.city ORDER BY total_kzt DESC;

-- BA04: monthly paid revenue in KZT.
SELECT date_trunc('month',paid_at)::date AS month,SUM(amount_kzt) AS collected_kzt
FROM payments WHERE status='paid' GROUP BY 1 ORDER BY 1;
-- BA05: outstanding payment balance.
SELECT COUNT(*) AS pending_payments,COALESCE(SUM(amount_kzt),0) AS pending_kzt FROM payments WHERE status='pending';
-- BA06: damage recovery gap.
SELECT SUM(cost_kzt) AS repair_cost_kzt,SUM(customer_charge_kzt) AS customer_charge_kzt,
 SUM(cost_kzt-customer_charge_kzt) AS unrecovered_kzt FROM repairs;
-- BA07: category utilization by completed rental days.
SELECT k.category_name,COUNT(DISTINCT c.car_id) AS cars,
 SUM(EXTRACT(EPOCH FROM r.end_at-r.start_at)/86400)::numeric(12,1) AS completed_rental_days
FROM car_categories k JOIN car_models m USING(category_id) JOIN cars c USING(model_id)
JOIN rentals r USING(car_id) WHERE r.status='completed' GROUP BY k.category_name ORDER BY completed_rental_days DESC;
-- BA08: cross-branch returns.
SELECT COUNT(*) AS cross_branch_returns FROM rentals WHERE pickup_branch_id<>return_branch_id AND status='completed';
-- BA09: policies among completed rentals (policy registration coverage).
SELECT COUNT(DISTINCT r.rental_id) AS completed_rentals,COUNT(DISTINCT i.rental_id) AS insured_rentals,
 ROUND(COUNT(DISTINCT i.rental_id)*100.0/NULLIF(COUNT(DISTINCT r.rental_id),0),1) AS policy_rate_pct
FROM rentals r LEFT JOIN insurance i USING(rental_id) WHERE r.status='completed';
-- BA10: fines still due.
SELECT COUNT(*) AS unpaid_fines,COALESCE(SUM(amount_kzt),0) AS unpaid_kzt FROM fines WHERE status='unpaid';
