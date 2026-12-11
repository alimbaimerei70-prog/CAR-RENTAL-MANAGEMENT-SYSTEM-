-- Deterministic Kazakhstan demo dataset. Run after 01_create_tables.sql.
-- Explicit IDs are intentionally omitted: a fresh database starts identity values at 1.
INSERT INTO branches (city,branch_name,address,phone,opened_on)
SELECT city, city || ' Central', 'Abylai Khan St ' || n, '+7700100' || lpad(n::text,4,'0'), DATE '2022-01-01' + n::integer
FROM unnest(ARRAY['Almaty','Astana','Shymkent','Karaganda','Aktobe','Atyrau','Taraz','Pavlodar','Kostanay','Kyzylorda','Oskemen','Aktau']) WITH ORDINALITY AS t(city,n);

INSERT INTO car_brands (brand_name,country)
SELECT brand,country FROM (VALUES
 ('Toyota','Japan'),('Hyundai','South Korea'),('Kia','South Korea'),('Chevrolet','United States'),
 ('Volkswagen','Germany'),('Nissan','Japan'),('Renault','France'),('Skoda','Czechia'),
 ('BMW','Germany'),('Mercedes-Benz','Germany'),('Lexus','Japan'),('Changan','China')) AS v(brand,country);

INSERT INTO car_categories (category_name,description,base_daily_rate_kzt,deposit_kzt,seats_min)
SELECT name, name || ' rental class', 14000 + n*4000, 30000 + n*15000, CASE WHEN n=8 THEN 7 ELSE 4 END
FROM unnest(ARRAY['Economy','Compact','Standard','Business','Premium','SUV','Crossover','Minivan','Electric','Luxury']) WITH ORDINALITY AS t(name,n);

INSERT INTO car_models (brand_id,category_id,model_name,transmission,fuel_type,seats)
SELECT brand_id,category_id,model_name,'automatic',fuel_type,seats FROM (VALUES
 (1,2,'Corolla','petrol',5),(1,3,'Camry','petrol',5),(1,6,'RAV4','hybrid',5),
 (2,1,'Accent','petrol',5),(2,2,'Elantra','petrol',5),(2,7,'Tucson','petrol',5),
 (3,1,'Rio','petrol',5),(3,3,'Cerato','petrol',5),(3,6,'Sportage','petrol',5),
 (4,1,'Cobalt','petrol',5),(4,2,'Onix','petrol',5),(4,7,'Tracker','petrol',5),
 (5,1,'Polo','petrol',5),(5,3,'Jetta','petrol',5),(5,6,'Tiguan','petrol',5),
 (6,1,'Almera','petrol',5),(6,7,'Qashqai','petrol',5),(6,6,'X-Trail','petrol',5),
 (7,1,'Logan','petrol',5),(7,6,'Duster','petrol',5),(7,7,'Arkana','petrol',5),
 (8,2,'Rapid','petrol',5),(8,3,'Octavia','petrol',5),(8,8,'Kodiaq','petrol',7),
 (9,4,'320i','petrol',5),(9,5,'X3','petrol',5),
 (10,4,'C200','petrol',5),(10,5,'GLC','petrol',5),
 (11,5,'ES250','hybrid',5),(12,7,'CS35','petrol',5)
) AS v(brand_id,category_id,model_name,fuel_type,seats);

INSERT INTO customers (full_name,email,phone,driver_license,license_issued_on,registered_on,city)
SELECT (ARRAY['Aigerim','Dias','Merei','Aruzhan','Nursultan','Dana','Alikhan','Madina','Erlan','Asel'])[((g-1)%10)+1]
 || ' ' || (ARRAY['Sadykov','Bekov','Tulegenov','Ibrayeva','Nurpeisov','Akhmetov','Omarov','Kassenova','Zhaksylykov','Iskakova'])[((g-1)/10%10)+1]
 || ' ' || g, 'customer' || g || '@example.kz',
 '+7700200' || lpad(g::text,4,'0'), 'KZ-DL-' || lpad(g::text,6,'0'),
 DATE '2018-01-01' + (g%1700), DATE '2023-01-01' + (g%500),
 (ARRAY['Almaty','Astana','Shymkent','Karaganda','Aktobe','Atyrau','Taraz','Pavlodar','Kostanay','Kyzylorda','Oskemen','Aktau'])[((g-1)%12)+1]
FROM generate_series(1,180) AS g;

INSERT INTO employees (branch_id,full_name,role_name,email,phone,hired_on,salary_kzt)
SELECT ((g-1)/4)+1, 'Employee ' || lpad(g::text,2,'0'),
 (ARRAY['manager','agent','mechanic','inspector'])[((g-1)%4)+1],
 'employee' || g || '@rental.kz', '+7700300' || lpad(g::text,4,'0'),
 DATE '2022-01-01' + (g*8), 180000 + ((g-1)%4)*40000
FROM generate_series(1,48) AS g;

INSERT INTO cars (model_id,branch_id,vin,plate_number,manufacture_year,mileage_km,status,acquired_on,purchase_price_kzt)
SELECT ((g-1)%30)+1, ((g-1)%12)+1, 'KZCAR' || lpad(g::text,12,'0'),
 lpad(g::text,3,'0') || 'ABC' || lpad(((g-1)%12+1)::text,2,'0'),
 2020 + (g%6), 10000 + g*850, 'available', DATE '2023-01-01' + (g%500),
 5000000 + g*90000
FROM generate_series(1,72) AS g;

