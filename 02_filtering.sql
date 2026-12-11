-- F01: multi-condition filter for available Almaty cars.
SELECT c.car_id,c.plate_number,c.mileage_km FROM cars c JOIN branches b USING(branch_id)
WHERE b.city='Almaty' AND c.status='available' AND c.mileage_km BETWEEN 10000 AND 80000
ORDER BY c.mileage_km LIMIT 10;
-- F02: multi-condition customer screening.
SELECT customer_id,full_name,city FROM customers
WHERE (city IN ('Almaty','Astana') OR city LIKE 'A%') AND is_active
  AND NOT (license_issued_on > DATE '2024-01-01')
ORDER BY customer_id LIMIT 20;
-- F03: date interval.
SELECT rental_id,start_at,end_at,status FROM rentals
WHERE start_at BETWEEN TIMESTAMP '2025-03-01' AND TIMESTAMP '2025-04-30'
ORDER BY start_at LIMIT 20;
-- F04: model text search.
SELECT model_id,model_name FROM car_models WHERE model_name LIKE 'C%' ORDER BY model_id;
-- F05: payment exceptions.
SELECT payment_id,rental_id,amount_kzt FROM payments WHERE status IN ('pending','refunded') ORDER BY amount_kzt DESC LIMIT 20;
-- F06: expensive repairs.
SELECT repair_id,car_id,cost_kzt FROM repairs WHERE cost_kzt >= 40000 AND severity='major' ORDER BY cost_kzt DESC;
-- F07: uncollected fines.
SELECT fine_id,rental_id,amount_kzt FROM fines WHERE status='unpaid' AND paid_on IS NULL ORDER BY issued_on;
-- F08: active policies in a specified interval (historical sample has expired policies).
SELECT insurance_id,policy_number,coverage_end FROM insurance
WHERE status='active' OR coverage_end >= DATE '2025-12-31' ORDER BY coverage_end DESC LIMIT 20;
