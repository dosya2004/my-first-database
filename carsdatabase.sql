DROP TABLE IF EXISTS service_history CASCADE;
DROP TABLE IF EXISTS sales_transaction CASCADE;
DROP TABLE IF EXISTS payment CASCADE;
DROP TABLE IF EXISTS car CASCADE;
DROP TABLE IF EXISTS employee CASCADE;
DROP TABLE IF EXISTS customer CASCADE;
DROP TABLE IF EXISTS supplier CASCADE;
DROP TABLE IF EXISTS car_model CASCADE;
DROP TABLE IF EXISTS brand CASCADE;
DROP TABLE IF EXISTS department CASCADE;
DROP TABLE IF EXISTS service_type CASCADE;


CREATE TYPE condition_type AS ENUM ('New', 'Used', 'Certified Pre-owned', 'Demo');
CREATE TYPE availability_status_type AS ENUM ('Available', 'Reserved', 'Sold', 'In Service', 'Delivery Pending');
CREATE TYPE payment_method_type AS ENUM ('Credit Card', 'Debit Card', 'Bank Transfer', 'Cash', 'Financing', 'Lease');
CREATE TYPE payment_status_type AS ENUM ('Pending', 'Completed', 'Failed', 'Refunded', 'Partially Paid');
CREATE TYPE role_type AS ENUM ('Sales', 'Technician', 'Manager', 'Administrator', 'Customer Service', 'Finance');


