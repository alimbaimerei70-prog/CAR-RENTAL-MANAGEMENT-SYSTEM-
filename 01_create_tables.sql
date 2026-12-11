-- CASE 09 / PostgreSQL 15+. Run in a new database: CREATE DATABASE car_rental_kz;
-- In psql: \connect car_rental_kz
CREATE TABLE branches (
  branch_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  city varchar(80) NOT NULL,
  branch_name varchar(100) NOT NULL UNIQUE,
  address varchar(180) NOT NULL,
  phone varchar(20) NOT NULL UNIQUE,
  opened_on date NOT NULL,
  is_active boolean NOT NULL DEFAULT true
);
CREATE TABLE customers (
  customer_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  full_name varchar(120) NOT NULL,
  email varchar(160) NOT NULL UNIQUE,
  phone varchar(20) NOT NULL UNIQUE,
  driver_license varchar(30) NOT NULL UNIQUE,
  license_issued_on date NOT NULL,
  registered_on date NOT NULL DEFAULT CURRENT_DATE,
  city varchar(80) NOT NULL,
  is_active boolean NOT NULL DEFAULT true
);
CREATE TABLE car_brands (
  brand_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  brand_name varchar(80) NOT NULL UNIQUE,
  country varchar(80) NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  is_active boolean NOT NULL DEFAULT true
);
CREATE TABLE car_categories (
  category_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  category_name varchar(80) NOT NULL UNIQUE,
  description varchar(200) NOT NULL,
  base_daily_rate_kzt numeric(12,2) NOT NULL CHECK (base_daily_rate_kzt > 0),
  deposit_kzt numeric(12,2) NOT NULL CHECK (deposit_kzt >= 0),
  seats_min smallint NOT NULL CHECK (seats_min BETWEEN 2 AND 12)
);
CREATE TABLE car_models (
  model_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  brand_id integer NOT NULL REFERENCES car_brands(brand_id),
  category_id integer NOT NULL REFERENCES car_categories(category_id),
  model_name varchar(100) NOT NULL,
  transmission varchar(12) NOT NULL CHECK (transmission IN ('automatic','manual')),
  fuel_type varchar(12) NOT NULL CHECK (fuel_type IN ('petrol','diesel','hybrid','electric')),
  seats smallint NOT NULL CHECK (seats BETWEEN 2 AND 12),
  UNIQUE (brand_id, model_name)
);
CREATE TABLE employees (
  employee_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  branch_id integer NOT NULL REFERENCES branches(branch_id),
  full_name varchar(120) NOT NULL,
  role_name varchar(30) NOT NULL CHECK (role_name IN ('manager','agent','mechanic','inspector')),
  email varchar(160) NOT NULL UNIQUE,
  phone varchar(20) NOT NULL UNIQUE,
  hired_on date NOT NULL,
  salary_kzt numeric(12,2) NOT NULL CHECK (salary_kzt > 0),
  is_active boolean NOT NULL DEFAULT true
);
CREATE TABLE cars (
  car_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  model_id integer NOT NULL REFERENCES car_models(model_id),
  branch_id integer NOT NULL REFERENCES branches(branch_id),
  vin char(17) NOT NULL UNIQUE,
  plate_number varchar(20) NOT NULL UNIQUE,
  manufacture_year smallint NOT NULL CHECK (manufacture_year BETWEEN 2015 AND 2035),
  mileage_km integer NOT NULL DEFAULT 0 CHECK (mileage_km >= 0),
  status varchar(16) NOT NULL DEFAULT 'available' CHECK (status IN ('available','rented','service','retired')),
  acquired_on date NOT NULL,
  purchase_price_kzt numeric(14,2) NOT NULL CHECK (purchase_price_kzt > 0)
);
CREATE TABLE rentals (
  rental_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  customer_id integer NOT NULL REFERENCES customers(customer_id),
  car_id integer NOT NULL REFERENCES cars(car_id),
  pickup_branch_id integer NOT NULL REFERENCES branches(branch_id),
  return_branch_id integer NOT NULL REFERENCES branches(branch_id),
  booked_at timestamptz NOT NULL,
  start_at timestamp NOT NULL,
  end_at timestamp NOT NULL,
  actual_return_at timestamp,
  status varchar(12) NOT NULL CHECK (status IN ('booked','active','completed','cancelled')),
  daily_rate_kzt numeric(12,2) NOT NULL CHECK (daily_rate_kzt > 0),
  deposit_kzt numeric(12,2) NOT NULL CHECK (deposit_kzt >= 0),
  CHECK (end_at > start_at),
  CHECK (actual_return_at IS NULL OR actual_return_at >= start_at),
  CHECK ((status = 'completed') = (actual_return_at IS NOT NULL))
);
CREATE TABLE rental_details (
  detail_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  rental_id integer NOT NULL REFERENCES rentals(rental_id) ON DELETE CASCADE,
  charge_type varchar(20) NOT NULL CHECK (charge_type IN ('rental','insurance','delivery','damage','late_fee')),
  description varchar(180) NOT NULL,
  quantity numeric(10,2) NOT NULL CHECK (quantity > 0),
  unit_price_kzt numeric(12,2) NOT NULL CHECK (unit_price_kzt >= 0),
  amount_kzt numeric(14,2) GENERATED ALWAYS AS (quantity * unit_price_kzt) STORED,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (rental_id, charge_type)
);
CREATE TABLE rental_employees (
  rental_id integer NOT NULL REFERENCES rentals(rental_id) ON DELETE CASCADE,
  employee_id integer NOT NULL REFERENCES employees(employee_id),
  assignment_role varchar(16) NOT NULL CHECK (assignment_role IN ('booking','handover','inspection')),
  assigned_at timestamptz NOT NULL DEFAULT now(),
  notes varchar(180) NOT NULL DEFAULT '',
  PRIMARY KEY (rental_id, employee_id, assignment_role)
);
CREATE TABLE payments (
  payment_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  rental_id integer NOT NULL REFERENCES rentals(rental_id),
  paid_at timestamptz NOT NULL,
  amount_kzt numeric(14,2) NOT NULL CHECK (amount_kzt > 0),
  method varchar(16) NOT NULL CHECK (method IN ('card','cash','transfer')),
  status varchar(12) NOT NULL CHECK (status IN ('paid','pending','refunded')),
  transaction_ref varchar(40) NOT NULL UNIQUE,
  currency char(3) NOT NULL DEFAULT 'KZT' CHECK (currency = 'KZT')
);
CREATE TABLE insurance (
  insurance_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  rental_id integer NOT NULL REFERENCES rentals(rental_id),
  car_id integer NOT NULL REFERENCES cars(car_id),
  provider varchar(100) NOT NULL,
  policy_number varchar(50) NOT NULL UNIQUE,
  coverage_start date NOT NULL,
  coverage_end date NOT NULL,
  premium_kzt numeric(12,2) NOT NULL CHECK (premium_kzt >= 0),
  deductible_kzt numeric(12,2) NOT NULL CHECK (deductible_kzt >= 0),
  status varchar(12) NOT NULL CHECK (status IN ('active','expired','cancelled')),
  CHECK (coverage_end >= coverage_start)
);
CREATE TABLE maintenance (
  maintenance_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  car_id integer NOT NULL REFERENCES cars(car_id),
  employee_id integer NOT NULL REFERENCES employees(employee_id),
  service_date date NOT NULL,
  service_type varchar(30) NOT NULL CHECK (service_type IN ('oil','tires','brakes','inspection')),
  mileage_km integer NOT NULL CHECK (mileage_km >= 0),
  cost_kzt numeric(12,2) NOT NULL CHECK (cost_kzt >= 0),
  next_due_date date NOT NULL,
  notes varchar(200) NOT NULL DEFAULT '',
  CHECK (next_due_date > service_date)
);
CREATE TABLE repairs (
  repair_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  car_id integer NOT NULL REFERENCES cars(car_id),
  rental_id integer REFERENCES rentals(rental_id),
  inspected_by integer NOT NULL REFERENCES employees(employee_id),
  reported_on date NOT NULL,
  resolved_on date,
  defect_type varchar(50) NOT NULL,
  severity varchar(10) NOT NULL CHECK (severity IN ('minor','major')),
  cost_kzt numeric(12,2) NOT NULL CHECK (cost_kzt >= 0),
  customer_charge_kzt numeric(12,2) NOT NULL DEFAULT 0 CHECK (customer_charge_kzt >= 0),
  status varchar(12) NOT NULL CHECK (status IN ('open','resolved')),
  CHECK ((status = 'resolved') = (resolved_on IS NOT NULL)),
  CHECK (resolved_on IS NULL OR resolved_on >= reported_on)
);
CREATE TABLE fines (
  fine_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  rental_id integer NOT NULL REFERENCES rentals(rental_id),
  issued_on date NOT NULL,
  reason varchar(100) NOT NULL,
  amount_kzt numeric(12,2) NOT NULL CHECK (amount_kzt > 0),
  status varchar(12) NOT NULL CHECK (status IN ('unpaid','paid','waived')),
  paid_on date,
  CHECK ((status = 'paid') = (paid_on IS NOT NULL))
);
