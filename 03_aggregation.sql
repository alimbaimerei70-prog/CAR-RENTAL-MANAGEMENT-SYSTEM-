-- A01: all five required aggregates in one query.
SELECT COUNT(*) AS rental_count, SUM(daily_rate_kzt) AS rate_sum_kzt,
 ROUND(AVG(daily_rate_kzt),2) AS avg_rate_kzt, MIN(daily_rate_kzt) AS min_rate_kzt,
 MAX(daily_rate_kzt) AS max_rate_kzt FROM rentals WHERE status='completed';
-- A02: monthly completed rental count (GROUP BY + HAVING, with WHERE).
SELECT date_trunc('month',start_at)::date AS month, COUNT(*) AS rentals
FROM rentals WHERE status='completed' GROUP BY 1 HAVING COUNT(*) >= 10 ORDER BY 1;
-- A03: branch inventory (GROUP BY + HAVING, with WHERE).
SELECT branch_id,COUNT(*) AS cars,AVG(mileage_km)::numeric(12,1) AS avg_mileage
FROM cars WHERE status <> 'retired' GROUP BY branch_id HAVING COUNT(*) >= 5 ORDER BY branch_id;
-- A04: collected payments by method (GROUP BY + HAVING, with WHERE).
SELECT method,COUNT(*) AS payments,SUM(amount_kzt) AS collected_kzt
FROM payments WHERE status='paid' GROUP BY method HAVING SUM(amount_kzt)>100000 ORDER BY collected_kzt DESC;
-- A05: maintenance costs by type (GROUP BY + HAVING, with WHERE).
SELECT service_type,COUNT(*) AS services,SUM(cost_kzt) AS cost_kzt
FROM maintenance WHERE service_date >= DATE '2025-01-01' GROUP BY service_type
HAVING COUNT(*) >= 5 ORDER BY cost_kzt DESC;
-- A06: repair severity (GROUP BY + HAVING, with WHERE).
SELECT severity,COUNT(*) AS incidents,ROUND(AVG(cost_kzt),2) AS avg_cost_kzt
FROM repairs WHERE reported_on >= DATE '2025-01-01' GROUP BY severity
HAVING AVG(cost_kzt)>10000 ORDER BY avg_cost_kzt DESC;
-- A07: customer completed rental frequency.
SELECT customer_id,COUNT(*) AS completed_rentals FROM rentals WHERE status='completed'
GROUP BY customer_id HAVING COUNT(*) >= 2 ORDER BY completed_rentals DESC,customer_id LIMIT 20;
