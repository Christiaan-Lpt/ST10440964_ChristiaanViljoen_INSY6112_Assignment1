-- =========================================================
-- Online Bookstore schema 
-- =========================================================

DROP SCHEMA IF EXISTS bookstore;
CREATE SCHEMA bookstore;
USE bookstore;


CREATE TABLE city (
  city_id       INT AUTO_INCREMENT PRIMARY KEY,
  name          VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE suburb (
  suburb_id     INT AUTO_INCREMENT PRIMARY KEY,
  name          VARCHAR(120) NOT NULL,
  city_id       INT NOT NULL,
  CONSTRAINT uq_suburb_city UNIQUE (name, city_id),
  CONSTRAINT fk_suburb_city FOREIGN KEY (city_id) REFERENCES city(city_id)
    ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB;


CREATE TABLE customer (
  customer_id    INT AUTO_INCREMENT PRIMARY KEY,
  full_name      VARCHAR(150) NOT NULL,
  email          VARCHAR(200) NOT NULL UNIQUE,
  address_line1  VARCHAR(200) NOT NULL,
  address_line2  VARCHAR(200) NULL,
  suburb_id      INT NOT NULL,
  created_at     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_customer_suburb FOREIGN KEY (suburb_id) REFERENCES suburb(suburb_id)
    ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB;


CREATE TABLE book (
  book_id            INT AUTO_INCREMENT PRIMARY KEY,
  title              VARCHAR(200) NOT NULL,
  author             VARCHAR(150) NOT NULL,
  genre              VARCHAR(80)  NOT NULL,
  price              DECIMAL(10,2) NOT NULL,
  quantity_in_stock  INT NOT NULL DEFAULT 0,
  CONSTRAINT chk_book_price CHECK (price >= 0),
  CONSTRAINT chk_book_stock CHECK (quantity_in_stock >= 0)
) ENGINE=InnoDB;


CREATE TABLE `order` (
  order_id     INT AUTO_INCREMENT PRIMARY KEY,
  customer_id  INT NOT NULL,
  order_date   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  status       ENUM('Pending','Shipped','Delivered') NOT NULL DEFAULT 'Pending',

  total_price  DECIMAL(12,2) NULL,
  CONSTRAINT fk_order_customer FOREIGN KEY (customer_id) REFERENCES customer(customer_id)
    ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB;


CREATE TABLE order_item (
  order_item_id  INT AUTO_INCREMENT PRIMARY KEY,
  order_id       INT NOT NULL,
  book_id        INT NOT NULL,
  quantity       INT NOT NULL DEFAULT 1,

  unit_price     DECIMAL(10,2) NOT NULL,
  CONSTRAINT chk_quantity CHECK (quantity >= 1),
  CONSTRAINT fk_oi_order FOREIGN KEY (order_id) REFERENCES `order`(order_id)
    ON UPDATE RESTRICT ON DELETE CASCADE,
  CONSTRAINT fk_oi_book FOREIGN KEY (book_id) REFERENCES book(book_id)
    ON UPDATE RESTRICT ON DELETE RESTRICT,

  CONSTRAINT uq_order_book UNIQUE (order_id, book_id)
) ENGINE=InnoDB;


CREATE OR REPLACE VIEW order_totals AS
SELECT 
  o.order_id,
  SUM(oi.quantity * oi.unit_price) AS computed_total
FROM `order` o
JOIN order_item oi ON oi.order_id = o.order_id
GROUP BY o.order_id;


CREATE TABLE payment (
  payment_id     INT AUTO_INCREMENT PRIMARY KEY,
  order_id       INT NOT NULL,
  payment_date   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  payment_amount DECIMAL(12,2) NOT NULL,
  payment_method VARCHAR(40) NOT NULL,
  CONSTRAINT chk_payment_amount CHECK (payment_amount >= 0),
  CONSTRAINT uq_payment_order UNIQUE (order_id),
  CONSTRAINT fk_payment_order FOREIGN KEY (order_id) REFERENCES `order`(order_id)
    ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB;


CREATE TABLE review (
  review_id    INT AUTO_INCREMENT PRIMARY KEY,
  customer_id  INT NOT NULL,
  book_id      INT NOT NULL,
  rating       TINYINT NOT NULL,
  review_text  TEXT NULL,
  created_at   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT chk_rating_range CHECK (rating BETWEEN 1 AND 5),
  CONSTRAINT uq_review_once UNIQUE (customer_id, book_id),
  CONSTRAINT fk_review_customer FOREIGN KEY (customer_id) REFERENCES customer(customer_id)
    ON UPDATE RESTRICT ON DELETE CASCADE,
  CONSTRAINT fk_review_book FOREIGN KEY (book_id) REFERENCES book(book_id)
    ON UPDATE RESTRICT ON DELETE CASCADE
) ENGINE=InnoDB;


CREATE INDEX idx_book_genre ON book(genre);
CREATE INDEX idx_order_customer ON `order`(customer_id);
CREATE INDEX idx_oi_order ON order_item(order_id);
CREATE INDEX idx_review_book ON review(book_id);