INSERT INTO rentals (customer_id,car_id,pickup_branch_id,return_branch_id,booked_at,start_at,end_at,actual_return_at,status,daily_rate_kzt,deposit_kzt)
SELECT ((g-1)%180)+1, ((g-1)%72)+1, ((g-1)%12)+1,
 CASE WHEN g%10=0 THEN (g%12)+1 ELSE ((g-1)%12)+1 END,
 (TIMESTAMP '2025-01-01 09:00' + ((g-1)/72)*INTERVAL '20 days' + ((g-1)%4)*INTERVAL '1 day' - INTERVAL '2 days') AT TIME ZONE 'Asia/Almaty',
 TIMESTAMP '2025-01-01 09:00' + ((g-1)/72)*INTERVAL '20 days' + ((g-1)%4)*INTERVAL '1 day',
 TIMESTAMP '2025-01-01 09:00' + ((g-1)/72)*INTERVAL '20 days' + ((g-1)%4)*INTERVAL '1 day' + (3+g%5)*INTERVAL '1 day',
 CASE WHEN g<=520 THEN TIMESTAMP '2025-01-01 09:00' + ((g-1)/72)*INTERVAL '20 days' + ((g-1)%4)*INTERVAL '1 day' + (3+g%5)*INTERVAL '1 day' ELSE NULL END,
 CASE WHEN g<=520 THEN 'completed' WHEN g<=580 THEN 'booked' ELSE 'cancelled' END,
 18000 + (((g-1)%72+1)%10)*3000, 45000 + (((g-1)%72+1)%10)*12000
FROM generate_series(1,600) AS g;

INSERT INTO rental_details (rental_id,charge_type,description,quantity,unit_price_kzt)
SELECT rental_id,'rental','Daily rental, KZT',EXTRACT(DAY FROM end_at-start_at),daily_rate_kzt FROM rentals;
INSERT INTO rental_details (rental_id,charge_type,description,quantity,unit_price_kzt)
SELECT rental_id,CASE WHEN rental_id<=120 THEN 'insurance' ELSE 'delivery' END,
 CASE WHEN rental_id<=120 THEN 'Optional coverage' ELSE 'Pickup service' END,
 1,CASE WHEN rental_id<=120 THEN 3500 ELSE 2500 END FROM rentals;

INSERT INTO rental_employees (rental_id,employee_id,assignment_role,assigned_at)
SELECT rental_id,(pickup_branch_id-1)*4+2,'booking',booked_at FROM rentals;
INSERT INTO rental_employees (rental_id,employee_id,assignment_role,assigned_at)
SELECT rental_id,(pickup_branch_id-1)*4+4,'inspection',actual_return_at AT TIME ZONE 'Asia/Almaty'
FROM rentals WHERE rental_id<=120;

INSERT INTO payments (rental_id,paid_at,amount_kzt,method,status,transaction_ref)
SELECT r.rental_id, r.end_at AT TIME ZONE 'Asia/Almaty', SUM(d.amount_kzt),
 (ARRAY['card','cash','transfer'])[((r.rental_id-1)%3)+1],
 CASE WHEN r.rental_id<=480 THEN 'paid' ELSE 'pending' END,
 'TXN-KZ-' || lpad(r.rental_id::text,6,'0')
FROM rentals r JOIN rental_details d USING (rental_id)
WHERE r.rental_id<=500 GROUP BY r.rental_id,r.end_at;

INSERT INTO insurance (rental_id,car_id,provider,policy_number,coverage_start,coverage_end,premium_kzt,deductible_kzt,status)
SELECT rental_id,car_id,CASE WHEN rental_id%2=0 THEN 'Halyk Insurance' ELSE 'Eurasia Insurance' END,
 'POL-KZ-' || lpad(rental_id::text,6,'0'), start_at::date,end_at::date,3500,50000,'expired'
FROM rentals WHERE rental_id<=120;

INSERT INTO maintenance (car_id,employee_id,service_date,service_type,mileage_km,cost_kzt,next_due_date,notes)
SELECT ((g-1)%72)+1, ((g-1)%12)*4+3, DATE '2025-01-01' + g,
 (ARRAY['oil','tires','brakes','inspection'])[((g-1)%4)+1], 10000+g*900,
 9000+(g%4)*6000, DATE '2025-01-01' + g + 180, 'Scheduled service'
FROM generate_series(1,90) AS g;

INSERT INTO repairs (car_id,rental_id,inspected_by,reported_on,resolved_on,defect_type,severity,cost_kzt,customer_charge_kzt,status)
SELECT r.car_id,r.rental_id,((r.pickup_branch_id-1)*4)+4,r.end_at::date,
 CASE WHEN r.rental_id<=60 THEN r.end_at::date+2 ELSE NULL END,
 CASE WHEN r.rental_id%2=0 THEN 'Body scratch' ELSE 'Tire damage' END,
 CASE WHEN r.rental_id%7=0 THEN 'major' ELSE 'minor' END,
 12000+(r.rental_id%7)*7000, CASE WHEN r.rental_id%3=0 THEN 10000 ELSE 0 END,
 CASE WHEN r.rental_id<=60 THEN 'resolved' ELSE 'open' END
FROM rentals r WHERE r.rental_id<=70;

INSERT INTO fines (rental_id,issued_on,reason,amount_kzt,status,paid_on)
SELECT rental_id,end_at::date+1,CASE WHEN rental_id%2=0 THEN 'Late return' ELSE 'Traffic violation' END,
 5000+(rental_id%5)*2500,CASE WHEN rental_id<=30 THEN 'paid' ELSE 'unpaid' END,
 CASE WHEN rental_id<=30 THEN end_at::date+3 ELSE NULL END
FROM rentals WHERE rental_id<=45;
