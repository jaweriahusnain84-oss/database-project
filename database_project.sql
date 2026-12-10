DROP TABLE IF EXISTS cart, reviews, coupons, payments, order_items, orders,
product_variants, products, brands, categories, addresses, customers;

SELECT version();
CREATE DATABASE shop;
USE shop;


CREATE TABLE customers (
    id            INT            NOT NULL AUTO_INCREMENT,
    name          VARCHAR(255)   NOT NULL,
    email         VARCHAR(255)   NOT NULL,
    password_hash VARCHAR(255)   NOT NULL,
    phone         VARCHAR(20)    DEFAULT NULL,
    created_at    TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (id),
    UNIQUE KEY uq_customers_email (email)
);


CREATE TABLE addresses (
    id          INT          NOT NULL AUTO_INCREMENT,
    customer_id INT          NOT NULL,
    label       VARCHAR(50)  NOT NULL DEFAULT 'Home',
    street      TEXT         NOT NULL,
    city        VARCHAR(100) NOT NULL,
    country     VARCHAR(100) NOT NULL,
    postal_code VARCHAR(20)  NOT NULL,

    PRIMARY KEY (id),
    CONSTRAINT fk_addresses_customer
        FOREIGN KEY (customer_id) REFERENCES customers (id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


CREATE TABLE categories (
    id        INT          NOT NULL AUTO_INCREMENT,
    parent_id INT          DEFAULT NULL,
    name      VARCHAR(100) NOT NULL,

    PRIMARY KEY (id),
    CONSTRAINT fk_categories_parent
        FOREIGN KEY (parent_id) REFERENCES categories (id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_categories_parent (parent_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


CREATE TABLE brands (
    id      INT          NOT NULL AUTO_INCREMENT,
    name    VARCHAR(100) NOT NULL,
    country VARCHAR(100) DEFAULT NULL,

    PRIMARY KEY (id),
    UNIQUE KEY uq_brands_name (name)
);


CREATE TABLE products (
    id          INT            NOT NULL AUTO_INCREMENT,
    category_id INT            DEFAULT NULL,
    brand_id    INT            DEFAULT NULL,
    name        VARCHAR(255)   NOT NULL,
    description TEXT           DEFAULT NULL,
    price       DECIMAL(10,2)  NOT NULL CHECK (price >= 0),
    stock_qty   INT            NOT NULL DEFAULT 0 CHECK (stock_qty >= 0),
    image_url   VARCHAR(500)   DEFAULT NULL,
    created_at  TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (id),
    CONSTRAINT fk_products_category
        FOREIGN KEY (category_id) REFERENCES categories (id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_products_brand
        FOREIGN KEY (brand_id) REFERENCES brands (id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_products_category (category_id),
    INDEX idx_products_brand    (brand_id)
);


CREATE TABLE product_variants (
    id          INT          NOT NULL AUTO_INCREMENT,
    product_id  INT          NOT NULL,
    color       VARCHAR(50)  DEFAULT NULL,
    size        VARCHAR(20)  DEFAULT NULL,
    extra_stock INT          NOT NULL DEFAULT 0 CHECK (extra_stock >= 0),

    PRIMARY KEY (id),
    CONSTRAINT fk_variants_product
        FOREIGN KEY (product_id) REFERENCES products (id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX idx_variants_product (product_id)
);


CREATE TABLE orders (
    id           INT            NOT NULL AUTO_INCREMENT,
    customer_id  INT            NOT NULL,
    address_id   INT            NOT NULL,
    status       ENUM('pending','confirmed','shipped','delivered','cancelled')
                               NOT NULL DEFAULT 'pending',
    total_amount DECIMAL(10,2)  NOT NULL CHECK (total_amount >= 0),
    placed_at    TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (id),
    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id) REFERENCES customers (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_orders_address
        FOREIGN KEY (address_id) REFERENCES addresses (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    INDEX idx_orders_customer (customer_id),
    INDEX idx_orders_status   (status)
);


CREATE TABLE order_items (
    id         INT           NOT NULL AUTO_INCREMENT,
    order_id   INT           NOT NULL,
    product_id INT           NOT NULL,
    variant_id INT           DEFAULT NULL,
    quantity   INT           NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),

    PRIMARY KEY (id),
    CONSTRAINT fk_items_order
        FOREIGN KEY (order_id)   REFERENCES orders          (id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_items_product
        FOREIGN KEY (product_id) REFERENCES products        (id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_items_variant
        FOREIGN KEY (variant_id) REFERENCES product_variants(id) ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_items_order   (order_id),
    INDEX idx_items_product (product_id)
);


CREATE TABLE payments (
    id       INT           NOT NULL AUTO_INCREMENT,
    order_id INT           NOT NULL,
    method   ENUM('credit_card','debit_card','paypal','cod','bank_transfer')
                          NOT NULL,
    status   ENUM('pending','completed','failed','refunded')
                          NOT NULL DEFAULT 'pending',
    amount   DECIMAL(10,2) NOT NULL CHECK (amount >= 0),
    paid_at  TIMESTAMP     DEFAULT NULL,

    PRIMARY KEY (id),
    UNIQUE KEY uq_payments_order (order_id),
    CONSTRAINT fk_payments_order
        FOREIGN KEY (order_id) REFERENCES orders (id)
        ON DELETE CASCADE ON UPDATE CASCADE
);


CREATE TABLE reviews (
    id          INT       NOT NULL AUTO_INCREMENT,
    customer_id INT       NOT NULL,
    product_id  INT       NOT NULL,
    rating      TINYINT   NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment     TEXT      DEFAULT NULL,
    created_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (id),
    UNIQUE KEY uq_reviews_customer_product (customer_id, product_id),
    CONSTRAINT fk_reviews_customer
        FOREIGN KEY (customer_id) REFERENCES customers (id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_reviews_product
        FOREIGN KEY (product_id)  REFERENCES products  (id) ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX idx_reviews_product (product_id)
);


CREATE TABLE cart (
    id          INT NOT NULL AUTO_INCREMENT,
    customer_id INT NOT NULL,
    product_id  INT NOT NULL,
    variant_id  INT DEFAULT NULL,
    quantity    INT NOT NULL DEFAULT 1 CHECK (quantity > 0),

    PRIMARY KEY (id),
    UNIQUE KEY uq_cart_customer_product_variant (customer_id, product_id, variant_id),
    CONSTRAINT fk_cart_customer
        FOREIGN KEY (customer_id) REFERENCES customers        (id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_cart_product
        FOREIGN KEY (product_id)  REFERENCES products         (id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_cart_variant
        FOREIGN KEY (variant_id)  REFERENCES product_variants (id) ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_cart_customer (customer_id)
);


CREATE TABLE coupons (
    id         INT           NOT NULL AUTO_INCREMENT,
    code       VARCHAR(50)   NOT NULL,
    type       ENUM('percentage','fixed') NOT NULL,
    value      DECIMAL(10,2) NOT NULL CHECK (value > 0),
    min_order  DECIMAL(10,2) DEFAULT NULL,
    expires_at TIMESTAMP     DEFAULT NULL,
    is_active  TINYINT(1)    NOT NULL DEFAULT 1,

    PRIMARY KEY (id),
    UNIQUE KEY uq_coupons_code (code)
);


INSERT INTO customers (name, email, password_hash, phone) VALUES
  ('Ayesha Khan',   'ayesha@example.com',  '$2b$12$examplehash1', '+92-300-1234567'),
  ('Ali Raza',      'ali@example.com',     '$2b$12$examplehash2', '+92-321-7654321'),
  ('Sara Malik',    'sara@example.com',    '$2b$12$examplehash3', '+92-333-2345678'),
  ('Usman Tariq',   'usman@example.com',   '$2b$12$examplehash4', '+92-345-3456789'),
  ('Fatima Noor',   'fatima@example.com',  '$2b$12$examplehash5', '+92-312-4567890');


INSERT INTO addresses (customer_id, label, street, city, country, postal_code) VALUES
  (1, 'Home',   '12-A Gulberg Road',          'Lahore',     'Pakistan', '54000'),
  (1, 'Office', '3rd Floor, Hafeez Centre',   'Lahore',     'Pakistan', '54660'),
  (2, 'Home',   'House 7, Street 4, F-8/3',   'Islamabad',  'Pakistan', '44000'),
  (3, 'Home',   'Flat 202, Clifton Block 5',  'Karachi',    'Pakistan', '75600'),
  (4, 'Home',   '45-B Model Town Extension',  'Multan',     'Pakistan', '60000');


INSERT INTO categories (id, parent_id, name) VALUES
  (1, NULL, 'Bags'),
  (2, 1,    'Handbags'),
  (3, 1,    'Backpacks'),
  (4, 1,    'Wallets'),
  (5, 2,    'Clutches'),
  (6, 2,    'Totes');


INSERT INTO brands (name, country) VALUES
  ('Leather & Co',  'Pakistan'),
  ('UrbanCarry',    'United Kingdom'),
  ('NomadPack',     'Germany'),
  ('SwiftBag',      'United States'),
  ('AlpineGear',    'Switzerland');


INSERT INTO products (category_id, brand_id, name, description, price, stock_qty, image_url) VALUES
  (2, 1, 'Classic Leather Handbag',
      'Full-grain leather handbag with gold-tone hardware and suede lining.',
      4999.00, 30, 'https://cdn.example.com/images/classic-handbag.jpg'),
  (3, 3, 'Urban Backpack 20L',
      'Lightweight daypack with padded laptop sleeve and water-resistant shell.',
      3499.00, 50, 'https://cdn.example.com/images/urban-backpack.jpg'),
  (4, 1, 'Slim Bifold Wallet',
      'Minimalist genuine leather wallet with RFID blocking.',
      1299.00, 100, 'https://cdn.example.com/images/bifold-wallet.jpg'),
  (5, 2, 'Evening Clutch',
      'Compact satin clutch with detachable wrist strap, available in multiple colors.',
      2199.00, 40, 'https://cdn.example.com/images/evening-clutch.jpg'),
  (6, 4, 'Canvas Tote XL',
      'Heavy-duty canvas tote with interior zip pocket and reinforced handles.',
      1799.00, 75, 'https://cdn.example.com/images/canvas-tote.jpg');


INSERT INTO product_variants (product_id, color, size, extra_stock) VALUES
  (1, 'Tan',    NULL,  10),
  (1, 'Black',  NULL,  15),
  (2, 'Olive',  '20L',  8),
  (4, 'Gold',   NULL,  12),
  (4, 'Silver', NULL,   9);


INSERT INTO orders (customer_id, address_id, status, total_amount, placed_at) VALUES
  (1, 1, 'delivered',  4999.00, '2025-03-01 10:15:00'),
  (2, 3, 'shipped',    3499.00, '2025-03-10 14:30:00'),
  (3, 4, 'confirmed',  2199.00, '2025-03-15 09:00:00'),
  (1, 2, 'pending',    1299.00, '2025-03-20 18:45:00'),
  (4, 5, 'cancelled',  1799.00, '2025-03-22 11:00:00');


INSERT INTO order_items (order_id, product_id, variant_id, quantity, unit_price) VALUES
  (1, 1, 1,    1, 4999.00),
  (2, 2, 3,    1, 3499.00),
  (3, 4, 4,    1, 2199.00),
  (4, 3, NULL, 1, 1299.00),
  (5, 5, NULL, 1, 1799.00);


INSERT INTO payments (order_id, method, status, amount, paid_at) VALUES
  (1, 'credit_card',   'completed', 4999.00, '2025-03-01 10:17:00'),
  (2, 'bank_transfer', 'completed', 3499.00, '2025-03-10 15:00:00'),
  (3, 'paypal',        'completed', 2199.00, '2025-03-15 09:05:00'),
  (4, 'cod',           'pending',   1299.00, NULL),
  (5, 'debit_card',    'refunded',  1799.00, '2025-03-23 08:30:00');


INSERT INTO reviews (customer_id, product_id, rating, comment) VALUES
  (1, 1, 5, 'Absolutely love the quality of the leather. Worth every rupee!'),
  (2, 2, 4, 'Great backpack — very comfortable. Stitching could be a touch neater.'),
  (3, 4, 5, 'Perfect for evenings out. The gold strap is gorgeous.'),
  (4, 5, 3, 'Decent tote but the handles feel a little thin for heavy loads.'),
  (5, 3, 4, 'Slim and elegant. RFID protection is a big plus for travel.');


INSERT INTO cart (customer_id, product_id, variant_id, quantity) VALUES
  (1, 4, NULL, 1),
  (2, 1, 2,    1),
  (3, 2, 3,    1),
  (4, 3, NULL, 2),
  (5, 5, NULL, 1);


INSERT INTO coupons (code, type, value, min_order, expires_at, is_active) VALUES
  ('WELCOME10',  'percentage', 10.00,  500.00,  '2025-12-31 23:59:59', 1),
  ('FLAT500',    'fixed',     500.00, 2000.00,  '2025-06-30 23:59:59', 1),
  ('SUMMER20',   'percentage', 20.00, 1500.00,  '2025-08-31 23:59:59', 1),
  ('FREESHIP',   'fixed',     200.00,  800.00,  NULL,                  1),
  ('EID2025',    'percentage', 15.00, 1000.00,  '2025-04-10 23:59:59', 0);
