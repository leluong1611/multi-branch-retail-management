CREATE TABLE branch (
    branch_id SERIAL PRIMARY KEY,
    branch_name VARCHAR(100) NOT NULL,
    address TEXT NOT NULL,
    phone VARCHAR(20) UNIQUE
);

CREATE TABLE employee (
    employee_id SERIAL PRIMARY KEY,
    branch_id INT NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    position VARCHAR(50),
    salary DECIMAL(12,2) CHECK (salary >= 0),
    FOREIGN KEY (branch_id) REFERENCES branch(branch_id)
);

CREATE TABLE customer (
    customer_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(20) UNIQUE,
    address TEXT
);

CREATE TABLE category (
    category_id SERIAL PRIMARY KEY,
    category_name VARCHAR(100) UNIQUE NOT NULL,
    description TEXT
);

CREATE TABLE product (
    product_id SERIAL PRIMARY KEY,
    category_id INT NOT NULL,
    product_name VARCHAR(200) NOT NULL,
    price DECIMAL(12,2) CHECK(price > 0),
    description TEXT,
    FOREIGN KEY(category_id) REFERENCES category(category_id)
);

CREATE TABLE supplier (
    supplier_id SERIAL PRIMARY KEY,
    supplier_name VARCHAR(200) NOT NULL,
    email VARCHAR(100),
    phone VARCHAR(20),
    address TEXT
);

CREATE TABLE product_supplier (
    product_id INT,
    supplier_id INT,
    PRIMARY KEY(product_id, supplier_id),
    FOREIGN KEY(product_id) REFERENCES product(product_id),
    FOREIGN KEY(supplier_id) REFERENCES supplier(supplier_id)
);

CREATE TABLE warehouse (
    warehouse_id SERIAL PRIMARY KEY,
    branch_id INT NOT NULL,
    warehouse_name VARCHAR(100),
    FOREIGN KEY(branch_id) REFERENCES branch(branch_id)
);

CREATE TABLE inventory (
    inventory_id SERIAL PRIMARY KEY,
    warehouse_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT DEFAULT 0 CHECK(quantity >= 0),
    FOREIGN KEY(warehouse_id) REFERENCES warehouse(warehouse_id),
    FOREIGN KEY(product_id) REFERENCES product(product_id)
);

CREATE TABLE sales_order (
    order_id SERIAL PRIMARY KEY,
    customer_id INT NOT NULL,
    employee_id INT NOT NULL,
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    total_amount DECIMAL(12,2) DEFAULT 0,
    status VARCHAR(30) DEFAULT 'PENDING',
    FOREIGN KEY(customer_id) REFERENCES customer(customer_id),
    FOREIGN KEY(employee_id) REFERENCES employee(employee_id)
);

CREATE TABLE order_detail (
    order_detail_id SERIAL PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT CHECK(quantity > 0),
    unit_price DECIMAL(12,2),
    FOREIGN KEY(order_id) REFERENCES sales_order(order_id),
    FOREIGN KEY(product_id) REFERENCES product(product_id)
);

CREATE TABLE payment (
    payment_id SERIAL PRIMARY KEY,
    order_id INT UNIQUE,
    payment_method VARCHAR(50),
    payment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    amount DECIMAL(12,2),
    FOREIGN KEY(order_id) REFERENCES sales_order(order_id)
);

CREATE TABLE purchase_order (
    purchase_id SERIAL PRIMARY KEY,
    supplier_id INT NOT NULL,
    employee_id INT NOT NULL,
    purchase_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(supplier_id) REFERENCES supplier(supplier_id),
    FOREIGN KEY(employee_id) REFERENCES employee(employee_id)
);

CREATE TABLE purchase_detail (
    purchase_detail_id SERIAL PRIMARY KEY,
    purchase_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT CHECK(quantity > 0),
    unit_cost DECIMAL(12,2),
    FOREIGN KEY(purchase_id) REFERENCES purchase_order(purchase_id),
    FOREIGN KEY(product_id) REFERENCES product(product_id)
);
