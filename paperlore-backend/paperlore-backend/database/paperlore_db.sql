CREATE DATABASE IF NOT EXISTS paperlore_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE paperlore_db;

SET FOREIGN_KEY_CHECKS=0;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS books;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS users;
SET FOREIGN_KEY_CHECKS=1;

CREATE TABLE users (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 username VARCHAR(50) NOT NULL UNIQUE,
 email VARCHAR(100) NOT NULL UNIQUE,
 password VARCHAR(255) NOT NULL,
 full_name VARCHAR(100) NOT NULL,
 role ENUM('admin','customer') NOT NULL DEFAULT 'customer',
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE categories (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 name VARCHAR(100) NOT NULL UNIQUE,
 description TEXT,
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE books (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 category_id INT UNSIGNED NOT NULL,
 title VARCHAR(150) NOT NULL,
 author VARCHAR(100) NOT NULL,
 publisher VARCHAR(100) DEFAULT '',
 description TEXT,
 price DECIMAL(12,2) NOT NULL DEFAULT 0,
 stock INT UNSIGNED NOT NULL DEFAULT 0,
 cover_url VARCHAR(500) DEFAULT '',
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 CONSTRAINT fk_books_category FOREIGN KEY(category_id) REFERENCES categories(id)
  ON UPDATE CASCADE ON DELETE RESTRICT,
 CONSTRAINT chk_books_price CHECK(price >= 0),
 INDEX idx_books_category(category_id),
 INDEX idx_books_title(title)
) ENGINE=InnoDB;

CREATE TABLE orders (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 user_id INT UNSIGNED NOT NULL,
 order_code VARCHAR(40) NOT NULL UNIQUE,
 total_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
 status ENUM('pending','confirmed','completed','cancelled') NOT NULL DEFAULT 'pending',
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 CONSTRAINT fk_orders_user FOREIGN KEY(user_id) REFERENCES users(id)
  ON UPDATE CASCADE ON DELETE RESTRICT,
 CONSTRAINT chk_orders_total CHECK(total_amount >= 0),
 INDEX idx_orders_user(user_id),
 INDEX idx_orders_status(status),
 INDEX idx_orders_created(created_at)
) ENGINE=InnoDB;

CREATE TABLE order_items (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 order_id INT UNSIGNED NOT NULL,
 book_id INT UNSIGNED NOT NULL,
 quantity INT UNSIGNED NOT NULL,
 price DECIMAL(12,2) NOT NULL,
 subtotal DECIMAL(12,2) NOT NULL,
 CONSTRAINT fk_order_items_order FOREIGN KEY(order_id) REFERENCES orders(id)
  ON UPDATE CASCADE ON DELETE CASCADE,
 CONSTRAINT fk_order_items_book FOREIGN KEY(book_id) REFERENCES books(id)
  ON UPDATE CASCADE ON DELETE RESTRICT,
 CONSTRAINT chk_order_items_quantity CHECK(quantity > 0),
 CONSTRAINT chk_order_items_price CHECK(price >= 0),
 CONSTRAINT chk_order_items_subtotal CHECK(subtotal >= 0),
 INDEX idx_order_items_order(order_id),
 INDEX idx_order_items_book(book_id)
) ENGINE=InnoDB;

INSERT INTO categories(name,description) VALUES
('Novel','Fiction and literary novels'),
('Manga','Japanese comics and graphic stories'),
('Psychology','Books about human behaviour and the mind'),
('Philosophy','Ideas, ethics, and philosophical thought'),
('Science Fiction','Speculative fiction and future worlds'),
('History','Historical events and biographies');

INSERT INTO books(category_id,title,author,publisher,description,price,stock,cover_url) VALUES
(1,'The Little Prince','Antoine de Saint-Exupery','Reynal & Hitchcock','A poetic tale about friendship, imagination, and seeing the world through a different perspective.',85000,20,''),
(2,'Blue Period Vol. 1','Tsubasa Yamaguchi','Kodansha','A student discovers the world of art and begins a challenging creative journey.',65000,15,''),
(3,'Thinking, Fast and Slow','Daniel Kahneman','Farrar, Straus and Giroux','An exploration of two systems that shape the way people think and make decisions.',120000,10,''),
(4,'The Stranger','Albert Camus','Gallimard','A philosophical novel about alienation, meaning, and the absurd.',95000,12,''),
(5,'Dune','Frank Herbert','Chilton Books','An epic science-fiction story set on the desert planet Arrakis.',110000,8,''),
(6,'Sapiens','Yuval Noah Harari','Harper','A broad history of humankind and the ideas that shaped societies.',135000,9,'');