CREATE TABLE department (
    department_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE brand (
    brand_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    country VARCHAR(100),
    founded_year INTEGER,
    website VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE car_model (
    model_id SERIAL PRIMARY KEY,
    brand_id INTEGER NOT NULL REFERENCES brand(brand_id),
    name VARCHAR(100) NOT NULL,
    vehicle_type VARCHAR(50),
    production_years VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(brand_id, name)
);

CREATE TABLE service_type (
    service_type_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    average_duration INTERVAL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE supplier (
    supplier_id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    contact_person VARCHAR(255) NOT NULL,
    phone_number VARCHAR(50) NOT NULL,
    email VARCHAR(255) NOT NULL,
    address TEXT,
    tax_id VARCHAR(100),
    rating NUMERIC(3,2) CHECK (rating BETWEEN 0 AND 5),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT unique_supplier_email UNIQUE (email),
    CONSTRAINT valid_supplier_phone CHECK (phone_number ~ '^[0-9()+-\s]{10,20}$'),
    CONSTRAINT valid_supplier_email CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')
);

CREATE TABLE customer (
    customer_id SERIAL PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    phone_number VARCHAR(50) NOT NULL,
    email VARCHAR(255) NOT NULL,
    address TEXT,
    date_of_birth DATE,
    driver_license_number VARCHAR(100),
    credit_score INTEGER CHECK (credit_score BETWEEN 300 AND 850),
    loyalty_points INTEGER DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT unique_customer_email UNIQUE (email),
    CONSTRAINT unique_customer_phone UNIQUE (phone_number),
    CONSTRAINT valid_customer_email CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'),
    CONSTRAINT valid_customer_phone CHECK (phone_number ~ '^[0-9()+-\s]{10,20}$')
);

CREATE TABLE employee (
    employee_id SERIAL PRIMARY KEY,
    department_id INTEGER REFERENCES department(department_id),
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    role role_type NOT NULL,
    phone_number VARCHAR(50) NOT NULL,
    email VARCHAR(255) NOT NULL,
    position VARCHAR(100) NOT NULL,
    salary NUMERIC(10,2) CHECK (salary >= 0),
    hire_date DATE NOT NULL,
    termination_date DATE NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT unique_employee_email UNIQUE (email),
    CONSTRAINT valid_employee_email CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'),
    CONSTRAINT valid_hire_date CHECK (hire_date <= CURRENT_DATE),
    CONSTRAINT valid_termination_date CHECK (termination_date IS NULL OR termination_date >= hire_date)
);

CREATE TABLE car (
    car_id SERIAL PRIMARY KEY,
    model_id INTEGER NOT NULL REFERENCES car_model(model_id),
    employee_id INTEGER NOT NULL REFERENCES employee(employee_id),
    supplier_id INTEGER NOT NULL REFERENCES supplier(supplier_id),
    vin VARCHAR(17) NOT NULL UNIQUE CHECK (LENGTH(vin) = 17),
    year_of_manufacture INTEGER NOT NULL CHECK (year_of_manufacture >= 1900 AND year_of_manufacture <= EXTRACT(YEAR FROM CURRENT_DATE) + 1),
    color VARCHAR(100),
    condition condition_type NOT NULL,
    kilometrage INTEGER NOT NULL CHECK (kilometrage >= 0),
    price NUMERIC(12,2) NOT NULL CHECK (price >= 0),
    availability_status availability_status_type NOT NULL DEFAULT 'Available',
    purchase_cost NUMERIC(12,2) CHECK (purchase_cost >= 0),
    acquisition_date DATE NOT NULL,
    sale_date DATE NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT valid_sale_date CHECK (
        (availability_status != 'Sold' AND sale_date IS NULL) OR 
        (availability_status = 'Sold' AND sale_date IS NOT NULL AND sale_date >= acquisition_date)
    ),
    CONSTRAINT valid_vin CHECK (vin ~ '^[A-HJ-NPR-Z0-9]{17}$')
);

CREATE TABLE payment (
    payment_id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customer(customer_id),
    payment_date TIMESTAMP NOT NULL,
    amount NUMERIC(12,2) NOT NULL CHECK (amount > 0),
    payment_method payment_method_type NOT NULL,
    payment_status payment_status_type NOT NULL DEFAULT 'Pending',
    transaction_id VARCHAR(255),
    currency VARCHAR(3) DEFAULT 'USD',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT valid_payment_date CHECK (payment_date <= CURRENT_TIMESTAMP)
);

CREATE TABLE sales_transaction (
    transaction_id SERIAL PRIMARY KEY,
    employee_id INTEGER NOT NULL REFERENCES employee(employee_id),
    customer_id INTEGER NOT NULL REFERENCES customer(customer_id),
    payment_id INTEGER NOT NULL REFERENCES payment(payment_id),
    car_id INTEGER NOT NULL REFERENCES car(car_id),
    sale_date TIMESTAMP NOT NULL,
    final_price_paid NUMERIC(12,2) NOT NULL CHECK (final_price_paid >= 0),
    discount_amount NUMERIC(10,2) DEFAULT 0 CHECK (discount_amount >= 0),
    tax_amount NUMERIC(10,2) CHECK (tax_amount >= 0),
    warranty_months INTEGER CHECK (warranty_months >= 0),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT valid_sale_date CHECK (sale_date <= CURRENT_TIMESTAMP),
    CONSTRAINT unique_car_sale UNIQUE (car_id) -- Одна машина - одна продажа
);

CREATE TABLE service_history (
    service_id SERIAL PRIMARY KEY,
    employee_id INTEGER NOT NULL REFERENCES employee(employee_id),
    car_id INTEGER NOT NULL REFERENCES car(car_id),
    service_type_id INTEGER REFERENCES service_type(service_type_id),
    service_date TIMESTAMP NOT NULL,
    service_cost NUMERIC(10,2) NOT NULL CHECK (service_cost >= 0),
    service_description TEXT NOT NULL,
    parts_cost NUMERIC(10,2) CHECK (parts_cost >= 0),
    labor_hours NUMERIC(4,1) CHECK (labor_hours >= 0),
    warranty_work BOOLEAN DEFAULT FALSE,
    next_service_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT valid_service_date CHECK (service_date <= CURRENT_TIMESTAMP)
);


CREATE TABLE customer_preferences (
    preference_id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customer(customer_id),
    preferred_brand_id INTEGER REFERENCES brand(brand_id),
    preferred_model_type VARCHAR(100),
    budget_min NUMERIC(10,2),
    budget_max NUMERIC(10,2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(customer_id, preferred_brand_id)
);

CREATE TABLE employee_certifications (
    certification_id SERIAL PRIMARY KEY,
    employee_id INTEGER NOT NULL REFERENCES employee(employee_id),
    certification_name VARCHAR(255) NOT NULL,
    issuing_organization VARCHAR(255),
    issue_date DATE,
    expiration_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


CREATE INDEX idx_car_availability ON car(availability_status);
CREATE INDEX idx_car_brand_model ON car(model_id);
CREATE INDEX idx_customer_email ON customer(email);
CREATE INDEX idx_employee_department ON employee(department_id);
CREATE INDEX idx_sales_date ON sales_transaction(sale_date);
CREATE INDEX idx_payment_customer ON payment(customer_id);
CREATE INDEX idx_service_car ON service_history(car_id);
CREATE INDEX idx_service_date ON service_history(service_date);
CREATE INDEX idx_car_vin ON car(vin);
CREATE INDEX idx_employee_active ON employee(is_active) WHERE is_active = true;


CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';


CREATE TRIGGER update_supplier_updated_at BEFORE UPDATE ON supplier FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_customer_updated_at BEFORE UPDATE ON customer FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_employee_updated_at BEFORE UPDATE ON employee FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_car_updated_at BEFORE UPDATE ON car FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_payment_updated_at BEFORE UPDATE ON payment FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_sales_updated_at BEFORE UPDATE ON sales_transaction FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_service_updated_at BEFORE UPDATE ON service_history FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();


INSERT INTO department (name, description) VALUES
('Sales', 'Vehicle sales department'),
('Service', 'Vehicle maintenance and repair'),
('Finance', 'Financial operations and payments'),
('Management', 'Company management'),
('Customer Service', 'Customer support and relations');

INSERT INTO brand (name, country, founded_year) VALUES
('Tesla', 'USA', 2003),
('Ford', 'USA', 1903),
('Honda', 'Japan', 1948),
('Toyota', 'Japan', 1937),
('BMW', 'Germany', 1916);

INSERT INTO car_model (brand_id, name, vehicle_type, production_years) VALUES
(1, 'Model 3', 'Sedan', '2017-present'),
(1, 'Model S', 'Sedan', '2012-present'),
(2, 'Mustang', 'Sports Car', '1964-present'),
(3, 'Civic', 'Compact Car', '1972-present'),
(4, 'Corolla', 'Compact Car', '1966-present');

INSERT INTO service_type (name, description, average_duration) VALUES
('Oil Change', 'Engine oil and filter replacement', '1 hour'),
('Brake Service', 'Brake inspection and replacement', '2 hours'),
('Tire Rotation', 'Tire rotation and balance', '30 minutes'),
('Electrical Repair', 'Electrical system diagnostics and repair', '3 hours'),
('Software Update', 'Vehicle software update', '45 minutes');

INSERT INTO supplier (name, contact_person, phone_number, email, address, tax_id, rating) VALUES
('AutoParts Co.', 'John Doe', '+1-123-456-7890', 'contact@autoparts.com', '123 Main St, Detroit, MI', 'TAX123456', 4.5),
('MegaSupplies', 'Jane Smith', '+1-987-654-3210', 'support@megasupplies.com', '456 Elm St, Chicago, IL', 'TAX654321', 4.2),
('Quality Motors', 'Mike Brown', '+1-456-123-7890', 'info@qualitymotors.com', '789 Oak St, Los Angeles, CA', 'TAX789123', 4.7);

INSERT INTO customer (first_name, last_name, phone_number, email, address, date_of_birth, driver_license_number, credit_score) VALUES
('Alice', 'Johnson', '+1-555-123-4567', 'alice.johnson@example.com', '100 River St, New York, NY', '1985-03-15', 'DL12345678', 750),
('Dastan', 'Smith', '+1-555-987-6543', 'mister.dastan@example.com', '200 Forest St, Boston, MA', '1990-07-22', 'DL87654321', 820),
('Charlie', 'Davis', '+1-555-876-5432', 'charlie.davis@example.com', '300 Lake St, Miami, FL', '1982-11-30', 'DL23456789', 680);

INSERT INTO employee (department_id, first_name, last_name, role, phone_number, email, position, salary, hire_date) VALUES
(1, 'Liam', 'Evans', 'Sales', '+1-555-123-9876', 'liam.evans@example.com', 'Sales Manager', 65000, '2020-01-15'),
(2, 'Mia', 'Johnson', 'Technician', '+1-555-987-1234', 'mia.johnson@example.com', 'Senior Technician', 58000, '2019-03-20'),
(1, 'Noah', 'Wilson', 'Sales', '+1-555-654-7890', 'noah.wilson@example.com', 'Sales Associate', 45000, '2021-06-10'),
(2, 'Olivia', 'Brown', 'Technician', '+1-555-432-1987', 'olivia.brown@example.com', 'Service Supervisor', 62000, '2018-08-05');

INSERT INTO car (model_id, employee_id, supplier_id, vin, year_of_manufacture, color, condition, kilometrage, price, purchase_cost, acquisition_date) VALUES
(1, 1, 1, '5YJ3E1EAXJF123456', 2023, 'Red', 'New', 0, 55000.00, 48000.00, '2023-10-01'),
(2, 1, 2, '5YJSA1E2XJF654321', 2022, 'Black', 'Used', 20000, 65000.00, 55000.00, '2023-09-15'),
(3, 1, 3, '1FA6P8THXM5101234', 2021, 'Blue', 'New', 0, 45000.00, 38000.00, '2023-10-10');

INSERT INTO payment (customer_id, payment_date, amount, payment_method, payment_status, transaction_id) VALUES
(1, '2023-11-01 10:30:00', 55000.00, 'Bank Transfer', 'Completed', 'TXN00123456'),
(2, '2023-11-10 14:45:00', 65000.00, 'Credit Card', 'Completed', 'TXN00654321');

INSERT INTO sales_transaction (employee_id, customer_id, payment_id, car_id, sale_date, final_price_paid, discount_amount, tax_amount, warranty_months) VALUES
(1, 1, 1, 1, '2023-11-01 11:00:00', 55000.00, 0.00, 4400.00, 36),
(1, 2, 2, 2, '2023-11-10 15:30:00', 65000.00, 2000.00, 5200.00, 24);

INSERT INTO service_history (employee_id, car_id, service_type_id, service_date, service_cost, service_description, parts_cost, labor_hours) VALUES
(2, 3, 1, '2023-10-15 09:00:00', 1000.00, 'Full service including oil change, filter replacement, and inspection', 450.00, 2.5),
(3, 2, 4, '2023-01-29 13:30:00', 500.00, 'Electrical system diagnostic and window motor replacement', 300.00, 1.5);


UPDATE car SET availability_status = 'Sold', sale_date = '2023-11-01' WHERE car_id = 1;
UPDATE car SET availability_status = 'Sold', sale_date = '2023-11-10' WHERE car_id = 2;


CREATE VIEW available_cars AS
SELECT c.car_id, b.name as brand, cm.name as model, c.year_of_manufacture, c.color, 
       c.condition, c.kilometrage, c.price, c.availability_status
FROM car c
JOIN car_model cm ON c.model_id = cm.model_id
JOIN brand b ON cm.brand_id = b.brand_id
WHERE c.availability_status = 'Available';

CREATE VIEW sales_report AS
SELECT st.transaction_id, st.sale_date, 
       c.first_name || ' ' || c.last_name as customer_name,
       e.first_name || ' ' || e.last_name as employee_name,
       b.name as brand, cm.name as model,
       st.final_price_paid, st.discount_amount, st.tax_amount
FROM sales_transaction st
JOIN customer c ON st.customer_id = c.customer_id
JOIN employee e ON st.employee_id = e.employee_id
JOIN car ON st.car_id = car.car_id
JOIN car_model cm ON car.model_id = cm.model_id
JOIN brand b ON cm.brand_id = b.brand_id;


COMMENT ON TABLE car IS 'Stores information about vehicles in inventory';
COMMENT ON TABLE customer IS 'Stores customer information and purchase history';
COMMENT ON TABLE sales_transaction IS 'Records of vehicle sales transactions';
COMMENT ON TABLE service_history IS 'Maintenance and service history for vehicles';
