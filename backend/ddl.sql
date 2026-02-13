create table categories(
  id int primary key,
  name NVARCHAR(255) COLLATE Khmer_100_CI_AS,
  description NVARCHAR(255) COLLATE Khmer_100_CI_AS,
  created_at TIMESTAMP,
  updated_at TIMESTAMP
);

create table products(
  id int primary key,
  name NVARCHAR(255) COLLATE Khmer_100_CI_AS,
  price float,
  description NVARCHAR(255) COLLATE Khmer_100_CI_AS,
  category_id int REFERENCES categories(id) on delete CASCADE,
  image_url NVARCHAR(255),
  created_at TIMESTAMP,
  updated_at TIMESTAMP
);

create table users(
  id int primary key,
  username NVARCHAR(255) COLLATE Khmer_100_CI_AS,
  email NVARCHAR(255),
  password NVARCHAR(255),
  created_at TIMESTAMP,
  updated_at TIMESTAMP
);

create table reset_password(
  id int primary key,
  email NVARCHAR(255),
  otp NVARCHAR(255),
  expire_time TIMESTAMP,
  created_at TIMESTAMP,
  updated_at TIMESTAMP
);


-- =========================
-- INSERT CATEGORIES
-- =========================
INSERT INTO categories (id, name, description, created_at, updated_at) VALUES
(1, N'Electronics', N'Devices and gadgets', GETDATE(), GETDATE()),
(2, N'Clothing', N'Fashion and apparel', GETDATE(), GETDATE()),
(3, N'Books', N'Printed and digital books', GETDATE(), GETDATE()),
(4, N'Home & Kitchen', N'Household items', GETDATE(), GETDATE()),
(5, N'Sports', N'Sport equipment and gear', GETDATE(), GETDATE()),
(6, N'Beauty', N'Beauty and personal care', GETDATE(), GETDATE()),
(7, N'Toys', N'Toys and games', GETDATE(), GETDATE()),
(8, N'Automotive', N'Car accessories', GETDATE(), GETDATE());

-- =========================
-- INSERT PRODUCTS
-- =========================
INSERT INTO products (id, name, price, description, category_id, image_url, created_at, updated_at) VALUES
(1, N'iPhone 15', 999.99, N'Latest Apple smartphone', 1, N'https://example.com/iphone15.jpg', GETDATE(), GETDATE()),
(2, N'Samsung Galaxy S24', 899.99, N'Flagship Android phone', 1, N'https://example.com/s24.jpg', GETDATE(), GETDATE()),
(3, N'MacBook Pro', 1999.99, N'Apple laptop 14 inch', 1, N'https://example.com/macbook.jpg', GETDATE(), GETDATE()),
(4, N'T-Shirt', 19.99, N'Cotton T-shirt', 2, N'https://example.com/tshirt.jpg', GETDATE(), GETDATE()),
(5, N'Jeans', 49.99, N'Denim blue jeans', 2, N'https://example.com/jeans.jpg', GETDATE(), GETDATE()),
(6, N'Java Programming', 39.99, N'Learn Java book', 3, N'https://example.com/java.jpg', GETDATE(), GETDATE()),
(7, N'Cookbook', 29.99, N'Recipes for beginners', 3, N'https://example.com/cookbook.jpg', GETDATE(), GETDATE()),
(8, N'Blender', 79.99, N'Kitchen blender 500W', 4, N'https://example.com/blender.jpg', GETDATE(), GETDATE()),
(9, N'Vacuum Cleaner', 149.99, N'Powerful vacuum cleaner', 4, N'https://example.com/vacuum.jpg', GETDATE(), GETDATE()),
(10, N'Football', 25.00, N'Standard size football', 5, N'https://example.com/football.jpg', GETDATE(), GETDATE()),
(11, N'Basketball', 30.00, N'Indoor basketball', 5, N'https://example.com/basketball.jpg', GETDATE(), GETDATE()),
(12, N'Face Wash', 12.50, N'Gentle skin cleanser', 6, N'https://example.com/facewash.jpg', GETDATE(), GETDATE()),
(13, N'Lipstick', 15.00, N'Red matte lipstick', 6, N'https://example.com/lipstick.jpg', GETDATE(), GETDATE()),
(14, N'Lego Set', 59.99, N'Creative building blocks', 7, N'https://example.com/lego.jpg', GETDATE(), GETDATE()),
(15, N'Remote Car', 45.00, N'RC racing car', 7, N'https://example.com/rccar.jpg', GETDATE(), GETDATE()),
(16, N'Car Vacuum', 35.00, N'Portable car vacuum', 8, N'https://example.com/carvac.jpg', GETDATE(), GETDATE()),
(17, N'Car Phone Holder', 10.00, N'Universal phone mount', 8, N'https://example.com/holder.jpg', GETDATE(), GETDATE()),
(18, N'Headphones', 120.00, N'Noise cancelling headphones', 1, N'https://example.com/headphones.jpg', GETDATE(), GETDATE()),
(19, N'Smart Watch', 250.00, N'Fitness smart watch', 1, N'https://example.com/watch.jpg', GETDATE(), GETDATE()),
(20, N'Air Fryer', 99.99, N'Oil-free air fryer', 4, N'https://example.com/airfryer.jpg', GETDATE(), GETDATE());

-- =========================
-- INSERT USERS
-- =========================
INSERT INTO users (id, username, email, password, created_at, updated_at) VALUES
(1, N'admin', N'admin@example.com', N'admin123', GETDATE(), GETDATE()),
(2, N'visal', N'visal@example.com', N'password123', GETDATE(), GETDATE()),
(3, N'john', N'john@example.com', N'johnpass', GETDATE(), GETDATE()),
(4, N'sara', N'sara@example.com', N'sarapass', GETDATE(), GETDATE()),
(5, N'mike', N'mike@example.com', N'mikepass', GETDATE(), GETDATE()),
(6, N'linda', N'linda@example.com', N'lindapass', GETDATE(), GETDATE()),
(7, N'david', N'david@example.com', N'davidpass', GETDATE(), GETDATE()),
(8, N'emma', N'emma@example.com', N'emmapass', GETDATE(), GETDATE()),
(9, N'kevin', N'kevin@example.com', N'kevinpass', GETDATE(), GETDATE()),
(10, N'alex', N'alex@example.com', N'alexpass', GETDATE(), GETDATE());
