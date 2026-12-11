-- B01: fleet inventory.
SELECT car_id,plate_number,status,mileage_km FROM cars ORDER BY car_id LIMIT 20;
-- B02: unique customer cities.
SELECT DISTINCT city FROM customers ORDER BY city;
-- B03: most recent completed rentals.
SELECT rental_id,customer_id,car_id,start_at,end_at FROM rentals
WHERE status='completed' ORDER BY end_at DESC LIMIT 10;
-- B04: payment methods present in the data.
SELECT DISTINCT method FROM payments WHERE status='paid' ORDER BY method;
