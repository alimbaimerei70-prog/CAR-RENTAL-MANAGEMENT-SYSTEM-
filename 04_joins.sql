-- J01 INNER: rental, customer, vehicle, model (4 tables).
SELECT r.rental_id,u.full_name,c.plate_number,m.model_name FROM rentals r
INNER JOIN customers u USING(customer_id) INNER JOIN cars c USING(car_id)
INNER JOIN car_models m USING(model_id) WHERE r.status='completed' ORDER BY r.rental_id LIMIT 20;
-- J02 LEFT: include cars with no repairs.
SELECT c.car_id,c.plate_number,COUNT(p.repair_id) AS repair_count FROM cars c
LEFT JOIN repairs p USING(car_id) GROUP BY c.car_id,c.plate_number ORDER BY c.car_id;
-- J03 RIGHT: include every branch even if no cars.
SELECT b.branch_id,b.city,COUNT(c.car_id) AS cars FROM cars c
RIGHT JOIN branches b USING(branch_id) GROUP BY b.branch_id,b.city ORDER BY b.branch_id;
-- J04 FULL OUTER: compare rental and payment populations.
SELECT COALESCE(r.rental_id,p.rental_id) AS rental_id,r.status AS rental_status,p.status AS payment_status
FROM rentals r FULL OUTER JOIN payments p USING(rental_id)
WHERE r.rental_id IS NULL OR p.payment_id IS NULL ORDER BY rental_id LIMIT 30;
-- J05: three tables, branch employee assignments.
SELECT b.city,e.full_name,COUNT(re.rental_id) AS assigned_rentals FROM branches b
JOIN employees e USING(branch_id) LEFT JOIN rental_employees re USING(employee_id)
GROUP BY b.city,e.employee_id,e.full_name ORDER BY assigned_rentals DESC LIMIT 20;
-- J06: policy with rental and car.
SELECT i.policy_number,r.rental_id,c.plate_number,i.premium_kzt FROM insurance i
JOIN rentals r USING(rental_id) JOIN cars c ON c.car_id=i.car_id ORDER BY i.insurance_id LIMIT 20;
-- J07: defect and inspector.
SELECT p.repair_id,c.plate_number,e.full_name AS inspector,p.cost_kzt FROM repairs p
JOIN cars c USING(car_id) JOIN employees e ON e.employee_id=p.inspected_by ORDER BY p.repair_id LIMIT 20;
-- J08: category, model, brand and fleet.
SELECT k.category_name,b.brand_name,m.model_name,COUNT(c.car_id) AS fleet_size FROM car_categories k
JOIN car_models m USING(category_id) JOIN car_brands b USING(brand_id)
LEFT JOIN cars c USING(model_id) GROUP BY k.category_name,b.brand_name,m.model_id,m.model_name
ORDER BY fleet_size DESC,m.model_name;
