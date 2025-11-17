-- MySQL dump sample for testing
-- Generated for MySQL to KWDB migration tool testing

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- Create database
CREATE DATABASE IF NOT EXISTS `test_db` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE `test_db`;

-- Table structure for table `users`
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `username` varchar(50) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `first_name` varchar(50) DEFAULT NULL,
  `last_name` varchar(50) DEFAULT NULL,
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `username_unique` (`username`),
  UNIQUE KEY `email_unique` (`email`),
  KEY `idx_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table structure for table `categories`
DROP TABLE IF EXISTS `categories`;
CREATE TABLE `categories` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `description` text,
  `parent_id` int(11) DEFAULT NULL,
  `sort_order` int(11) DEFAULT 0,
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_parent_id` (`parent_id`),
  KEY `idx_sort_order` (`sort_order`),
  FOREIGN KEY (`parent_id`) REFERENCES `categories` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table structure for table `products`
DROP TABLE IF EXISTS `products`;
CREATE TABLE `products` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(200) NOT NULL,
  `description` longtext,
  `price` decimal(10,2) NOT NULL,
  `category_id` int(11) NOT NULL,
  `sku` varchar(50) NOT NULL,
  `stock_quantity` int(11) DEFAULT 0,
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `sku_unique` (`sku`),
  KEY `idx_category_id` (`category_id`),
  KEY `idx_price` (`price`),
  FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table structure for table `orders`
DROP TABLE IF EXISTS `orders`;
CREATE TABLE `orders` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `order_number` varchar(50) NOT NULL,
  `total_amount` decimal(10,2) NOT NULL,
  `status` enum('pending','processing','shipped','delivered','cancelled') DEFAULT 'pending',
  `shipping_address` text NOT NULL,
  `billing_address` text NOT NULL,
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `order_number_unique` (`order_number`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_status` (`status`),
  KEY `idx_created_at` (`created_at`),
  FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Sample data for users
INSERT INTO `users` (`username`, `email`, `password_hash`, `first_name`, `last_name`, `is_active`) VALUES
('admin', 'admin@example.com', 'hashed_password_1', 'Admin', 'User', 1),
('john_doe', 'john@example.com', 'hashed_password_2', 'John', 'Doe', 1),
('jane_smith', 'jane@example.com', 'hashed_password_3', 'Jane', 'Smith', 1),
('bob_wilson', 'bob@example.com', 'hashed_password_4', 'Bob', 'Wilson', 0);

-- Sample data for categories
INSERT INTO `categories` (`name`, `description`, `parent_id`, `sort_order`) VALUES
('Electronics', 'Electronic devices and accessories', NULL, 1),
('Computers', 'Desktop and laptop computers', 1, 1),
('Smartphones', 'Mobile phones and accessories', 1, 2),
('Clothing', 'Apparel and fashion items', NULL, 2),
('Men''s Clothing', 'Clothing for men', 4, 1),
('Women''s Clothing', 'Clothing for women', 4, 2);

-- Sample data for products
INSERT INTO `products` (`name`, `description`, `price`, `category_id`, `sku`, `stock_quantity`) VALUES
('Laptop Pro 15', 'High-performance laptop with 15-inch display', 1299.99, 2, 'LAP-PRO-15', 50),
('Smartphone X', 'Latest smartphone with advanced features', 799.99, 3, 'PHONE-X', 100),
('Wireless Headphones', 'Premium wireless headphones with noise cancellation', 199.99, 1, 'HEAD-WIRE', 75),
('Men''s T-Shirt', 'Comfortable cotton t-shirt for men', 29.99, 5, 'TSHIRT-M-001', 200),
('Women''s Dress', 'Elegant dress for special occasions', 89.99, 6, 'DRESS-W-001', 30);

-- Sample data for orders
INSERT INTO `orders` (`user_id`, `order_number`, `total_amount`, `status`, `shipping_address`, `billing_address`) VALUES
(2, 'ORD-2024-001', 1299.99, 'delivered', '123 Main St, City, State 12345', '123 Main St, City, State 12345'),
(3, 'ORD-2024-002', 829.98, 'shipped', '456 Oak Ave, Town, State 67890', '456 Oak Ave, Town, State 67890'),
(4, 'ORD-2024-003', 119.98, 'processing', '789 Pine Rd, Village, State 54321', '789 Pine Rd, Village, State 54321');

-- Create some additional indexes
CREATE INDEX `idx_users_email_active` ON `users` (`email`, `is_active`);
CREATE INDEX `idx_products_category_price` ON `products` (`category_id`, `price`);
CREATE INDEX `idx_orders_user_status` ON `orders` (`user_id`, `status`);

-- Create a sequence (if supported)
-- CREATE SEQUENCE order_number_seq START WITH 1000 INCREMENT BY 1;

SET FOREIGN_KEY_CHECKS = 1;
