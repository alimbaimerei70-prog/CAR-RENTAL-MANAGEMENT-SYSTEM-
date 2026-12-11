-- Run after the seed. These constraints also validate the inserted relationships.
CREATE EXTENSION IF NOT EXISTS btree_gist;
ALTER TABLE rentals ADD CONSTRAINT rentals_id_car_unique UNIQUE (rental_id, car_id);
ALTER TABLE insurance ADD CONSTRAINT insurance_rental_car_fk
  FOREIGN KEY (rental_id, car_id) REFERENCES rentals(rental_id, car_id);
ALTER TABLE repairs ADD CONSTRAINT repairs_customer_charge_limit
  CHECK (customer_charge_kzt <= cost_kzt);
ALTER TABLE rentals ADD CONSTRAINT rentals_no_car_overlap
  EXCLUDE USING gist (car_id WITH =, tsrange(start_at,end_at,'[)') WITH &&)
  WHERE (status <> 'cancelled');
CREATE INDEX rentals_customer_start_idx ON rentals (customer_id,start_at DESC);
CREATE INDEX rentals_car_start_idx ON rentals (car_id,start_at DESC);
CREATE INDEX payments_paid_at_idx ON payments (paid_at) WHERE status='paid';
CREATE INDEX maintenance_car_date_idx ON maintenance (car_id,service_date DESC);
CREATE INDEX repairs_car_date_idx ON repairs (car_id,reported_on DESC);
