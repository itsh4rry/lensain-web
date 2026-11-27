-- Skema tabel Lensa.in untuk Managed MySQL Cloud (Railway / Aiven / TiDB)
-- Jalankan langsung di database yang disediakan penyedia hosting (misal: railway atau defaultdb).
-- Katalog 50 produk & gambar akan otomatis ter-seed saat aplikasi pertama kali dibuka.

CREATE TABLE IF NOT EXISTS users (
  id BIGINT PRIMARY KEY AUTO_INCREMENT, full_name VARCHAR(120) NOT NULL,
  email VARCHAR(190) NOT NULL UNIQUE, phone VARCHAR(30) NOT NULL,
  password_hash VARCHAR(100) NOT NULL, role VARCHAR(20) NOT NULL DEFAULT 'CUSTOMER',
  is_active BOOLEAN NOT NULL DEFAULT TRUE, created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS categories (
  id BIGINT PRIMARY KEY AUTO_INCREMENT, name VARCHAR(150) NOT NULL,
  slug VARCHAR(150) NOT NULL UNIQUE, description TEXT,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

INSERT IGNORE INTO categories (id,name,slug,description) VALUES
  (1,'Kacamata Pria','kacamata-pria','Frame dan eyewear untuk gaya pria.'),
  (2,'Kacamata Wanita','kacamata-wanita','Pilihan frame modern untuk wanita.'),
  (3,'Kacamata Unisex','kacamata-unisex','Desain serbaguna untuk semua gaya.'),
  (4,'Sunglasses','sunglasses','Kacamata hitam untuk aktivitas luar ruang.'),
  (5,'Blue Light Glasses','blue-light-glasses','Eyewear untuk kenyamanan saat menggunakan layar.'),
  (6,'Aksesoris','aksesoris','Kotak kacamata, pembersih lensa, microfiber, dan rantai eyewear.');

CREATE TABLE IF NOT EXISTS products (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  category_id BIGINT NOT NULL, sku VARCHAR(64) NOT NULL UNIQUE,
  slug VARCHAR(200) NOT NULL UNIQUE,
  name VARCHAR(180) NOT NULL, description TEXT, frame_shape VARCHAR(60),
  frame_material VARCHAR(80), frame_color VARCHAR(60), lens_type VARCHAR(80),
  price DECIMAL(12,2) NOT NULL, compare_at_price DECIMAL(12,2),
  stock_quantity INT NOT NULL DEFAULT 0, is_featured BOOLEAN NOT NULL DEFAULT FALSE,
  is_active BOOLEAN NOT NULL DEFAULT TRUE, created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY(category_id) REFERENCES categories(id)
);

CREATE TABLE IF NOT EXISTS product_images (
  id BIGINT PRIMARY KEY AUTO_INCREMENT, product_id BIGINT NOT NULL, image_path VARCHAR(500) NOT NULL,
  alt_text VARCHAR(180), sort_order INT NOT NULL DEFAULT 0, is_primary BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY(product_id) REFERENCES products(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS product_variants (
  id BIGINT PRIMARY KEY AUTO_INCREMENT, product_id BIGINT NOT NULL,
  variant_sku VARCHAR(80), color_name VARCHAR(100), size_label VARCHAR(100), lens_option VARCHAR(100),
  additional_price DECIMAL(12,2) NOT NULL DEFAULT 0, stock_quantity INT NOT NULL DEFAULT 0,
  is_active BOOLEAN NOT NULL DEFAULT TRUE, FOREIGN KEY(product_id) REFERENCES products(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS addresses (
  id BIGINT PRIMARY KEY AUTO_INCREMENT, user_id BIGINT NOT NULL, recipient_name VARCHAR(120) NOT NULL,
  phone VARCHAR(30) NOT NULL, address_line VARCHAR(255) NOT NULL, district VARCHAR(100),
  city VARCHAR(100) NOT NULL, province VARCHAR(100) NOT NULL, postal_code VARCHAR(15) NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY(user_id) REFERENCES users(id)
);

CREATE TABLE IF NOT EXISTS orders (
  id BIGINT PRIMARY KEY AUTO_INCREMENT, order_number VARCHAR(32) NOT NULL UNIQUE,
  user_id BIGINT NOT NULL, address_id BIGINT, recipient_name VARCHAR(120) NOT NULL,
  recipient_phone VARCHAR(30) NOT NULL, shipping_address VARCHAR(600) NOT NULL,
  shipping_method VARCHAR(80) NOT NULL, payment_method VARCHAR(60) NOT NULL,
  subtotal DECIMAL(12,2) NOT NULL, discount_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
  shipping_cost DECIMAL(12,2) NOT NULL DEFAULT 0, grand_total DECIMAL(12,2) NOT NULL,
  order_status VARCHAR(40) NOT NULL DEFAULT 'PENDING_PAYMENT', payment_status VARCHAR(40) NOT NULL DEFAULT 'UNPAID',
  payment_proof_path VARCHAR(500) NULL, payment_proof_uploaded_at TIMESTAMP NULL,
  customer_note VARCHAR(500), created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY(user_id) REFERENCES users(id), FOREIGN KEY(address_id) REFERENCES addresses(id)
);

CREATE TABLE IF NOT EXISTS order_items (
  id BIGINT PRIMARY KEY AUTO_INCREMENT, order_id BIGINT NOT NULL, product_id BIGINT NOT NULL,
  variant_id BIGINT NULL, product_name VARCHAR(180) NOT NULL, sku_snapshot VARCHAR(80) NOT NULL,
  variant_snapshot VARCHAR(255), unit_price DECIMAL(12,2) NOT NULL, quantity INT NOT NULL,
  line_total DECIMAL(12,2) NOT NULL, FOREIGN KEY(order_id) REFERENCES orders(id) ON DELETE CASCADE,
  FOREIGN KEY(product_id) REFERENCES products(id)
);
