-- ZUFÉ database schema + starter data
-- Import into a MySQL/MariaDB database named `adminpanel` (see README, "How to run").
-- Contains the store structure and catalogue seed only: no user accounts,
-- no orders and no credentials are included.

SET SQL_MODE = 'NO_AUTO_VALUE_ON_ZERO';
SET time_zone = '+00:00';
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS `categories`;
CREATE TABLE `categories` (
  `id` int(11) NOT NULL,
  `cat_name` varchar(50) NOT NULL,
  `cat_des` varchar(300) NOT NULL,
  `image` varchar(3000) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

DROP TABLE IF EXISTS `products`;
CREATE TABLE `products` (
  `id` int(11) NOT NULL,
  `name` varchar(50) NOT NULL,
  `description` text DEFAULT NULL,
  `price` varchar(50) NOT NULL,
  `qty` int(11) NOT NULL,
  `colors` varchar(255) DEFAULT NULL,
  `shirt_type` varchar(100) DEFAULT NULL,
  `sizes` varchar(100) DEFAULT NULL,
  `cat_id` int(11) NOT NULL,
  `image` varchar(4000) NOT NULL,
  `tax_percent` decimal(5,2) DEFAULT 0.00,
  `show_tax` tinyint(1) DEFAULT 0,
  `avg_rating` decimal(3,2) DEFAULT 0.00,
  `total_ratings` int(11) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

DROP TABLE IF EXISTS `product_images`;
CREATE TABLE `product_images` (
  `id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `color` varchar(50) NOT NULL,
  `image` varchar(255) NOT NULL,
  `type` enum('front','back') NOT NULL DEFAULT 'front'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

DROP TABLE IF EXISTS `product_ratings`;
CREATE TABLE `product_ratings` (
  `id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `user_id` varchar(255) NOT NULL,
  `rating` int(1) NOT NULL CHECK (`rating` >= 1 and `rating` <= 5),
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS `ratings`;
CREATE TABLE `ratings` (
  `id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `rating` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

DROP TABLE IF EXISTS `users`;
CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `fname` varchar(50) NOT NULL,
  `lname` varchar(50) NOT NULL,
  `email` varchar(50) NOT NULL,
  `pass` varchar(50) NOT NULL,
  `role` enum('admin','user') NOT NULL DEFAULT 'user'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

DROP TABLE IF EXISTS `wishlist`;
CREATE TABLE `wishlist` (
  `id` int(11) NOT NULL,
  `user_id` varchar(255) DEFAULT NULL,
  `product_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

DROP TABLE IF EXISTS `cart`;
CREATE TABLE `cart` (
  `id` int(11) NOT NULL,
  `uid` int(11) DEFAULT NULL,
  `session_id` varchar(255) DEFAULT NULL,
  `proid` int(11) DEFAULT NULL,
  `proname` varchar(255) DEFAULT NULL,
  `proprice` int(11) DEFAULT NULL,
  `proqty` int(11) DEFAULT NULL,
  `proimg` varchar(255) DEFAULT NULL,
  `selected_size` varchar(50) DEFAULT NULL,
  `selected_color` varchar(50) DEFAULT NULL,
  `shirt_type` varchar(100) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `tracking_number` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

DROP TABLE IF EXISTS `orders`;
CREATE TABLE `orders` (
  `id` int(11) NOT NULL,
  `uid` int(11) NOT NULL,
  `uname` varchar(255) NOT NULL,
  `proname` varchar(255) NOT NULL,
  `proprice` decimal(10,2) NOT NULL,
  `proqty` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `address` text NOT NULL,
  `email` varchar(255) NOT NULL,
  `work_phone` varchar(20) NOT NULL,
  `product_id` int(11) DEFAULT NULL,
  `product_img` varchar(255) NOT NULL,
  `tracking_number` varchar(100) NOT NULL,
  `quantity` int(11) NOT NULL DEFAULT 1,
  `selected_color` varchar(50) DEFAULT NULL,
  `selected_size` varchar(50) DEFAULT NULL,
  `shirt_type` varchar(100) DEFAULT NULL,
  `delivery_area` varchar(100) DEFAULT NULL,
  `shipping_charges` decimal(10,2) DEFAULT 0.00,
  `item_tax` decimal(10,2) DEFAULT 0.00,
  `total_amount` decimal(10,2) DEFAULT NULL,
  `order_time` datetime DEFAULT current_timestamp(),
  `order_status` varchar(50) NOT NULL DEFAULT 'pending',
  `cancel_reason` text DEFAULT NULL,
  `city` varchar(100) DEFAULT NULL,
  `country` varchar(100) DEFAULT NULL,
  `postal_code` varchar(20) DEFAULT NULL,
  `home_phone` varchar(20) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

DROP TABLE IF EXISTS `completed_orders`;
CREATE TABLE `completed_orders` (
  `id` int(11) NOT NULL,
  `uid` int(11) DEFAULT NULL,
  `tracking_number` varchar(100) DEFAULT NULL,
  `quantity` int(11) DEFAULT NULL,
  `product_id` int(11) DEFAULT NULL,
  `proname` varchar(255) NOT NULL,
  `proqty` int(11) DEFAULT NULL,
  `name` varchar(255) DEFAULT NULL,
  `proprice` int(11) DEFAULT NULL,
  `selected_color` varchar(50) DEFAULT NULL,
  `selected_size` varchar(50) DEFAULT NULL,
  `shirt_type` varchar(100) DEFAULT NULL,
  `product_img` varchar(255) DEFAULT NULL,
  `selected_gender` varchar(50) DEFAULT NULL,
  `uname` varchar(100) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `work_phone` varchar(20) DEFAULT NULL,
  `delivery_area` varchar(100) DEFAULT NULL,
  `address` text DEFAULT NULL,
  `shipping_charges` int(11) DEFAULT NULL,
  `item_tax` int(11) DEFAULT NULL,
  `total_amount` int(11) DEFAULT NULL,
  `order_status` varchar(50) DEFAULT 'Processing',
  `city` varchar(100) DEFAULT NULL,
  `country` varchar(100) DEFAULT NULL,
  `postal_code` varchar(20) DEFAULT NULL,
  `home_phone` varchar(20) DEFAULT NULL,
  `cancel_reason` text DEFAULT NULL,
  `order_time` datetime DEFAULT NULL,
  `completed_at` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

DROP TABLE IF EXISTS `all_orders_backup`;
CREATE TABLE `all_orders_backup` (
  `id` int(11) NOT NULL,
  `uid` int(11) NOT NULL,
  `uname` varchar(255) NOT NULL,
  `proname` varchar(255) NOT NULL,
  `proprice` decimal(10,2) NOT NULL,
  `proqty` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `address` text NOT NULL,
  `email` varchar(255) NOT NULL,
  `work_phone` varchar(20) NOT NULL,
  `product_id` int(11) DEFAULT NULL,
  `product_img` varchar(255) NOT NULL,
  `tracking_number` varchar(100) NOT NULL,
  `quantity` int(11) NOT NULL DEFAULT 1,
  `selected_color` varchar(50) DEFAULT NULL,
  `selected_size` varchar(50) DEFAULT NULL,
  `shirt_type` varchar(100) DEFAULT NULL,
  `delivery_area` varchar(100) DEFAULT NULL,
  `shipping_charges` decimal(10,2) DEFAULT 0.00,
  `item_tax` decimal(10,2) DEFAULT 0.00,
  `total_amount` decimal(10,2) DEFAULT NULL,
  `order_time` datetime DEFAULT current_timestamp(),
  `order_status` varchar(50) NOT NULL DEFAULT 'pending',
  `city` varchar(100) DEFAULT NULL,
  `country` varchar(100) DEFAULT NULL,
  `postal_code` varchar(20) DEFAULT NULL,
  `home_phone` varchar(20) DEFAULT NULL,
  `cancel_reason` text DEFAULT NULL,
  `deleted_at` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

DROP TABLE IF EXISTS `delivery_settings`;
CREATE TABLE `delivery_settings` (
  `id` int(11) NOT NULL,
  `area_name` varchar(100) NOT NULL,
  `charges` decimal(10,2) NOT NULL DEFAULT 0.00,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

DROP TABLE IF EXISTS `sales_reports`;
CREATE TABLE `sales_reports` (
  `id` int(11) NOT NULL,
  `product_id` int(11) DEFAULT NULL,
  `product_name` varchar(100) DEFAULT NULL,
  `total_quantity_sold` int(11) DEFAULT NULL,
  `total_product_revenue` int(11) DEFAULT NULL,
  `total_tax` int(11) DEFAULT NULL,
  `total_shipping` int(11) DEFAULT NULL,
  `grand_total` int(11) DEFAULT NULL,
  `last_completed_at` datetime DEFAULT NULL,
  `generated_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

ALTER TABLE `all_orders_backup` ADD PRIMARY KEY (`id`),
  ADD KEY `fk_orders_products` (`product_id`);
ALTER TABLE `cart` ADD PRIMARY KEY (`id`);
ALTER TABLE `categories` ADD PRIMARY KEY (`id`);
ALTER TABLE `completed_orders` ADD PRIMARY KEY (`id`);
ALTER TABLE `delivery_settings` ADD PRIMARY KEY (`id`);
ALTER TABLE `orders` ADD PRIMARY KEY (`id`),
  ADD KEY `fk_orders_products` (`product_id`);
ALTER TABLE `products` ADD PRIMARY KEY (`id`),
  ADD KEY `cat_id` (`cat_id`);
ALTER TABLE `product_images` ADD PRIMARY KEY (`id`),
  ADD KEY `product_id` (`product_id`);
ALTER TABLE `product_ratings` ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_user_product_rating` (`product_id`,`user_id`),
  ADD KEY `product_id` (`product_id`),
  ADD KEY `user_id` (`user_id`),
  ADD KEY `rating` (`rating`),
  ADD KEY `idx_product_ratings_product_id` (`product_id`),
  ADD KEY `idx_product_ratings_user_id` (`user_id`);
ALTER TABLE `ratings` ADD PRIMARY KEY (`id`);
ALTER TABLE `sales_reports` ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `product_id` (`product_id`);
ALTER TABLE `users` ADD PRIMARY KEY (`id`);
ALTER TABLE `wishlist` ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `user_product_unique` (`user_id`,`product_id`);
ALTER TABLE `all_orders_backup` MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=198;
ALTER TABLE `cart` MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=172;
ALTER TABLE `categories` MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;
ALTER TABLE `completed_orders` MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=65;
ALTER TABLE `delivery_settings` MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;
ALTER TABLE `orders` MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=198;
ALTER TABLE `products` MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=44;
ALTER TABLE `product_images` MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=133;
ALTER TABLE `product_ratings` MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;
ALTER TABLE `ratings` MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;
ALTER TABLE `sales_reports` MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=56;
ALTER TABLE `users` MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;
ALTER TABLE `wishlist` MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=151;

INSERT INTO `categories` (`id`, `cat_name`, `cat_des`, `image`) VALUES
(4, 'Gen Z Fashion', 'Bold creativity defined by trend-driven individuality.', 'black2.jpg'),
(5, 'Millennial Fashion', 'Refined minimalism with a polished, modern touch.', 'millcatimg.png'),
(7, 'Boomer Fashion', 'Tailored elegance grounded in timeless confidence.', 'boomcatimg.png');

INSERT INTO `products` (`id`, `name`, `description`, `price`, `qty`, `colors`, `shirt_type`, `sizes`, `cat_id`, `image`, `tax_percent`, `show_tax`, `avg_rating`, `total_ratings`) VALUES
(39, 'The Rebel Tee', 'A relaxed, street-inspired essential with effortless edge.', '2000', 10, 'Green, Blue, White', 'Oversized Tee', 'S, M, L, XL', 4, '1755777465_main_8557.png', 10.00, 1, 2.00, 1),
(40, 'The No-Filter Tee', 'A sharp, modern polo that balances casual and refined.', '2000', 10, 'Blue, Green', 'Regular Fit Tee', 'S, M, L, XL', 5, '1755777816_main_2445.jpg', 10.00, 1, 0.00, 0),
(41, 'The Quiet Collar', 'A subtle button-front classic with understated character.', '2000', 10, 'Black, Maroon', 'Henley Tee', 'S, M, L, XL', 5, '1755778148_main_6740.png', 10.00, 1, 0.00, 0),
(43, 'The Statement Polo', 'A sharp, modern polo that balances casual and refined.', '2000', 10, 'Maroon, Green, Black, Purple', 'Structured Polo', 'S, M, L, XL', 7, '1755784950_main_3734.png', 10.00, 1, 2.00, 1);

INSERT INTO `product_images` (`id`, `product_id`, `color`, `image`, `type`) VALUES
(110, 39, 'Green', '1755777465_main_8557.png', 'front'),
(111, 39, 'Green', '1755777465_6331.png', 'back'),
(112, 39, 'Blue', '1755777465_4141.png', 'front'),
(113, 39, 'Blue', '1755777465_1935.png', 'back'),
(114, 39, 'White', '1755777465_6850.png', 'front'),
(115, 39, 'White', '1755777465_9311.png', 'back'),
(116, 40, 'Blue', '1755777816_main_2445.jpg', 'front'),
(117, 40, 'Blue', '1755777816_6565.jpg', 'back'),
(118, 40, 'Green', '1755777816_3352.png', 'front'),
(119, 40, 'Green', '1755777816_2468.png', 'back'),
(120, 41, 'Black', '1755778148_main_6740.png', 'front'),
(121, 41, 'Black', '1755778148_3397.png', 'back'),
(122, 41, 'Maroon', '1755778148_3700.png', 'front'),
(123, 41, 'Maroon', '1755778148_8363.png', 'back'),
(125, 43, 'Maroon', '1755784950_main_3734.png', 'front'),
(126, 43, 'Maroon', '1755784950_5153.png', 'back'),
(127, 43, 'Green', '1755784950_5462.png', 'front'),
(128, 43, 'Green', '1755784950_5569.png', 'back'),
(129, 43, 'Black', '1755784950_8808.png', 'front'),
(130, 43, 'Black', '1755784950_6926.png', 'back'),
(131, 43, 'Purple', '1755784950_2670.png', 'front'),
(132, 43, 'Purple', '1755784950_6917.png', 'back');

INSERT INTO `delivery_settings` (`id`, `area_name`, `charges`, `updated_at`) VALUES
(2, 'Saddar', 300.00, '2025-07-23 20:11:39'),
(3, 'Korangi', 200.00, '2025-07-23 20:13:50'),
(4, 'Gulistan e Johar', 250.00, '2025-07-23 20:14:36');

SET FOREIGN_KEY_CHECKS = 1;
