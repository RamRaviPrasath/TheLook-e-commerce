
CREATE TABLE users (
    id INTEGER PRIMARY KEY,
    first_name TEXT,
    last_name TEXT,
    email TEXT,
    age INTEGER,
    gender TEXT,
    state TEXT,
    street_address TEXT,
    postal_code TEXT,
    city TEXT,
    country TEXT,
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    traffic_source TEXT,
    created_at TIMESTAMP
);

CREATE TABLE distribution_centers (
    id INTEGER PRIMARY KEY,
    name TEXT,
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION
);

CREATE TABLE products (
    id INTEGER PRIMARY KEY,
    cost NUMERIC(12,2),
    category TEXT,
    name TEXT,
    brand TEXT,
    retail_price NUMERIC(12,2),
    department TEXT,
    sku TEXT,
    distribution_center_id INTEGER
        REFERENCES distribution_centers(id)
);

CREATE TABLE orders (
    order_id INTEGER PRIMARY KEY,
    user_id INTEGER REFERENCES users(id),
    status TEXT,
    gender TEXT,
    created_at TIMESTAMP,
    returned_at TIMESTAMP,
    shipped_at TIMESTAMP,
    delivered_at TIMESTAMP,
    num_of_item INTEGER
);

CREATE TABLE inventory_items (
    id INTEGER PRIMARY KEY,
    product_id INTEGER REFERENCES products(id),
    created_at TIMESTAMP,
    sold_at TIMESTAMP,
    cost NUMERIC(12,2),
    product_category TEXT,
    product_name TEXT,
    product_brand TEXT,
    product_retail_price NUMERIC(12,2),
    product_department TEXT,
    product_sku TEXT,
    product_distribution_center_id INTEGER
        REFERENCES distribution_centers(id)
);

CREATE TABLE order_items (
    id INTEGER PRIMARY KEY,
    order_id INTEGER REFERENCES orders(order_id),
    user_id INTEGER REFERENCES users(id),
    product_id INTEGER REFERENCES products(id),
    inventory_item_id INTEGER REFERENCES inventory_items(id),
    status TEXT,
    created_at TIMESTAMP,
    shipped_at TIMESTAMP,
    delivered_at TIMESTAMP,
    returned_at TIMESTAMP,
    sale_price NUMERIC(12,2)
);

-- Load CSV files

COPY users (
    id, first_name, last_name, email, age, gender,
    state, street_address, postal_code, city, country,
    latitude, longitude, traffic_source, created_at
)
FROM '/data/users.csv'
WITH (FORMAT CSV, HEADER TRUE, NULL '');

COPY distribution_centers (
    id, name, latitude, longitude
)
FROM '/data/distribution_centers.csv'
WITH (FORMAT CSV, HEADER TRUE, NULL '');

COPY products (
    id, cost, category, name, brand, retail_price,
    department, sku, distribution_center_id
)
FROM '/data/products.csv'
WITH (FORMAT CSV, HEADER TRUE, NULL '');

COPY orders (
    order_id, user_id, status, gender, created_at,
    returned_at, shipped_at, delivered_at, num_of_item
)
FROM '/data/orders.csv'
WITH (FORMAT CSV, HEADER TRUE, NULL '');

COPY inventory_items (
    id, product_id, created_at, sold_at, cost,
    product_category, product_name, product_brand,
    product_retail_price, product_department, product_sku,
    product_distribution_center_id
)
FROM '/data/inventory_items.csv'
WITH (FORMAT CSV, HEADER TRUE, NULL '');

COPY order_items (
    id, order_id, user_id, product_id, inventory_item_id,
    status, created_at, shipped_at, delivered_at,
    returned_at, sale_price
)
FROM '/data/order_items.csv'
WITH (FORMAT CSV, HEADER TRUE, NULL '');
