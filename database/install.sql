-- CÁ’S HOA - Khởi tạo cơ sở dữ liệu mới, UTF-8.
-- Chỉ import một lần trên cơ sở dữ liệu sạch.
SET NAMES utf8mb4;

-- ===== schema.sql =====
-- CÁ'S HOA | Đồ án Lập trình Web - TDTU | Yêu cầu 2
-- MySQL 8.0+, mã UTF-8; mở bằng phpMyAdmin hoặc mysql CLI.
CREATE DATABASE IF NOT EXISTS cas_hoa CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE cas_hoa;
CREATE TABLE IF NOT EXISTS roles (
  role_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(50) NOT NULL UNIQUE,
  description VARCHAR(255)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS users (
  user_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  role_id INT UNSIGNED NOT NULL,
  full_name VARCHAR(120) NOT NULL,
  email VARCHAR(150) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  phone VARCHAR(20),
  status VARCHAR(30) NOT NULL DEFAULT 'active',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (role_id) REFERENCES roles(role_id),
  INDEX idx_users_phone(phone)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS customers (
  customer_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id INT UNSIGNED NULL UNIQUE,
  full_name VARCHAR(120) NOT NULL,
  phone VARCHAR(20) NOT NULL,
  email VARCHAR(150),
  address VARCHAR(255),
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(user_id),
  INDEX idx_customers_phone(phone)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS categories (
  category_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  slug VARCHAR(120) UNIQUE,
  status VARCHAR(30) NOT NULL DEFAULT 'active'
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS tones (
  tone_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(80) NOT NULL,
  hex_code VARCHAR(10),
  status VARCHAR(30) NOT NULL DEFAULT 'active'
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS occasions (
  occasion_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  status VARCHAR(30) NOT NULL DEFAULT 'active'
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS products (
  product_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  category_id INT UNSIGNED,
  tone_id INT UNSIGNED,
  occasion_id INT UNSIGNED,
  sku VARCHAR(50) NOT NULL UNIQUE,
  slug VARCHAR(190) NOT NULL UNIQUE,
  name VARCHAR(180) NOT NULL,
  product_type VARCHAR(30) NOT NULL,
  price DECIMAL(12,2) NOT NULL,
  description TEXT,
  composition TEXT,
  image VARCHAR(255),
  featured TINYINT(1) NOT NULL DEFAULT 0,
  today TINYINT(1) NOT NULL DEFAULT 0,
  status VARCHAR(30) NOT NULL DEFAULT 'active',
  FOREIGN KEY (category_id) REFERENCES categories(category_id),
  FOREIGN KEY (tone_id) REFERENCES tones(tone_id),
  FOREIGN KEY (occasion_id) REFERENCES occasions(occasion_id),
  INDEX idx_products_catalog(status,product_type,price),
  CONSTRAINT chk_product_price CHECK(price >= 0)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS wrapping_colors (
  color_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(80) NOT NULL,
  hex_code VARCHAR(10),
  status VARCHAR(30) NOT NULL DEFAULT 'active'
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS product_wrapping (
  product_id INT UNSIGNED NOT NULL,
  color_id INT UNSIGNED NOT NULL,
  PRIMARY KEY(product_id,color_id),
  FOREIGN KEY(product_id) REFERENCES products(product_id),
  FOREIGN KEY(color_id) REFERENCES wrapping_colors(color_id)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS orders (
  order_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  customer_id INT UNSIGNED NOT NULL,
  order_code VARCHAR(40) NOT NULL UNIQUE,
  recipient_name VARCHAR(120) NOT NULL,
  recipient_phone VARCHAR(20) NOT NULL,
  delivery_method VARCHAR(30) NOT NULL,
  delivery_address VARCHAR(255),
  receive_date DATE NOT NULL,
  receive_time VARCHAR(50),
  payment_method VARCHAR(30) NOT NULL DEFAULT 'cod',
  payment_status VARCHAR(30) NOT NULL DEFAULT 'unpaid',
  order_status VARCHAR(40) NOT NULL DEFAULT 'pending_confirmation',
  card_message TEXT,
  order_note TEXT,
  subtotal DECIMAL(12,2) NOT NULL,
  shipping_fee DECIMAL(12,2) NOT NULL DEFAULT 0,
  total_amount DECIMAL(12,2) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
  INDEX idx_orders_recipient_phone(recipient_phone),
  INDEX idx_orders_created(created_at),
  CONSTRAINT chk_order_money CHECK(subtotal >= 0 AND total_amount >= 0 AND shipping_fee >= 0)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS order_items (
  order_item_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  order_id INT UNSIGNED NOT NULL,
  product_id INT UNSIGNED NOT NULL,
  quantity INT UNSIGNED NOT NULL,
  unit_price DECIMAL(12,2) NOT NULL,
  line_total DECIMAL(12,2) NOT NULL,
  FOREIGN KEY (order_id) REFERENCES orders(order_id),
  FOREIGN KEY (product_id) REFERENCES products(product_id),
  CONSTRAINT chk_order_item_qty CHECK(quantity > 0)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS deliveries (
  delivery_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  order_id INT UNSIGNED NOT NULL,
  delivery_status VARCHAR(40) NOT NULL DEFAULT 'not_delivered',
  scheduled_at DATETIME,
  fee DECIMAL(12,2) NOT NULL DEFAULT 0,
  note VARCHAR(255),
  FOREIGN KEY (order_id) REFERENCES orders(order_id)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS refunds (
  refund_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  order_id INT UNSIGNED NOT NULL,
  amount DECIMAL(12,2) NOT NULL,
  reason VARCHAR(255),
  status VARCHAR(30) NOT NULL DEFAULT 'requested',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (order_id) REFERENCES orders(order_id)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS inventory_items (
  item_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  item_type VARCHAR(30) NOT NULL,
  name VARCHAR(150) NOT NULL,
  unit VARCHAR(30) NOT NULL,
  quantity DECIMAL(12,2) NOT NULL DEFAULT 0,
  min_quantity DECIMAL(12,2) NOT NULL DEFAULT 0,
  unit_cost DECIMAL(12,2) NOT NULL DEFAULT 0,
  status VARCHAR(30) NOT NULL DEFAULT 'active'
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS inventory_transactions (
  transaction_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  item_id INT UNSIGNED NOT NULL,
  user_id INT UNSIGNED NULL,
  transaction_type VARCHAR(20) NOT NULL,
  quantity DECIMAL(12,2) NOT NULL,
  note VARCHAR(255),
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (item_id) REFERENCES inventory_items(item_id),
  FOREIGN KEY (user_id) REFERENCES users(user_id)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS news (
  news_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id INT UNSIGNED NULL,
  title VARCHAR(200) NOT NULL,
  slug VARCHAR(220) NOT NULL UNIQUE,
  thumbnail VARCHAR(255),
  summary VARCHAR(500),
  content LONGTEXT NOT NULL,
  status VARCHAR(30) NOT NULL DEFAULT 'draft',
  published_at DATETIME,
  FOREIGN KEY (user_id) REFERENCES users(user_id)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS contacts (
  contact_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  customer_id INT UNSIGNED NULL,
  name VARCHAR(120) NOT NULL,
  phone VARCHAR(20) NOT NULL,
  subject VARCHAR(120) NOT NULL,
  message TEXT NOT NULL,
  status VARCHAR(30) NOT NULL DEFAULT 'new',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
) ENGINE=InnoDB;


-- ===== seed.sql =====
USE cas_hoa;
INSERT IGNORE INTO roles(role_id,name,description) VALUES
(1,'customer','Khách hàng'),(2,'staff','Nhân viên'),(3,'admin','Quản trị viên');
INSERT IGNORE INTO categories(category_id,name,slug) VALUES
(1,'Hoa ly','hoa-ly'),(2,'Lily','lily'),(3,'Hoa hồng','hoa-hong'),(4,'Cẩm tú cầu','cam-tu-cau'),(5,'Phi yến','phi-yen');
INSERT IGNORE INTO tones(tone_id,name,hex_code) VALUES
(1,'Xanh','#79B9AF'),(2,'Hồng','#E9A9C2'),(3,'Đỏ','#C54A4A'),(4,'Tím','#926DA4');
INSERT IGNORE INTO occasions(occasion_id,name) VALUES
(1,'Tặng người thương'),(2,'Sinh nhật'),(3,'Chúc mừng'),(4,'Kỷ niệm');
-- Sản phẩm được nhập từ assets/js/products.js của bản yêu cầu 1.
INSERT IGNORE INTO products(product_id,category_id,tone_id,occasion_id,sku,slug,name,product_type,price,description,composition,image,featured,today,status) VALUES
(1,1,1,1,'IG-LAM-TINH-400','lam-tinh','Lam tinh','bouquet',400000,'Một bó hoa mang sắc xanh dịu, phù hợp cho những lời nhắn nhẹ nhàng và tinh tế.','Hoa ly phối cùng hoa lá theo mùa. Màu và kích thước có thể thay đổi nhẹ theo từng đợt hoa.','assets/images/lam-tinh.png',1,1,'active'),
(2,1,2,2,'IG-GARDEN-380','garden','Garden','bouquet',380000,'Bó hoa mang cảm giác như một khu vườn nhỏ, mềm mại và tự nhiên.','Hoa ly và hoa lá theo mùa. Màu hoa ly có thể đậm hoặc nhạt khác nhau tuỳ đợt hoa.','assets/images/garden.png',1,1,'active'),
(3,1,2,3,'IG-HOA-LY-350','hoa-ly','Hoa ly','bouquet',350000,'Bó hoa ly nữ tính, tươi sáng và dễ tặng trong nhiều dịp.','Hoa ly phối lá. Sắc độ hoa thay đổi tự nhiên theo từng đợt.','assets/images/hoa-ly.png',1,1,'active'),
(4,1,1,4,'IG-LY-XANH-370','ly-xanh','Ly xanh','bouquet',370000,'Tông xanh mát và lạ mắt, thích hợp cho người yêu những gam màu dịu.','Bó có khoảng 3–5 bông ly tuỳ kích thước hoa ở thời điểm thực hiện.','assets/images/ly-xanh.png',1,1,'active'),
(5,2,1,2,'IG-LILY-310','lily','Lily','bouquet',310000,'Mẫu lily trẻ trung với cách gói tối giản, giữ trọng tâm ở sắc hoa.','Lily và hoa lá theo mùa.','assets/images/lily.png',0,0,'active'),
(6,3,3,1,'IG-MOT-BO-HOA-390','mot-bo-hoa-mot-lan-duoc-nho-den','Một bó hoa, một lần được nhớ đến','bouquet',390000,'Sắc đỏ sâu và ấm dành cho một lời nhắn có chủ ý.','Hoa hồng phối hoa lá theo mùa.','assets/images/mot-bo-hoa.png',0,0,'active'),
(7,4,1,3,'IG-CAM-TU-CAU-450','cam-tu-cau','Cẩm tú cầu','bouquet',450000,'Bó cẩm tú cầu đầy đặn, thanh lịch với tông xanh dịu.','Cẩm tú cầu và lá phụ theo mùa.','assets/images/cam-tu-cau.png',0,0,'active'),
(8,5,4,4,'IG-PHI-YEN-370','phi-yen','Phi yến','bouquet',370000,'Phi yến tạo dáng cao, thanh thoát và có nhiều khoảng thở.','Phi yến phối hoa lá theo mùa.','assets/images/phi-yen.png',0,0,'active'),
(9,3,4,1,'IG-SON-SAC-290','son-sac-thuy-chung','Son sắc thuỷ chung','bouquet',290000,'Một lựa chọn nhỏ gọn với sắc tím trầm, phù hợp cho những dịp giản dị.','Hoa hồng phối hoa lá theo mùa.','assets/images/son-sac-thuy-chung.png',0,0,'active'),
(10,4,1,3,'GH-AN-NHIEN-420','gio-hoa-an-nhien','Giỏ hoa An Nhiên','basket',420000,'Giỏ hoa xanh dịu, gọn gàng và thanh lịch cho những lời chúc nhẹ nhàng.','Cẩm tú cầu và hoa lá theo mùa.','assets/images/cam-tu-cau.png',0,1,'active'),
(11,1,2,2,'GH-DIU-DANG-390','gio-hoa-diu-dang','Giỏ hoa Dịu Dàng','basket',390000,'Giỏ hoa tông hồng mềm mại, phù hợp sinh nhật và những dịp chúc mừng.','Hoa ly phối hoa lá theo mùa.','assets/images/garden.png',0,0,'active');
INSERT IGNORE INTO news(slug,title,summary,thumbnail,content,status,published_at) VALUES
('chon-hoa-theo-mau','Chọn hoa theo màu sắc và cảm xúc','Tông xanh, hồng, đỏ hay tím tạo nên những sắc thái khác nhau cho món quà.','assets/images/lam-tinh.png','Màu sắc là một trong những yếu tố đầu tiên tạo cảm giác cho món quà. Tông xanh gợi cảm giác dịu và bình yên; tông hồng tạo sự ấm áp; đỏ mang cảm xúc trực diện còn tím có nét trầm và tinh tế.','published','2026-09-18 08:00:00'),
('viet-thiep-ngan','Viết gì trên một tấm thiệp ngắn?','Một lời nhắn không cần dài. Điều quan trọng là đúng người và đúng dịp.','assets/images/garden.png','Thiệp đi cùng hoa không cần dài. Hãy bắt đầu từ dịp tặng, giữ một ý chính và ký tên khi cần. Một câu đúng ngữ cảnh thường có giá trị hơn một đoạn quá cầu kỳ.','published','2026-09-12 08:00:00'),
('giu-hoa-tuoi-lau','Giữ hoa tươi lâu hơn sau khi nhận','Một vài thao tác khi cắm và thay nước giúp hoa tươi lâu.','assets/images/cam-tu-cau.png','Chuẩn bị bình sạch, dùng nước mới và loại bỏ lá nằm dưới mặt nước. Thay nước định kỳ, cắt lại gốc cành và tránh đặt hoa gần nắng gắt, nguồn nhiệt mạnh.','published','2026-09-05 08:00:00'),
('hoa-sinh-nhat','Gợi ý chọn hoa sinh nhật theo tính cách','Chọn mẫu hoa theo tính cách của người nhận.','assets/images/hoa-ly.png','Người thích tối giản phù hợp với ít loại hoa và màu dịu. Người thích nổi bật có thể chọn các tông rõ và bó nhiều lớp. Người yêu thiên nhiên có thể thích các mẫu phối nhiều lá.','published','2026-08-30 08:00:00'),
('hoa-chuc-mung','Hoa chúc mừng nên chọn bó hay giỏ?','Bó hoa linh hoạt; giỏ hoa thuận tiện trưng bày.','assets/images/mot-bo-hoa.png','Bó hoa dễ cầm và phù hợp tặng trực tiếp. Giỏ hoa cố định, tiện đặt trên bàn hoặc văn phòng. Hãy cân nhắc địa điểm người nhận trước khi lựa chọn.','published','2026-08-24 08:00:00'),
('chon-hoa-ky-niem','Một bó hoa cho ngày kỷ niệm','Chọn hoa có ý nghĩa riêng với người nhận.','assets/images/phi-yen.png','Một bó hoa không cần quá lớn nếu gắn với kỷ niệm của hai người. Hãy chọn màu hoặc loài hoa có ý nghĩa, thêm lời nhắn gợi nhớ và giữ tổng thể vừa đủ.','published','2026-08-16 08:00:00');


-- ===== migrations/001_auth.php.sql =====
-- Chạy sau schema.sql. Thực thi nhiều lần không gây mất dữ liệu.
USE cas_hoa;
INSERT IGNORE INTO roles(role_id,name,description) VALUES (4,'owner','Chủ sở hữu');
CREATE TABLE IF NOT EXISTS password_resets(
 reset_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 user_id INT UNSIGNED NOT NULL,
 token_hash CHAR(64) NOT NULL UNIQUE,
 expires_at DATETIME NOT NULL,
 consumed_at DATETIME NULL,
 created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY(user_id) REFERENCES users(user_id) ON DELETE CASCADE,
 INDEX idx_reset_user(user_id)
) ENGINE=InnoDB;


-- ===== migrations/002_inventory_seed.sql =====
-- CÁ'S HOA inventory data from static admin prototype; import after schema.
USE cas_hoa;
INSERT IGNORE INTO inventory_items(item_id,item_type,name,unit,quantity,min_quantity,unit_cost,status) VALUES
(1,'flower','Hoa hồng đỏ','cành',34,18,12000,'active'),
(2,'flower','Hoa ly trắng','cành',9,12,22000,'active'),
(3,'flower','Cẩm tú cầu xanh','bông',7,10,38000,'active'),
(4,'flower','Phi yến tím','cành',16,10,18000,'active'),
(5,'flower','Baby trắng','bó',12,6,55000,'active'),
(6,'accessory','Giấy gói kraft','tờ',45,20,5000,'active'),
(7,'accessory','Giấy gói kem','tờ',18,20,6500,'active'),
(8,'accessory','Ruy băng lụa','cuộn',11,5,28000,'active'),
(9,'accessory','Thiệp CÁ''S HOA','cái',62,25,2500,'active'),
(10,'accessory','Túi đựng hoa','cái',26,15,9000,'active');


-- ===== migrations/003_admin_ops.sql =====
-- CÁ'S HOA | Migration 003 — Admin Operations (TV3: ADM-02..ADM-06)
-- Chạy SAU schema.sql, seed.sql, 001_auth.php.sql, 002_inventory_seed.sql.
-- Tăng dần, chạy lại nhiều lần không lỗi và không xoá dữ liệu (MySQL 8.0+ và MariaDB 10.4+).
-- Cột mới được thêm qua information_schema + PREPARE vì MySQL 8 không hỗ trợ ADD COLUMN IF NOT EXISTS.
USE cas_hoa;
SET @db := DATABASE();

-- ---------------------------------------------------------------- Kho (ADM-03)
SET @q := IF((SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=@db AND table_name='inventory_items' AND column_name='category')=0,
  'ALTER TABLE inventory_items ADD COLUMN category VARCHAR(30) NOT NULL DEFAULT ''phu_kien'' AFTER item_type', 'DO 0');
PREPARE st FROM @q; EXECUTE st; DEALLOCATE PREPARE st;
SET @q := IF((SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=@db AND table_name='inventory_items' AND column_name='updated_at')=0,
  'ALTER TABLE inventory_items ADD COLUMN updated_at DATETIME NULL', 'DO 0');
PREPARE st FROM @q; EXECUTE st; DEALLOCATE PREPARE st;
-- Phân nhóm dữ liệu kho mẫu (chỉ sửa dòng còn giá trị mặc định)
UPDATE inventory_items SET category='hoa' WHERE item_type='flower' AND category='phu_kien';
UPDATE inventory_items SET category='giay_goi' WHERE item_type='accessory' AND category='phu_kien' AND name LIKE 'Giấy gói%';
UPDATE inventory_items SET category='no' WHERE item_type='accessory' AND category='phu_kien' AND (name LIKE 'Ruy băng%' OR name LIKE 'Nơ%');
-- Không cho tồn âm ở mức CSDL (bổ sung cho kiểm tra trong PHP)
SET @q := IF((SELECT COUNT(*) FROM information_schema.check_constraints WHERE constraint_schema=@db AND constraint_name='chk_inventory_qty_nonneg')=0,
  'ALTER TABLE inventory_items ADD CONSTRAINT chk_inventory_qty_nonneg CHECK (quantity >= 0 AND min_quantity >= 0 AND unit_cost >= 0)', 'DO 0');
PREPARE st FROM @q; EXECUTE st; DEALLOCATE PREPARE st;

SET @q := IF((SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=@db AND table_name='inventory_transactions' AND column_name='quantity_before')=0,
  'ALTER TABLE inventory_transactions ADD COLUMN quantity_before DECIMAL(12,2) NULL AFTER quantity, ADD COLUMN quantity_after DECIMAL(12,2) NULL AFTER quantity_before', 'DO 0');
PREPARE st FROM @q; EXECUTE st; DEALLOCATE PREPARE st;
SET @q := IF((SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=@db AND table_name='inventory_transactions' AND column_name='request_token')=0,
  'ALTER TABLE inventory_transactions ADD COLUMN request_token CHAR(32) NULL, ADD UNIQUE KEY uq_inventory_request (request_token), ADD INDEX idx_inventory_tx_created (created_at)', 'DO 0');
PREPARE st FROM @q; EXECUTE st; DEALLOCATE PREPARE st;

-- ---------------------------------------------------------------- Sản phẩm & hình ảnh (ADM-02)
CREATE TABLE IF NOT EXISTS product_images (
  image_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  product_id INT UNSIGNED NOT NULL,
  path VARCHAR(255) NOT NULL,
  alt VARCHAR(180),
  sort_order INT NOT NULL DEFAULT 0,
  is_primary TINYINT(1) NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE,
  INDEX idx_product_images (product_id, sort_order)
) ENGINE=InnoDB;
-- Ảnh hiện có của mỗi sản phẩm trở thành ảnh đại diện
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,p.image,p.name,0,1 FROM products p
WHERE p.image IS NOT NULL AND p.image<>'' AND NOT EXISTS (SELECT 1 FROM product_images i WHERE i.product_id=p.product_id);

-- ---------------------------------------------------------------- Giấy gói (ADM-05)
SET @q := IF((SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=@db AND table_name='wrapping_colors' AND column_name='surcharge')=0,
  'ALTER TABLE wrapping_colors ADD COLUMN surcharge DECIMAL(12,2) NOT NULL DEFAULT 0, ADD COLUMN image VARCHAR(255) NULL, ADD COLUMN sort_order INT NOT NULL DEFAULT 0', 'DO 0');
PREPARE st FROM @q; EXECUTE st; DEALLOCATE PREPARE st;
INSERT IGNORE INTO wrapping_colors(color_id,name,hex_code,status,surcharge,sort_order) VALUES
 (1,'Kem sữa','#EDE3D4','active',0,1),
 (2,'Xanh olive','#8FA18A','active',0,2),
 (3,'Hồng nude','#DDB4AE','active',10000,3),
 (4,'Đen than','#303633','inactive',15000,4);
-- Gán mặc định 3 màu đang dùng cho các sản phẩm mẫu chưa có cấu hình giấy gói
INSERT IGNORE INTO product_wrapping(product_id,color_id)
SELECT p.product_id,w.color_id FROM products p JOIN wrapping_colors w ON w.color_id IN (1,2,3)
WHERE p.product_id<=11 AND NOT EXISTS (SELECT 1 FROM product_wrapping x WHERE x.product_id=p.product_id);

-- ---------------------------------------------------------------- Danh mục khám phá trang chủ (ADM-05)
CREATE TABLE IF NOT EXISTS discovery_groups (
  group_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  slug VARCHAR(120) NOT NULL UNIQUE,
  title VARCHAR(80) NOT NULL,
  subtitle VARCHAR(60),
  image VARCHAR(255) NOT NULL,
  filter_type VARCHAR(20) NOT NULL,
  filter_id INT UNSIGNED NULL,
  filter_value VARCHAR(30) NULL,
  sort_order INT NOT NULL DEFAULT 0,
  status VARCHAR(20) NOT NULL DEFAULT 'active',
  updated_at DATETIME NULL,
  INDEX idx_discovery_order (status, sort_order)
) ENGINE=InnoDB;
INSERT IGNORE INTO discovery_groups(group_id,slug,title,subtitle,image,filter_type,filter_id,filter_value,sort_order,status) VALUES
 (1,'sinh-nhat','Sinh nhật','Theo dịp','assets/images/garden.png','occasion',2,NULL,1,'active'),
 (2,'nguoi-thuong','Người thương','Theo cảm xúc','assets/images/mot-bo-hoa.png','occasion',1,NULL,2,'active'),
 (3,'xanh-diu','Xanh dịu','Theo tone màu','assets/images/ly-xanh.png','tone',1,NULL,3,'active'),
 (4,'ky-niem','Kỷ niệm','Theo dịp','assets/images/phi-yen.png','occasion',4,NULL,4,'active');

-- ---------------------------------------------------------------- Giao hàng & hoàn tiền (ADM-04)
CREATE TABLE IF NOT EXISTS delivery_events (
  event_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  delivery_id INT UNSIGNED NOT NULL,
  from_status VARCHAR(40) NOT NULL,
  to_status VARCHAR(40) NOT NULL,
  actor_id INT UNSIGNED NULL,
  note VARCHAR(255),
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (delivery_id) REFERENCES deliveries(delivery_id),
  FOREIGN KEY (actor_id) REFERENCES users(user_id),
  INDEX idx_delivery_events (delivery_id, created_at)
) ENGINE=InnoDB;

SET @q := IF((SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=@db AND table_name='refunds' AND column_name='requested_by')=0,
  'ALTER TABLE refunds ADD COLUMN requested_by INT UNSIGNED NULL, ADD COLUMN reviewed_by INT UNSIGNED NULL, ADD COLUMN reviewed_at DATETIME NULL, ADD COLUMN reference VARCHAR(120) NULL, ADD COLUMN request_token CHAR(32) NULL, ADD UNIQUE KEY uq_refund_request (request_token), ADD CONSTRAINT fk_refund_requested_by FOREIGN KEY (requested_by) REFERENCES users(user_id), ADD CONSTRAINT fk_refund_reviewed_by FOREIGN KEY (reviewed_by) REFERENCES users(user_id)', 'DO 0');
PREPARE st FROM @q; EXECUTE st; DEALLOCATE PREPARE st;
CREATE TABLE IF NOT EXISTS refund_events (
  event_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  refund_id INT UNSIGNED NOT NULL,
  from_status VARCHAR(30) NULL,
  to_status VARCHAR(30) NOT NULL,
  actor_id INT UNSIGNED NULL,
  note VARCHAR(255),
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (refund_id) REFERENCES refunds(refund_id),
  FOREIGN KEY (actor_id) REFERENCES users(user_id),
  INDEX idx_refund_events (refund_id, created_at)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------- Cài đặt & nhật ký quản trị (ADM-06)
CREATE TABLE IF NOT EXISTS shop_settings (
  setting_key VARCHAR(60) PRIMARY KEY,
  setting_value VARCHAR(1000) NOT NULL DEFAULT '',
  updated_by INT UNSIGNED NULL,
  updated_at DATETIME NULL,
  FOREIGN KEY (updated_by) REFERENCES users(user_id)
) ENGINE=InnoDB;
INSERT IGNORE INTO shop_settings(setting_key,setting_value) VALUES
 ('shop_name','CÁ''S HOA'),
 ('hotline','0707309255'),
 ('email','hello@cashoa.vn'),
 ('address','126/13 đường số 17, Linh Xuân, Thủ Đức, TP.HCM'),
 ('opening_hours','08:00 - 20:00, từ thứ Hai đến Chủ nhật'),
 ('announcement','Có sẵn thiệp và túi · Shop xác nhận đơn sau khi nhận thông tin'),
 ('instagram','https://www.instagram.com/'),
 ('zalo','0707309255'),
 ('default_shipping_fee','30000');

CREATE TABLE IF NOT EXISTS admin_audit_log (
  log_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id INT UNSIGNED NULL,
  action VARCHAR(60) NOT NULL,
  entity_type VARCHAR(40) NOT NULL,
  entity_id VARCHAR(60),
  outcome VARCHAR(20) NOT NULL DEFAULT 'ok',
  detail TEXT,
  ip VARCHAR(45),
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(user_id),
  INDEX idx_audit_created (created_at),
  INDEX idx_audit_user (user_id, created_at)
) ENGINE=InnoDB;


-- ===== migrations/004_order_inventory_sessions.sql =====
-- CÁ'S HOA | Migration 004 — security sessions and recipe-driven stock (idempotent).
-- Run after 003_admin_ops.sql. Existing customer and inventory data is retained.
USE cas_hoa;
SET @schema := DATABASE();
SET @sql := IF(
 (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=@schema AND table_name='users' AND column_name='session_version')=0,
 'ALTER TABLE users ADD COLUMN session_version INT UNSIGNED NOT NULL DEFAULT 1',
 'DO 0'
);
PREPARE cas_stmt FROM @sql; EXECUTE cas_stmt; DEALLOCATE PREPARE cas_stmt;

CREATE TABLE IF NOT EXISTS product_recipes (
  product_id INT UNSIGNED NOT NULL,
  item_id INT UNSIGNED NOT NULL,
  quantity DECIMAL(12,2) NOT NULL,
  PRIMARY KEY (product_id,item_id),
  FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE,
  FOREIGN KEY (item_id) REFERENCES inventory_items(item_id),
  CONSTRAINT chk_recipe_qty_positive CHECK (quantity>0 AND quantity<=100000)
) ENGINE=InnoDB;

-- Snapshot of material quantities *actually consumed* per order, not current recipe.
-- UNIQUE(order_id,item_id) prevents duplicate deductions. restored_at makes returns idempotent.
CREATE TABLE IF NOT EXISTS order_inventory_usage (
  order_id INT UNSIGNED NOT NULL,
  item_id INT UNSIGNED NOT NULL,
  quantity DECIMAL(12,2) NOT NULL,
  consumed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  restored_at DATETIME NULL,
  actor_id INT UNSIGNED NULL,
  PRIMARY KEY (order_id,item_id),
  FOREIGN KEY (order_id) REFERENCES orders(order_id),
  FOREIGN KEY (item_id) REFERENCES inventory_items(item_id),
  FOREIGN KEY (actor_id) REFERENCES users(user_id),
  CONSTRAINT chk_usage_qty_positive CHECK (quantity>0)
) ENGINE=InnoDB;


-- ===== migrations/005_profit_cost_snapshot.sql =====
-- 005: Fixed cost snapshots for truthful historical gross-profit reporting.
-- Run only after migrations 001-004. Non-destructive and safe to repeat.
USE cas_hoa;
SET @db := DATABASE();
SET @sql := IF((SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=@db AND table_name='order_inventory_usage' AND column_name='unit_cost_snapshot')=0,
 'ALTER TABLE order_inventory_usage ADD COLUMN unit_cost_snapshot DECIMAL(12,2) NULL',
 'DO 0');
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;
SET @sql := IF((SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=@db AND table_name='order_inventory_usage' AND column_name='cost_amount_snapshot')=0,
 'ALTER TABLE order_inventory_usage ADD COLUMN cost_amount_snapshot DECIMAL(14,2) NULL',
 'DO 0');
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;
-- Existing usage remains NULL intentionally; never invent historical purchase prices.


-- ===== catalog.sql =====
-- CÁ'S HOA: REAL PRODUCT CATALOG FROM OWN SUPABASE PROJECT (READ-ONLY EXPORT)
-- Source: Supabase 'Cá's Hoa' project kbfcxsbibrtafkokhfev, public.products/public.product_images.
-- Snapshot: 2026-11-19 Asia/Ho_Chi_Minh. 35 PUBLISHED products, 55 public storage images.
-- Run AFTER database/schema.sql, seed.sql, and migrations 001-005.
-- Run scripts/download-cashoa-product-images.ps1 first for local/offline images.
-- Existing base 11 products are retained. Hidden products are NOT imported.
-- MySQL format has ONE category/tone/occasion per product. Selected labels are representative; full multi-tag data stays in Supabase.
-- Use a fresh demo DB. Never import into production Supabase.
SET NAMES utf8mb4;
USE cas_hoa;
START TRANSACTION;

-- Enrich categories. INSERT IGNORE protects existing slug values.
INSERT INTO categories(name,slug,status) SELECT 'Đồng tiền',CONCAT('cashoa-','dong-tien'),'active' WHERE NOT EXISTS (SELECT 1 FROM categories WHERE name='Đồng tiền');
INSERT INTO categories(name,slug,status) SELECT 'Hồng',CONCAT('cashoa-','hong'),'active' WHERE NOT EXISTS (SELECT 1 FROM categories WHERE name='Hồng');
INSERT INTO categories(name,slug,status) SELECT 'Hồng đỏ Ecu',CONCAT('cashoa-','hong-do-ecu'),'active' WHERE NOT EXISTS (SELECT 1 FROM categories WHERE name='Hồng đỏ Ecu');
INSERT INTO categories(name,slug,status) SELECT 'Hồng Julibee',CONCAT('cashoa-','julibee'),'active' WHERE NOT EXISTS (SELECT 1 FROM categories WHERE name='Hồng Julibee');
INSERT INTO categories(name,slug,status) SELECT 'Hồng kem dâu',CONCAT('cashoa-','hong-kem-dau'),'active' WHERE NOT EXISTS (SELECT 1 FROM categories WHERE name='Hồng kem dâu');
INSERT INTO categories(name,slug,status) SELECT 'Hồng ohara',CONCAT('cashoa-','hong-ohara'),'active' WHERE NOT EXISTS (SELECT 1 FROM categories WHERE name='Hồng ohara');
INSERT INTO categories(name,slug,status) SELECT 'Hồng Sophia',CONCAT('cashoa-','hong-sophia'),'active' WHERE NOT EXISTS (SELECT 1 FROM categories WHERE name='Hồng Sophia');
INSERT INTO categories(name,slug,status) SELECT 'Hướng dương',CONCAT('cashoa-','huong-duong'),'active' WHERE NOT EXISTS (SELECT 1 FROM categories WHERE name='Hướng dương');
INSERT INTO categories(name,slug,status) SELECT 'Lam tinh',CONCAT('cashoa-','lam-tinh'),'active' WHERE NOT EXISTS (SELECT 1 FROM categories WHERE name='Lam tinh');
INSERT INTO categories(name,slug,status) SELECT 'Ly kép',CONCAT('cashoa-','lily'),'active' WHERE NOT EXISTS (SELECT 1 FROM categories WHERE name='Ly kép');
INSERT INTO categories(name,slug,status) SELECT 'Phăng, cẩm chướng',CONCAT('cashoa-','phang-cam-chuong'),'active' WHERE NOT EXISTS (SELECT 1 FROM categories WHERE name='Phăng, cẩm chướng');
INSERT INTO categories(name,slug,status) SELECT 'Phi yến',CONCAT('cashoa-','phi-yen'),'active' WHERE NOT EXISTS (SELECT 1 FROM categories WHERE name='Phi yến');
INSERT INTO categories(name,slug,status) SELECT 'Pingpong',CONCAT('cashoa-','ping-pong'),'active' WHERE NOT EXISTS (SELECT 1 FROM categories WHERE name='Pingpong');
INSERT INTO categories(name,slug,status) SELECT 'Tú cầu',CONCAT('cashoa-','tu-cau'),'active' WHERE NOT EXISTS (SELECT 1 FROM categories WHERE name='Tú cầu');
INSERT INTO categories(name,slug,status) SELECT 'Tulip',CONCAT('cashoa-','tulip'),'active' WHERE NOT EXISTS (SELECT 1 FROM categories WHERE name='Tulip');

-- Enrich available tones and occasions only when missing.
INSERT INTO tones(name,status) SELECT 'Cam','active' WHERE NOT EXISTS (SELECT 1 FROM tones WHERE name='Cam');
INSERT INTO tones(name,status) SELECT 'Đen','active' WHERE NOT EXISTS (SELECT 1 FROM tones WHERE name='Đen');
INSERT INTO tones(name,status) SELECT 'Đỏ','active' WHERE NOT EXISTS (SELECT 1 FROM tones WHERE name='Đỏ');
INSERT INTO tones(name,status) SELECT 'Hồng','active' WHERE NOT EXISTS (SELECT 1 FROM tones WHERE name='Hồng');
INSERT INTO tones(name,status) SELECT 'Màu mix garden','active' WHERE NOT EXISTS (SELECT 1 FROM tones WHERE name='Màu mix garden');
INSERT INTO tones(name,status) SELECT 'Nâu','active' WHERE NOT EXISTS (SELECT 1 FROM tones WHERE name='Nâu');
INSERT INTO tones(name,status) SELECT 'Tím','active' WHERE NOT EXISTS (SELECT 1 FROM tones WHERE name='Tím');
INSERT INTO tones(name,status) SELECT 'Trắng','active' WHERE NOT EXISTS (SELECT 1 FROM tones WHERE name='Trắng');
INSERT INTO tones(name,status) SELECT 'Vàng','active' WHERE NOT EXISTS (SELECT 1 FROM tones WHERE name='Vàng');
INSERT INTO tones(name,status) SELECT 'Xanh Dương','active' WHERE NOT EXISTS (SELECT 1 FROM tones WHERE name='Xanh Dương');
INSERT INTO tones(name,status) SELECT 'Xanh lá','active' WHERE NOT EXISTS (SELECT 1 FROM tones WHERE name='Xanh lá');
INSERT INTO occasions(name,status) SELECT 'Cảm ơn','active' WHERE NOT EXISTS (SELECT 1 FROM occasions WHERE name='Cảm ơn');
INSERT INTO occasions(name,status) SELECT 'Khai trương','active' WHERE NOT EXISTS (SELECT 1 FROM occasions WHERE name='Khai trương');
INSERT INTO occasions(name,status) SELECT 'Kỷ niệm','active' WHERE NOT EXISTS (SELECT 1 FROM occasions WHERE name='Kỷ niệm');
INSERT INTO occasions(name,status) SELECT 'Sinh nhật','active' WHERE NOT EXISTS (SELECT 1 FROM occasions WHERE name='Sinh nhật');
INSERT INTO occasions(name,status) SELECT 'Tỏ tình','active' WHERE NOT EXISTS (SELECT 1 FROM occasions WHERE name='Tỏ tình');
INSERT INTO occasions(name,status) SELECT 'Tốt nghiệp','active' WHERE NOT EXISTS (SELECT 1 FROM occasions WHERE name='Tốt nghiệp');
INSERT INTO occasions(name,status) SELECT 'Xin lỗi','active' WHERE NOT EXISTS (SELECT 1 FROM occasions WHERE name='Xin lỗi');

-- Products: preserved SKU/slug/name; effective displayed price in VND at snapshot.
INSERT IGNORE INTO products(sku,slug,name,product_type,price,description,composition,image,featured,today,status,category_id,tone_id,occasion_id) VALUES (
  'BO-CAMCHUONG-001', 'phang-mix-lam-tinh', 'Phăng (cẩm chướng) mix lam tinh quế', 'bouquet', 370000, '', '', 'assets/images/cashoa_catalog/a56380a1-3449-432f-8ae6-2a26fa818f8f/034f8716-1414-4649-92fe-67947206ed9b.webp', 1, 1, 'active',
  (SELECT category_id FROM categories WHERE name='Lam tinh' ORDER BY category_id LIMIT 1),(SELECT tone_id FROM tones WHERE name='Hồng' ORDER BY tone_id LIMIT 1),(SELECT occasion_id FROM occasions WHERE name='Sinh nhật' ORDER BY occasion_id LIMIT 1)
);
INSERT IGNORE INTO products(sku,slug,name,product_type,price,description,composition,image,featured,today,status,category_id,tone_id,occasion_id) VALUES (
  'BO-CAMCHUONG-002', 'cam-chuong-phang-nhe-nhang', 'Cẩm chướng (phăng) nhẹ nhàng', 'bouquet', 350000, '', '', 'assets/images/cashoa_catalog/8547b8ed-851b-496b-a0f7-8b6efb09cff7/5a1093ef-31a4-4314-8e16-7550dedf9962.webp', 1, 1, 'active',
  (SELECT category_id FROM categories WHERE name='Phăng, cẩm chướng' ORDER BY category_id LIMIT 1),(SELECT tone_id FROM tones WHERE name='Hồng' ORDER BY tone_id LIMIT 1),(SELECT occasion_id FROM occasions WHERE name='Tỏ tình' ORDER BY occasion_id LIMIT 1)
);
INSERT IGNORE INTO products(sku,slug,name,product_type,price,description,composition,image,featured,today,status,category_id,tone_id,occasion_id) VALUES (
  'BO-CAMCHUONG-003', 'cam-chuong-hong-mix-lam-tinh', '(Phăng) Cẩm chướng hồng mix lam tinh', 'bouquet', 420000, '', '', 'assets/images/cashoa_catalog/76a1a576-b953-46cc-917f-35d87cae8b3e/e0bf9a3a-9ca2-417c-9ed2-1b6cb79351a2.webp', 1, 1, 'active',
  (SELECT category_id FROM categories WHERE name='Lam tinh' ORDER BY category_id LIMIT 1),(SELECT tone_id FROM tones WHERE name='Hồng' ORDER BY tone_id LIMIT 1),(SELECT occasion_id FROM occasions WHERE name='Tốt nghiệp' ORDER BY occasion_id LIMIT 1)
);
INSERT IGNORE INTO products(sku,slug,name,product_type,price,description,composition,image,featured,today,status,category_id,tone_id,occasion_id) VALUES (
  'BO-CAMCHUONG-004', 'cam-chuong-phang-bo-tron-giay-nhan', 'Cẩm chướng (phăng) bó tròn giấy nhăn', 'bouquet', 490000, '', '', 'assets/images/cashoa_catalog/a83c8c85-1dab-40e9-9c44-822022586763/a7b99d26-7311-4bcc-bad3-18fa418215da.webp', 1, 1, 'active',
  (SELECT category_id FROM categories WHERE name='Phăng, cẩm chướng' ORDER BY category_id LIMIT 1),(SELECT tone_id FROM tones WHERE name='Hồng' ORDER BY tone_id LIMIT 1),(SELECT occasion_id FROM occasions WHERE name='Kỷ niệm' ORDER BY occasion_id LIMIT 1)
);
INSERT IGNORE INTO products(sku,slug,name,product_type,price,description,composition,image,featured,today,status,category_id,tone_id,occasion_id) VALUES (
  'BO-GARDEN-PINK-001', 'size-xxl-sophia-mix-phang-lam-tinh', '(Size XXL) Sophia mix phăng, lam tinh', 'bouquet', 1200000, 'Mix thêm hồng chùm ngoại', '', 'assets/images/cashoa_catalog/70fba3a6-debe-4186-9cfc-16da88fe2f79/2f922609-34d4-4a91-a5c4-378efe19aa0f.webp', 1, 1, 'active',
  (SELECT category_id FROM categories WHERE name='Hồng Sophia' ORDER BY category_id LIMIT 1),(SELECT tone_id FROM tones WHERE name='Hồng' ORDER BY tone_id LIMIT 1),(SELECT occasion_id FROM occasions WHERE name='Cảm ơn' ORDER BY occasion_id LIMIT 1)
);
INSERT IGNORE INTO products(sku,slug,name,product_type,price,description,composition,image,featured,today,status,category_id,tone_id,occasion_id) VALUES (
  'BO-HONGDOECU-001', 'hong-do-ecu-tron', 'Hồng đỏ Ecu tròn', 'bouquet', 750000, 'Bó hoa gồm 45-50 bông', '', 'assets/images/cashoa_catalog/7b77d8e5-eab6-4138-914d-f7b0e7fb1139/bbddb1aa-ee32-4035-8f6a-a7ae76e84fd3.webp', 0, 1, 'active',
  (SELECT category_id FROM categories WHERE name='Hồng đỏ Ecu' ORDER BY category_id LIMIT 1),(SELECT tone_id FROM tones WHERE name='Đỏ' ORDER BY tone_id LIMIT 1),(SELECT occasion_id FROM occasions WHERE name='Xin lỗi' ORDER BY occasion_id LIMIT 1)
);
INSERT IGNORE INTO products(sku,slug,name,product_type,price,description,composition,image,featured,today,status,category_id,tone_id,occasion_id) VALUES (
  'BO-HONGDOECU-002', 'hong-do-ecu-2', 'Hồng đỏ Ecu 2', 'bouquet', 450000, '18 bông', '', 'assets/images/cashoa_catalog/9ea6429d-d2b1-4f6c-9462-5fce763df104/5289c59f-e555-435d-8d70-1b9c287fdbc9.webp', 0, 1, 'active',
  (SELECT category_id FROM categories WHERE name='Hồng đỏ Ecu' ORDER BY category_id LIMIT 1),(SELECT tone_id FROM tones WHERE name='Đỏ' ORDER BY tone_id LIMIT 1),(SELECT occasion_id FROM occasions WHERE name='Xin lỗi' ORDER BY occasion_id LIMIT 1)
);
INSERT IGNORE INTO products(sku,slug,name,product_type,price,description,composition,image,featured,today,status,category_id,tone_id,occasion_id) VALUES (
  'BO-HONGDOECU-003', 'ecu-goi-que', 'Ecu gói quế', 'bouquet', 220000, '7 bông', '', 'assets/images/cashoa_catalog/46f107f7-79a4-439c-ba0d-c03ecf613e49/15480b70-7f0b-4f43-8955-10b9874a574c.webp', 0, 1, 'active',
  (SELECT category_id FROM categories WHERE name='Hồng đỏ Ecu' ORDER BY category_id LIMIT 1),(SELECT tone_id FROM tones WHERE name='Đỏ' ORDER BY tone_id LIMIT 1),(SELECT occasion_id FROM occasions WHERE name='Tỏ tình' ORDER BY occasion_id LIMIT 1)
);
INSERT IGNORE INTO products(sku,slug,name,product_type,price,description,composition,image,featured,today,status,category_id,tone_id,occasion_id) VALUES (
  'BO-HONGDOECU-004', 'hoa-hong-do-ecu', 'Hoa hồng đỏ Ecu', 'bouquet', 550000, '30 bông', '', 'assets/images/cashoa_catalog/84ad54f1-6553-418b-8632-aa5150435157/95987b3c-47b4-4038-b977-46f19c5b68b0.webp', 1, 1, 'active',
  (SELECT category_id FROM categories WHERE name='Hồng đỏ Ecu' ORDER BY category_id LIMIT 1),(SELECT tone_id FROM tones WHERE name='Đỏ' ORDER BY tone_id LIMIT 1),(SELECT occasion_id FROM occasions WHERE name='Tỏ tình' ORDER BY occasion_id LIMIT 1)
);
INSERT IGNORE INTO products(sku,slug,name,product_type,price,description,composition,image,featured,today,status,category_id,tone_id,occasion_id) VALUES (
  'BO-HONGDOECU-005', 'hoa-hong-do-ecu-2', 'Hoa hồng đỏ Ecu 3', 'bouquet', 350000, '', '', 'assets/images/cashoa_catalog/1fee298e-1f08-4d29-a421-121ac034a03f/935c8bc5-dbc3-423d-81f8-aee00e9bfbb9.webp', 1, 1, 'active',
  (SELECT category_id FROM categories WHERE name='Hồng đỏ Ecu' ORDER BY category_id LIMIT 1),(SELECT tone_id FROM tones WHERE name='Đỏ' ORDER BY tone_id LIMIT 1),(SELECT occasion_id FROM occasions WHERE name='Kỷ niệm' ORDER BY occasion_id LIMIT 1)
);
INSERT IGNORE INTO products(sku,slug,name,product_type,price,description,composition,image,featured,today,status,category_id,tone_id,occasion_id) VALUES (
  'BO-HONGJOLIBEE-001', 'hong-jolibee', 'Hồng Julibee', 'bouquet', 420000, '', '', 'assets/images/cashoa_catalog/304eca36-c60f-44ee-8012-740402b9d1a5/e77c578b-63b2-4d8b-9f75-d143f51d4e3a.webp', 1, 0, 'active',
  (SELECT category_id FROM categories WHERE name='Hồng' ORDER BY category_id LIMIT 1),(SELECT tone_id FROM tones WHERE name='Cam' ORDER BY tone_id LIMIT 1),(SELECT occasion_id FROM occasions WHERE name='Kỷ niệm' ORDER BY occasion_id LIMIT 1)
);
INSERT IGNORE INTO products(sku,slug,name,product_type,price,description,composition,image,featured,today,status,category_id,tone_id,occasion_id) VALUES (
  'BO-HUONGDUONG-004', 'huong-duong-nhuy-den', 'Hướng dương nhụy đen mix tana', 'bouquet', 380000, '', '', 'assets/images/cashoa_catalog/23f52dd3-3a79-480b-a9cf-1c25f9e2b874/ff6416f9-8bb2-4ad0-9b2e-5a7afed74e43.webp', 0, 1, 'active',
  (SELECT category_id FROM categories WHERE name='Hướng dương' ORDER BY category_id LIMIT 1),(SELECT tone_id FROM tones WHERE name='Vàng' ORDER BY tone_id LIMIT 1),(SELECT occasion_id FROM occasions WHERE name='Cảm ơn' ORDER BY occasion_id LIMIT 1)
);
INSERT IGNORE INTO products(sku,slug,name,product_type,price,description,composition,image,featured,today,status,category_id,tone_id,occasion_id) VALUES (
  'BO-LAMTINH-001', 'blue-reverie', 'Sao xanh (Lam tinh)', 'bouquet', 400000, 'Được kết từ hoa sao xanh và tú cầu xanh dương, mang cảm giác trong trẻo và dịu nhẹ như một khoảng trời riêng. Sắc xanh gợi về sự bình yên, tin tưởng và những cảm xúc đẹp được giữ lại thật lâu.', '', 'assets/images/cashoa_catalog/1b463aec-4caf-4cbc-bf57-ced437436d4a/c0fdda15-ec1d-40fc-b141-007c3ec6b108.webp', 1, 1, 'active',
  (SELECT category_id FROM categories WHERE name='Lam tinh' ORDER BY category_id LIMIT 1),(SELECT tone_id FROM tones WHERE name='Xanh Dương' ORDER BY tone_id LIMIT 1),(SELECT occasion_id FROM occasions WHERE name='Sinh nhật' ORDER BY occasion_id LIMIT 1)
);
INSERT IGNORE INTO products(sku,slug,name,product_type,price,description,composition,image,featured,today,status,category_id,tone_id,occasion_id) VALUES (
  'BO-LILY-002', 'ly-kep-tim-mix', 'Chạng vạng', 'bouquet', 290000, 'Tone tím nhẹ nhàng, bông lily khác loại tùy thời điểm.', '', 'assets/images/cashoa_catalog/55828f63-af1e-482c-9622-52540f3a9c26/1aef43a5-bcba-4f40-9e6b-882bbb89bbda.jpg', 1, 1, 'active',
  (SELECT category_id FROM categories WHERE name='Ly kép' ORDER BY category_id LIMIT 1),(SELECT tone_id FROM tones WHERE name='Tím' ORDER BY tone_id LIMIT 1),(SELECT occasion_id FROM occasions WHERE name='Xin lỗi' ORDER BY occasion_id LIMIT 1)
);
INSERT IGNORE INTO products(sku,slug,name,product_type,price,description,composition,image,featured,today,status,category_id,tone_id,occasion_id) VALUES (
  'BO-LILY-004', 'ly-kep-mix-tone-hong-size-m', '(Size M) Ly kép mix tone hồng', 'bouquet', 220000, '', '', 'assets/images/cashoa_catalog/5996f873-720c-4515-a834-498a086feaa9/723b59bb-2c3d-4e51-aa3d-f9b063ec78f8.webp', 0, 1, 'active',
  (SELECT category_id FROM categories WHERE name='Ly kép' ORDER BY category_id LIMIT 1),(SELECT tone_id FROM tones WHERE name='Hồng' ORDER BY tone_id LIMIT 1),(SELECT occasion_id FROM occasions WHERE name='Sinh nhật' ORDER BY occasion_id LIMIT 1)
);
INSERT IGNORE INTO products(sku,slug,name,product_type,price,description,composition,image,featured,today,status,category_id,tone_id,occasion_id) VALUES (
  'BO-LILY-005', 'size-l-ly-kep-mix-tone-hong', '(Size L) Ly kép mix tone hồng', 'bouquet', 450000, '', '', 'assets/images/cashoa_catalog/bd7f4366-960a-4428-8c8b-12c4fe8582a7/2a07fd2c-b35b-49e2-b12c-cd89cc585ed9.webp', 1, 1, 'active',
  (SELECT category_id FROM categories WHERE name='Hồng kem dâu' ORDER BY category_id LIMIT 1),(SELECT tone_id FROM tones WHERE name='Hồng' ORDER BY tone_id LIMIT 1),(SELECT occasion_id FROM occasions WHERE name='Tỏ tình' ORDER BY occasion_id LIMIT 1)
);
INSERT IGNORE INTO products(sku,slug,name,product_type,price,description,composition,image,featured,today,status,category_id,tone_id,occasion_id) VALUES (
  'BO-MAUMIX-001', 'sophia-mix-phang-lam-tinh', '(Size L) Sophia mix phăng, lam tinh', 'bouquet', 420000, '', '', 'assets/images/cashoa_catalog/0b3f8d1f-0f4e-4c05-9c98-ef5442a5be86/c4f54456-f6b4-49f4-80ba-f08d3e894354.webp', 1, 1, 'active',
  (SELECT category_id FROM categories WHERE name='Hồng Sophia' ORDER BY category_id LIMIT 1),(SELECT tone_id FROM tones WHERE name='Hồng' ORDER BY tone_id LIMIT 1),(SELECT occasion_id FROM occasions WHERE name='Kỷ niệm' ORDER BY occasion_id LIMIT 1)
);
INSERT IGNORE INTO products(sku,slug,name,product_type,price,description,composition,image,featured,today,status,category_id,tone_id,occasion_id) VALUES (
  'BO-MAUMIX-BLUE-001', 'hong-mix-lam-tinh-tone-xanh-duong', 'Hồng mix lam tinh tone xanh dương', 'bouquet', 420000, '', '', 'assets/images/cashoa_catalog/95aa0cf0-9b23-40cb-a1eb-3ab2784e433c/55a1d26d-a34d-4c8f-8d3c-7a5bce477585.webp', 0, 1, 'active',
  (SELECT category_id FROM categories WHERE name='Hồng kem dâu' ORDER BY category_id LIMIT 1),(SELECT tone_id FROM tones WHERE name='Xanh Dương' ORDER BY tone_id LIMIT 1),(SELECT occasion_id FROM occasions WHERE name='Kỷ niệm' ORDER BY occasion_id LIMIT 1)
);
INSERT IGNORE INTO products(sku,slug,name,product_type,price,description,composition,image,featured,today,status,category_id,tone_id,occasion_id) VALUES (
  'BO-SAOXANHLAMTINH-001', 'sao-xanh-lam-tinh-que-xo-dua', 'Sao xanh (Lam tinh) quế xơ dừa', 'bouquet', 420000, '', '', 'assets/images/cashoa_catalog/6120050e-ff67-4d56-b16d-1aba2d130974/e2482c3e-ad03-4575-b0e8-8281f191d604.webp', 1, 1, 'active',
  (SELECT category_id FROM categories WHERE name='Lam tinh' ORDER BY category_id LIMIT 1),(SELECT tone_id FROM tones WHERE name='Xanh Dương' ORDER BY tone_id LIMIT 1),(SELECT occasion_id FROM occasions WHERE name='Cảm ơn' ORDER BY occasion_id LIMIT 1)
);
INSERT IGNORE INTO products(sku,slug,name,product_type,price,description,composition,image,featured,today,status,category_id,tone_id,occasion_id) VALUES (
  'BO-SOPHIA-001', 'sophia-mix-phang-que-size-m', 'Sophia mix phăng quế size M', 'bouquet', 280000, '', '', 'assets/images/cashoa_catalog/a559bbca-0103-48ff-9a8a-c519806a4c48/ce8f0b33-ee4d-470d-98a4-da57ee5dabb3.jpg', 1, 1, 'active',
  (SELECT category_id FROM categories WHERE name='Hồng Sophia' ORDER BY category_id LIMIT 1),(SELECT tone_id FROM tones WHERE name='Đen' ORDER BY tone_id LIMIT 1),(SELECT occasion_id FROM occasions WHERE name='Sinh nhật' ORDER BY occasion_id LIMIT 1)
);
INSERT IGNORE INTO products(sku,slug,name,product_type,price,description,composition,image,featured,today,status,category_id,tone_id,occasion_id) VALUES (
  'BO-SOPHIA-002', 'sophia-1', 'Sophia 1', 'bouquet', 420000, '', '', 'assets/images/cashoa_catalog/3022292d-0a2e-42c0-b83b-892cad79ec42/c7a3c373-a0ce-4ffd-8e8e-8c724ae078fd.webp', 1, 1, 'active',
  (SELECT category_id FROM categories WHERE name='Hồng Sophia' ORDER BY category_id LIMIT 1),(SELECT tone_id FROM tones WHERE name='Hồng' ORDER BY tone_id LIMIT 1),(SELECT occasion_id FROM occasions WHERE name='Xin lỗi' ORDER BY occasion_id LIMIT 1)
);
INSERT IGNORE INTO products(sku,slug,name,product_type,price,description,composition,image,featured,today,status,category_id,tone_id,occasion_id) VALUES (
  'BO-SOPHIA-003', 'sophia-mix-phang', 'Sophia mix phăng', 'bouquet', 600000, '', '', 'assets/images/cashoa_catalog/d529f596-48f6-4be0-af80-b4382d24852e/108f85ac-ea8c-4717-b5c1-94904e3cefd3.webp', 1, 1, 'active',
  (SELECT category_id FROM categories WHERE name='Hồng Sophia' ORDER BY category_id LIMIT 1),(SELECT tone_id FROM tones WHERE name='Hồng' ORDER BY tone_id LIMIT 1),(SELECT occasion_id FROM occasions WHERE name='Sinh nhật' ORDER BY occasion_id LIMIT 1)
);
INSERT IGNORE INTO products(sku,slug,name,product_type,price,description,composition,image,featured,today,status,category_id,tone_id,occasion_id) VALUES (
  'BO-SOPHIA-004', 'sophia-mix-phang-lam-tinh-tron', 'Sophia mix phăng, lam tinh tròn', 'bouquet', 420000, '', '', 'assets/images/cashoa_catalog/8e1c5d66-77a5-427e-a5b3-aca98c56afc9/a9ff4190-f462-4e4f-9727-3bea3a62e8d8.webp', 1, 1, 'active',
  (SELECT category_id FROM categories WHERE name='Hồng Sophia' ORDER BY category_id LIMIT 1),(SELECT tone_id FROM tones WHERE name='Hồng' ORDER BY tone_id LIMIT 1),(SELECT occasion_id FROM occasions WHERE name='Tỏ tình' ORDER BY occasion_id LIMIT 1)
);
INSERT IGNORE INTO products(sku,slug,name,product_type,price,description,composition,image,featured,today,status,category_id,tone_id,occasion_id) VALUES (
  'BO-SOPHIAMIX-001', 'size-m-sophia-mix-phang-lam-tinh-que', '(Size M) Sophia mix phăng, lam tinh quế', 'bouquet', 330000, '', '', 'assets/images/cashoa_catalog/dc1b9878-1664-419f-8708-0e1c1b746f82/9b7d64d9-4470-4ce7-8f5f-d99d3d5a1807.webp', 1, 1, 'active',
  (SELECT category_id FROM categories WHERE name='Hồng Sophia' ORDER BY category_id LIMIT 1),(SELECT tone_id FROM tones WHERE name='Hồng' ORDER BY tone_id LIMIT 1),(SELECT occasion_id FROM occasions WHERE name='Tốt nghiệp' ORDER BY occasion_id LIMIT 1)
);
INSERT IGNORE INTO products(sku,slug,name,product_type,price,description,composition,image,featured,today,status,category_id,tone_id,occasion_id) VALUES (
  'BO-SOPHIAMIX-002', 'sophia-mix-phang-que', 'Sophia mix phăng quế', 'bouquet', 300000, 'Có bé gấu Tốt nghiệp', '', 'assets/images/cashoa_catalog/5824129c-83a2-40e3-9e8d-e720fc2dd0df/d8ea80df-240c-4c85-98f7-e31f6b0405b3.webp', 0, 0, 'active',
  (SELECT category_id FROM categories WHERE name='Hồng Sophia' ORDER BY category_id LIMIT 1),(SELECT tone_id FROM tones WHERE name='Hồng' ORDER BY tone_id LIMIT 1),(SELECT occasion_id FROM occasions WHERE name='Tốt nghiệp' ORDER BY occasion_id LIMIT 1)
);
INSERT IGNORE INTO products(sku,slug,name,product_type,price,description,composition,image,featured,today,status,category_id,tone_id,occasion_id) VALUES (
  'BO-TRAITIM-001', 'tu-cau-mix-hong-trai-tim', 'Tú cầu mix hồng trái tim', 'bouquet', 420000, '', '', 'assets/images/cashoa_catalog/bb823b36-3d9b-4987-a117-11c38812a561/e432650f-3839-42e3-8406-61c135a2904b.webp', 1, 1, 'active',
  (SELECT category_id FROM categories WHERE name='Tú cầu' ORDER BY category_id LIMIT 1),NULL,(SELECT occasion_id FROM occasions WHERE name='Cảm ơn' ORDER BY occasion_id LIMIT 1)
);
INSERT IGNORE INTO products(sku,slug,name,product_type,price,description,composition,image,featured,today,status,category_id,tone_id,occasion_id) VALUES (
  'BO-TUCAU-002', 'tu-cau-mix-dong-tien', 'Tú cầu mix đồng tiền', 'bouquet', 190000, '', '', 'assets/images/cashoa_catalog/7699793d-5757-4549-93b0-b93eaa5696f4/4c85dd4d-9254-44a4-86b2-f2f72425fd76.webp', 1, 1, 'active',
  (SELECT category_id FROM categories WHERE name='Tú cầu' ORDER BY category_id LIMIT 1),(SELECT tone_id FROM tones WHERE name='Xanh Dương' ORDER BY tone_id LIMIT 1),(SELECT occasion_id FROM occasions WHERE name='Xin lỗi' ORDER BY occasion_id LIMIT 1)
);
INSERT IGNORE INTO products(sku,slug,name,product_type,price,description,composition,image,featured,today,status,category_id,tone_id,occasion_id) VALUES (
  'BO-TUCAU-003', 'tu-cau-bo-mix-dong-tien-giay-bo', 'Tú cầu bơ mix đồng tiền giấy bố', 'bouquet', 320000, '', '', 'assets/images/cashoa_catalog/ff1907a8-5f13-4443-b583-d47b8557baea/8425df69-6b12-4778-a787-f1e9c75654b6.webp', 0, 0, 'active',
  (SELECT category_id FROM categories WHERE name='Tú cầu' ORDER BY category_id LIMIT 1),(SELECT tone_id FROM tones WHERE name='Hồng' ORDER BY tone_id LIMIT 1),(SELECT occasion_id FROM occasions WHERE name='Xin lỗi' ORDER BY occasion_id LIMIT 1)
);
INSERT IGNORE INTO products(sku,slug,name,product_type,price,description,composition,image,featured,today,status,category_id,tone_id,occasion_id) VALUES (
  'BO-TUCAU-004', 'size-xxl-tu-cau-mix-tron', '(Size XXL) tú cầu mix tròn', 'bouquet', 500000, '', '', 'assets/images/cashoa_catalog/5d4e2d4b-5286-4571-bb77-3b415a604b86/47ca096f-3be8-4a97-ae65-a06878db111c.webp', 1, 1, 'active',
  (SELECT category_id FROM categories WHERE name='Tú cầu' ORDER BY category_id LIMIT 1),(SELECT tone_id FROM tones WHERE name='Xanh Dương' ORDER BY tone_id LIMIT 1),(SELECT occasion_id FROM occasions WHERE name='Sinh nhật' ORDER BY occasion_id LIMIT 1)
);
INSERT IGNORE INTO products(sku,slug,name,product_type,price,description,composition,image,featured,today,status,category_id,tone_id,occasion_id) VALUES (
  'BO-TUCAU-005', 'tu-cau-nho-nhe', 'Tú cầu nhỏ nhẹ', 'bouquet', 100000, '', '', 'assets/images/cashoa_catalog/87040b29-ec8d-479b-b487-bc787a62341c/caf4fe8b-7eb2-45d0-89b7-1c563ee15521.webp', 0, 0, 'active',
  (SELECT category_id FROM categories WHERE name='Tú cầu' ORDER BY category_id LIMIT 1),(SELECT tone_id FROM tones WHERE name='Xanh Dương' ORDER BY tone_id LIMIT 1),(SELECT occasion_id FROM occasions WHERE name='Tỏ tình' ORDER BY occasion_id LIMIT 1)
);
INSERT IGNORE INTO products(sku,slug,name,product_type,price,description,composition,image,featured,today,status,category_id,tone_id,occasion_id) VALUES (
  'BO-TUCAU-006', 'tu-cau-que-trang', 'Tú cầu quế trắng', 'bouquet', 190000, '', '', 'assets/images/cashoa_catalog/05c87b60-b7f2-4733-85cd-d4e2ec76f086/9e60d2e4-a8fe-40f1-8875-452a8d5e6326.webp', 0, 0, 'active',
  (SELECT category_id FROM categories WHERE name='Tú cầu' ORDER BY category_id LIMIT 1),(SELECT tone_id FROM tones WHERE name='Xanh Dương' ORDER BY tone_id LIMIT 1),(SELECT occasion_id FROM occasions WHERE name='Tốt nghiệp' ORDER BY occasion_id LIMIT 1)
);
INSERT IGNORE INTO products(sku,slug,name,product_type,price,description,composition,image,featured,today,status,category_id,tone_id,occasion_id) VALUES (
  'BO-TUCAUMIX-001', 'tu-cau-mix-diem-hong', 'Tú cầu mix điểm hồng', 'bouquet', 490000, 'Tú cầu xanh dương mix chút điểm hồng', '', 'assets/images/cashoa_catalog/5f10b491-50b7-4324-b0ff-5baa70b49fcb/6ea30f59-eba8-40e8-a633-39c00e55286c.jpg', 1, 1, 'active',
  (SELECT category_id FROM categories WHERE name='Tú cầu' ORDER BY category_id LIMIT 1),(SELECT tone_id FROM tones WHERE name='Màu mix garden' ORDER BY tone_id LIMIT 1),(SELECT occasion_id FROM occasions WHERE name='Kỷ niệm' ORDER BY occasion_id LIMIT 1)
);
INSERT IGNORE INTO products(sku,slug,name,product_type,price,description,composition,image,featured,today,status,category_id,tone_id,occasion_id) VALUES (
  'BO-TUCAUXANHDUONG-002', 'tu-cau-xanh-duong-que-size-l', '(Size L) Tú cầu xanh dương quế', 'bouquet', 380000, 'Màu có thể đậm nhạt tùy đợt. Màu giấy gói có thể chọn: đen, trắng. Không lấy bé Tốt nghiệp giảm 30k.', '', 'assets/images/cashoa_catalog/581afe7d-fd32-47e4-859b-143bf6d59463/584db5b7-d3be-48c7-89b9-3e4d960d33b0.jpg', 1, 1, 'active',
  (SELECT category_id FROM categories WHERE name='Tú cầu' ORDER BY category_id LIMIT 1),(SELECT tone_id FROM tones WHERE name='Trắng' ORDER BY tone_id LIMIT 1),(SELECT occasion_id FROM occasions WHERE name='Cảm ơn' ORDER BY occasion_id LIMIT 1)
);
INSERT IGNORE INTO products(sku,slug,name,product_type,price,description,composition,image,featured,today,status,category_id,tone_id,occasion_id) VALUES (
  'BO-TULIP-001', 'tulip-hong-nhe-nhang', 'Tulip hồng nhẹ nhàng', 'bouquet', 900000, 'bó 10 bông tulip', '', 'assets/images/cashoa_catalog/0560586f-ee68-4bcf-95df-0e07ddabf0ab/303e00c1-6e97-44ee-b430-c2a86c2d43a5.webp', 1, 1, 'active',
  (SELECT category_id FROM categories WHERE name='Tulip' ORDER BY category_id LIMIT 1),(SELECT tone_id FROM tones WHERE name='Hồng' ORDER BY tone_id LIMIT 1),(SELECT occasion_id FROM occasions WHERE name='Sinh nhật' ORDER BY occasion_id LIMIT 1)
);
INSERT IGNORE INTO products(sku,slug,name,product_type,price,description,composition,image,featured,today,status,category_id,tone_id,occasion_id) VALUES (
  'CA-BO-HUONGDUONGMIX-P1UH3P', 'huong-duong-mix', 'Hướng dương mix', 'bouquet', 500000, '', '', 'assets/images/cashoa_catalog/276fa986-f1ea-4ac9-ace5-1bce10e3c0db/42b56c7c-f145-44e8-bf97-05423ea612c0.webp', 0, 1, 'active',
  (SELECT category_id FROM categories WHERE name='Hướng dương' ORDER BY category_id LIMIT 1),(SELECT tone_id FROM tones WHERE name='Trắng' ORDER BY tone_id LIMIT 1),(SELECT occasion_id FROM occasions WHERE name='Tốt nghiệp' ORDER BY occasion_id LIMIT 1)
);

-- Full gallery: cover first; safe to re-import thanks to NOT EXISTS checks.
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/a56380a1-3449-432f-8ae6-2a26fa818f8f/034f8716-1414-4649-92fe-67947206ed9b.webp','Phăng (cẩm chướng) mix lam tinh',0,1 FROM products p
WHERE p.sku='BO-CAMCHUONG-001' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/a56380a1-3449-432f-8ae6-2a26fa818f8f/034f8716-1414-4649-92fe-67947206ed9b.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/a56380a1-3449-432f-8ae6-2a26fa818f8f/c6a09ca2-8ce0-4446-803d-cc129f75125d.webp','Phăng (cẩm chướng) mix lam tinh',1,0 FROM products p
WHERE p.sku='BO-CAMCHUONG-001' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/a56380a1-3449-432f-8ae6-2a26fa818f8f/c6a09ca2-8ce0-4446-803d-cc129f75125d.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/a56380a1-3449-432f-8ae6-2a26fa818f8f/b62e1848-2867-418a-bd60-44af83e874dd.webp','Phăng (cẩm chướng) mix lam tinh',2,0 FROM products p
WHERE p.sku='BO-CAMCHUONG-001' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/a56380a1-3449-432f-8ae6-2a26fa818f8f/b62e1848-2867-418a-bd60-44af83e874dd.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/8547b8ed-851b-496b-a0f7-8b6efb09cff7/5a1093ef-31a4-4314-8e16-7550dedf9962.webp','Cẩm chướng (phăng) nhẹ nhàng',0,1 FROM products p
WHERE p.sku='BO-CAMCHUONG-002' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/8547b8ed-851b-496b-a0f7-8b6efb09cff7/5a1093ef-31a4-4314-8e16-7550dedf9962.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/76a1a576-b953-46cc-917f-35d87cae8b3e/e0bf9a3a-9ca2-417c-9ed2-1b6cb79351a2.webp','Ảnh sản phẩm',0,1 FROM products p
WHERE p.sku='BO-CAMCHUONG-003' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/76a1a576-b953-46cc-917f-35d87cae8b3e/e0bf9a3a-9ca2-417c-9ed2-1b6cb79351a2.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/a83c8c85-1dab-40e9-9c44-822022586763/a7b99d26-7311-4bcc-bad3-18fa418215da.webp','Cẩm chướng (phăng) bó tròn giấy nhăn',0,1 FROM products p
WHERE p.sku='BO-CAMCHUONG-004' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/a83c8c85-1dab-40e9-9c44-822022586763/a7b99d26-7311-4bcc-bad3-18fa418215da.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/a83c8c85-1dab-40e9-9c44-822022586763/16be16d6-a79d-492e-98ee-33c5f0e150aa.webp','Cẩm chướng (phăng) bó tròn giấy nhăn',1,0 FROM products p
WHERE p.sku='BO-CAMCHUONG-004' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/a83c8c85-1dab-40e9-9c44-822022586763/16be16d6-a79d-492e-98ee-33c5f0e150aa.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/70fba3a6-debe-4186-9cfc-16da88fe2f79/2f922609-34d4-4a91-a5c4-378efe19aa0f.webp','Ảnh sản phẩm',0,1 FROM products p
WHERE p.sku='BO-GARDEN-PINK-001' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/70fba3a6-debe-4186-9cfc-16da88fe2f79/2f922609-34d4-4a91-a5c4-378efe19aa0f.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/70fba3a6-debe-4186-9cfc-16da88fe2f79/0639a5bc-83a4-4f19-882d-3e2595dfdc54.webp','Ảnh sản phẩm',1,0 FROM products p
WHERE p.sku='BO-GARDEN-PINK-001' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/70fba3a6-debe-4186-9cfc-16da88fe2f79/0639a5bc-83a4-4f19-882d-3e2595dfdc54.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/7b77d8e5-eab6-4138-914d-f7b0e7fb1139/bbddb1aa-ee32-4035-8f6a-a7ae76e84fd3.webp','Hồng đỏ Ecu tròn',0,1 FROM products p
WHERE p.sku='BO-HONGDOECU-001' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/7b77d8e5-eab6-4138-914d-f7b0e7fb1139/bbddb1aa-ee32-4035-8f6a-a7ae76e84fd3.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/7b77d8e5-eab6-4138-914d-f7b0e7fb1139/6a2ab346-669b-41a4-9773-c8ca3224287f.webp','Hồng đỏ Ecu tròn',1,0 FROM products p
WHERE p.sku='BO-HONGDOECU-001' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/7b77d8e5-eab6-4138-914d-f7b0e7fb1139/6a2ab346-669b-41a4-9773-c8ca3224287f.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/9ea6429d-d2b1-4f6c-9462-5fce763df104/5289c59f-e555-435d-8d70-1b9c287fdbc9.webp','Hồng đỏ Ecu 2',0,1 FROM products p
WHERE p.sku='BO-HONGDOECU-002' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/9ea6429d-d2b1-4f6c-9462-5fce763df104/5289c59f-e555-435d-8d70-1b9c287fdbc9.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/46f107f7-79a4-439c-ba0d-c03ecf613e49/15480b70-7f0b-4f43-8955-10b9874a574c.webp','Ecu gói quế',0,1 FROM products p
WHERE p.sku='BO-HONGDOECU-003' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/46f107f7-79a4-439c-ba0d-c03ecf613e49/15480b70-7f0b-4f43-8955-10b9874a574c.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/46f107f7-79a4-439c-ba0d-c03ecf613e49/add6a0dc-ad99-4b62-81fb-a7e8bf0177b4.webp','Ecu gói quế',1,0 FROM products p
WHERE p.sku='BO-HONGDOECU-003' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/46f107f7-79a4-439c-ba0d-c03ecf613e49/add6a0dc-ad99-4b62-81fb-a7e8bf0177b4.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/84ad54f1-6553-418b-8632-aa5150435157/95987b3c-47b4-4038-b977-46f19c5b68b0.webp','Hoa hồng đỏ Ecu',0,1 FROM products p
WHERE p.sku='BO-HONGDOECU-004' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/84ad54f1-6553-418b-8632-aa5150435157/95987b3c-47b4-4038-b977-46f19c5b68b0.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/1fee298e-1f08-4d29-a421-121ac034a03f/935c8bc5-dbc3-423d-81f8-aee00e9bfbb9.webp','Hoa hồng đỏ Ecu 2',0,1 FROM products p
WHERE p.sku='BO-HONGDOECU-005' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/1fee298e-1f08-4d29-a421-121ac034a03f/935c8bc5-dbc3-423d-81f8-aee00e9bfbb9.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/1fee298e-1f08-4d29-a421-121ac034a03f/31ee9431-4d2f-427c-bd72-63337858c82d.webp','Hoa hồng đỏ Ecu 2',1,0 FROM products p
WHERE p.sku='BO-HONGDOECU-005' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/1fee298e-1f08-4d29-a421-121ac034a03f/31ee9431-4d2f-427c-bd72-63337858c82d.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/304eca36-c60f-44ee-8012-740402b9d1a5/e77c578b-63b2-4d8b-9f75-d143f51d4e3a.webp','Hồng Jolibee',0,1 FROM products p
WHERE p.sku='BO-HONGJOLIBEE-001' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/304eca36-c60f-44ee-8012-740402b9d1a5/e77c578b-63b2-4d8b-9f75-d143f51d4e3a.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/304eca36-c60f-44ee-8012-740402b9d1a5/7c545e5b-f688-4acd-9ed7-d2f92be10b76.webp','Hồng Jolibee',1,0 FROM products p
WHERE p.sku='BO-HONGJOLIBEE-001' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/304eca36-c60f-44ee-8012-740402b9d1a5/7c545e5b-f688-4acd-9ed7-d2f92be10b76.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/23f52dd3-3a79-480b-a9cf-1c25f9e2b874/ff6416f9-8bb2-4ad0-9b2e-5a7afed74e43.webp','Hướng dương nhụy đen mix tana',0,1 FROM products p
WHERE p.sku='BO-HUONGDUONG-004' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/23f52dd3-3a79-480b-a9cf-1c25f9e2b874/ff6416f9-8bb2-4ad0-9b2e-5a7afed74e43.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/1b463aec-4caf-4cbc-bf57-ced437436d4a/c0fdda15-ec1d-40fc-b141-007c3ec6b108.webp','Blue Reverie',0,1 FROM products p
WHERE p.sku='BO-LAMTINH-001' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/1b463aec-4caf-4cbc-bf57-ced437436d4a/c0fdda15-ec1d-40fc-b141-007c3ec6b108.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/1b463aec-4caf-4cbc-bf57-ced437436d4a/a1be7d2d-3d1a-4f99-aac2-b6e02d08a85f.webp','Blue Reverie',1,0 FROM products p
WHERE p.sku='BO-LAMTINH-001' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/1b463aec-4caf-4cbc-bf57-ced437436d4a/a1be7d2d-3d1a-4f99-aac2-b6e02d08a85f.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/55828f63-af1e-482c-9622-52540f3a9c26/1aef43a5-bcba-4f40-9e6b-882bbb89bbda.jpg','Ly kép tím mix',0,1 FROM products p
WHERE p.sku='BO-LILY-002' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/55828f63-af1e-482c-9622-52540f3a9c26/1aef43a5-bcba-4f40-9e6b-882bbb89bbda.jpg');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/55828f63-af1e-482c-9622-52540f3a9c26/57d0966e-dd36-45dc-a2d9-fd86cbd15f84.jpg','Ly kép tím mix',1,0 FROM products p
WHERE p.sku='BO-LILY-002' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/55828f63-af1e-482c-9622-52540f3a9c26/57d0966e-dd36-45dc-a2d9-fd86cbd15f84.jpg');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/5996f873-720c-4515-a834-498a086feaa9/723b59bb-2c3d-4e51-aa3d-f9b063ec78f8.webp','Ảnh sản phẩm',0,1 FROM products p
WHERE p.sku='BO-LILY-004' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/5996f873-720c-4515-a834-498a086feaa9/723b59bb-2c3d-4e51-aa3d-f9b063ec78f8.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/bd7f4366-960a-4428-8c8b-12c4fe8582a7/2a07fd2c-b35b-49e2-b12c-cd89cc585ed9.webp','(Size L) Ly kép mix tone hồng',0,1 FROM products p
WHERE p.sku='BO-LILY-005' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/bd7f4366-960a-4428-8c8b-12c4fe8582a7/2a07fd2c-b35b-49e2-b12c-cd89cc585ed9.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/0b3f8d1f-0f4e-4c05-9c98-ef5442a5be86/c4f54456-f6b4-49f4-80ba-f08d3e894354.webp','Ảnh sản phẩm',0,1 FROM products p
WHERE p.sku='BO-MAUMIX-001' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/0b3f8d1f-0f4e-4c05-9c98-ef5442a5be86/c4f54456-f6b4-49f4-80ba-f08d3e894354.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/95aa0cf0-9b23-40cb-a1eb-3ab2784e433c/55a1d26d-a34d-4c8f-8d3c-7a5bce477585.webp','Hồng mix lam tinh tone xanh dương',0,1 FROM products p
WHERE p.sku='BO-MAUMIX-BLUE-001' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/95aa0cf0-9b23-40cb-a1eb-3ab2784e433c/55a1d26d-a34d-4c8f-8d3c-7a5bce477585.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/6120050e-ff67-4d56-b16d-1aba2d130974/e2482c3e-ad03-4575-b0e8-8281f191d604.webp','Sao xanh (Lam tinh) quế xơ dừa',0,1 FROM products p
WHERE p.sku='BO-SAOXANHLAMTINH-001' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/6120050e-ff67-4d56-b16d-1aba2d130974/e2482c3e-ad03-4575-b0e8-8281f191d604.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/6120050e-ff67-4d56-b16d-1aba2d130974/480b671b-db46-4ee9-a876-0ba8df95cb3b.webp','Sao xanh (Lam tinh) quế xơ dừa',1,0 FROM products p
WHERE p.sku='BO-SAOXANHLAMTINH-001' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/6120050e-ff67-4d56-b16d-1aba2d130974/480b671b-db46-4ee9-a876-0ba8df95cb3b.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/a559bbca-0103-48ff-9a8a-c519806a4c48/ce8f0b33-ee4d-470d-98a4-da57ee5dabb3.jpg','Sophia mix phăng quế hồng size nhỏ',0,1 FROM products p
WHERE p.sku='BO-SOPHIA-001' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/a559bbca-0103-48ff-9a8a-c519806a4c48/ce8f0b33-ee4d-470d-98a4-da57ee5dabb3.jpg');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/a559bbca-0103-48ff-9a8a-c519806a4c48/b571d3ad-a16e-47be-8e6f-0528f304dd5f.jpg','Sophia mix phăng quế hồng size nhỏ',1,0 FROM products p
WHERE p.sku='BO-SOPHIA-001' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/a559bbca-0103-48ff-9a8a-c519806a4c48/b571d3ad-a16e-47be-8e6f-0528f304dd5f.jpg');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/3022292d-0a2e-42c0-b83b-892cad79ec42/c7a3c373-a0ce-4ffd-8e8e-8c724ae078fd.webp','Sophia 1',0,1 FROM products p
WHERE p.sku='BO-SOPHIA-002' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/3022292d-0a2e-42c0-b83b-892cad79ec42/c7a3c373-a0ce-4ffd-8e8e-8c724ae078fd.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/d529f596-48f6-4be0-af80-b4382d24852e/108f85ac-ea8c-4717-b5c1-94904e3cefd3.webp','Sophia mix phăng',0,1 FROM products p
WHERE p.sku='BO-SOPHIA-003' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/d529f596-48f6-4be0-af80-b4382d24852e/108f85ac-ea8c-4717-b5c1-94904e3cefd3.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/d529f596-48f6-4be0-af80-b4382d24852e/68a50b9e-5b18-4901-ba97-69d2aa499a10.webp','Sophia mix phăng',1,0 FROM products p
WHERE p.sku='BO-SOPHIA-003' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/d529f596-48f6-4be0-af80-b4382d24852e/68a50b9e-5b18-4901-ba97-69d2aa499a10.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/8e1c5d66-77a5-427e-a5b3-aca98c56afc9/a9ff4190-f462-4e4f-9727-3bea3a62e8d8.webp','Sophia mix phăng, lam tinh tròn',0,1 FROM products p
WHERE p.sku='BO-SOPHIA-004' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/8e1c5d66-77a5-427e-a5b3-aca98c56afc9/a9ff4190-f462-4e4f-9727-3bea3a62e8d8.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/8e1c5d66-77a5-427e-a5b3-aca98c56afc9/df606cf1-b92c-4d4b-9188-88fecf1370b7.webp','Sophia mix phăng, lam tinh tròn',1,0 FROM products p
WHERE p.sku='BO-SOPHIA-004' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/8e1c5d66-77a5-427e-a5b3-aca98c56afc9/df606cf1-b92c-4d4b-9188-88fecf1370b7.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/dc1b9878-1664-419f-8708-0e1c1b746f82/9b7d64d9-4470-4ce7-8f5f-d99d3d5a1807.webp','(Size M) Sophia mix phăng, lam tinh quế',0,1 FROM products p
WHERE p.sku='BO-SOPHIAMIX-001' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/dc1b9878-1664-419f-8708-0e1c1b746f82/9b7d64d9-4470-4ce7-8f5f-d99d3d5a1807.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/5824129c-83a2-40e3-9e8d-e720fc2dd0df/d8ea80df-240c-4c85-98f7-e31f6b0405b3.webp','Sophia mix phăng quế',0,1 FROM products p
WHERE p.sku='BO-SOPHIAMIX-002' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/5824129c-83a2-40e3-9e8d-e720fc2dd0df/d8ea80df-240c-4c85-98f7-e31f6b0405b3.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/bb823b36-3d9b-4987-a117-11c38812a561/e432650f-3839-42e3-8406-61c135a2904b.webp','Ảnh sản phẩm',0,1 FROM products p
WHERE p.sku='BO-TRAITIM-001' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/bb823b36-3d9b-4987-a117-11c38812a561/e432650f-3839-42e3-8406-61c135a2904b.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/bb823b36-3d9b-4987-a117-11c38812a561/95f47d38-1acd-4a0b-9fca-09e04c52a1c5.webp','Ảnh sản phẩm',1,0 FROM products p
WHERE p.sku='BO-TRAITIM-001' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/bb823b36-3d9b-4987-a117-11c38812a561/95f47d38-1acd-4a0b-9fca-09e04c52a1c5.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/7699793d-5757-4549-93b0-b93eaa5696f4/4c85dd4d-9254-44a4-86b2-f2f72425fd76.webp','Tú cầu mix đồng tiền',0,1 FROM products p
WHERE p.sku='BO-TUCAU-002' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/7699793d-5757-4549-93b0-b93eaa5696f4/4c85dd4d-9254-44a4-86b2-f2f72425fd76.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/ff1907a8-5f13-4443-b583-d47b8557baea/8425df69-6b12-4778-a787-f1e9c75654b6.webp','Tú cầu bơ mix đồng tiền',0,1 FROM products p
WHERE p.sku='BO-TUCAU-003' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/ff1907a8-5f13-4443-b583-d47b8557baea/8425df69-6b12-4778-a787-f1e9c75654b6.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/5d4e2d4b-5286-4571-bb77-3b415a604b86/47ca096f-3be8-4a97-ae65-a06878db111c.webp','(Size XXL) tú cầu mix tròn',0,1 FROM products p
WHERE p.sku='BO-TUCAU-004' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/5d4e2d4b-5286-4571-bb77-3b415a604b86/47ca096f-3be8-4a97-ae65-a06878db111c.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/5d4e2d4b-5286-4571-bb77-3b415a604b86/5f8c9479-3761-4dd5-94d6-e1ea49540aec.webp','(Size XXL) tú cầu mix tròn',1,0 FROM products p
WHERE p.sku='BO-TUCAU-004' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/5d4e2d4b-5286-4571-bb77-3b415a604b86/5f8c9479-3761-4dd5-94d6-e1ea49540aec.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/87040b29-ec8d-479b-b487-bc787a62341c/caf4fe8b-7eb2-45d0-89b7-1c563ee15521.webp','Tú cầu nhỏ nhẹ',0,1 FROM products p
WHERE p.sku='BO-TUCAU-005' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/87040b29-ec8d-479b-b487-bc787a62341c/caf4fe8b-7eb2-45d0-89b7-1c563ee15521.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/05c87b60-b7f2-4733-85cd-d4e2ec76f086/9e60d2e4-a8fe-40f1-8875-452a8d5e6326.webp','Ảnh sản phẩm',0,1 FROM products p
WHERE p.sku='BO-TUCAU-006' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/05c87b60-b7f2-4733-85cd-d4e2ec76f086/9e60d2e4-a8fe-40f1-8875-452a8d5e6326.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/5f10b491-50b7-4324-b0ff-5baa70b49fcb/6ea30f59-eba8-40e8-a633-39c00e55286c.jpg','Tú cầu mix điểm hồng',0,1 FROM products p
WHERE p.sku='BO-TUCAUMIX-001' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/5f10b491-50b7-4324-b0ff-5baa70b49fcb/6ea30f59-eba8-40e8-a633-39c00e55286c.jpg');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/5f10b491-50b7-4324-b0ff-5baa70b49fcb/8b2efbbe-2880-4c05-9e3a-5b57fa630203.jpg','Tú cầu mix điểm hồng',1,0 FROM products p
WHERE p.sku='BO-TUCAUMIX-001' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/5f10b491-50b7-4324-b0ff-5baa70b49fcb/8b2efbbe-2880-4c05-9e3a-5b57fa630203.jpg');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/581afe7d-fd32-47e4-859b-143bf6d59463/584db5b7-d3be-48c7-89b9-3e4d960d33b0.jpg','Tú cầu xanh dương quế',0,1 FROM products p
WHERE p.sku='BO-TUCAUXANHDUONG-002' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/581afe7d-fd32-47e4-859b-143bf6d59463/584db5b7-d3be-48c7-89b9-3e4d960d33b0.jpg');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/581afe7d-fd32-47e4-859b-143bf6d59463/0c9537bb-0fd9-404b-b925-e18f5a4ac45b.jpg','Tú cầu xanh dương quế',1,0 FROM products p
WHERE p.sku='BO-TUCAUXANHDUONG-002' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/581afe7d-fd32-47e4-859b-143bf6d59463/0c9537bb-0fd9-404b-b925-e18f5a4ac45b.jpg');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/0560586f-ee68-4bcf-95df-0e07ddabf0ab/303e00c1-6e97-44ee-b430-c2a86c2d43a5.webp','Tulip hồng nhẹ nhàng',0,1 FROM products p
WHERE p.sku='BO-TULIP-001' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/0560586f-ee68-4bcf-95df-0e07ddabf0ab/303e00c1-6e97-44ee-b430-c2a86c2d43a5.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/0560586f-ee68-4bcf-95df-0e07ddabf0ab/b27c4c8a-257a-49dd-a78b-b8a12b10bc56.webp','Tulip hồng nhẹ nhàng',1,0 FROM products p
WHERE p.sku='BO-TULIP-001' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/0560586f-ee68-4bcf-95df-0e07ddabf0ab/b27c4c8a-257a-49dd-a78b-b8a12b10bc56.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/276fa986-f1ea-4ac9-ace5-1bce10e3c0db/42b56c7c-f145-44e8-bf97-05423ea612c0.webp','Hướng dương mix',0,1 FROM products p
WHERE p.sku='CA-BO-HUONGDUONGMIX-P1UH3P' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/276fa986-f1ea-4ac9-ace5-1bce10e3c0db/42b56c7c-f145-44e8-bf97-05423ea612c0.webp');
INSERT INTO product_images(product_id,path,alt,sort_order,is_primary)
SELECT p.product_id,'assets/images/cashoa_catalog/276fa986-f1ea-4ac9-ace5-1bce10e3c0db/a91bb8f3-0fc2-4ac4-bce8-a1e755af9644.webp','Hướng dương mix',1,0 FROM products p
WHERE p.sku='CA-BO-HUONGDUONGMIX-P1UH3P' AND NOT EXISTS (SELECT 1 FROM product_images x WHERE x.product_id=p.product_id AND x.path='assets/images/cashoa_catalog/276fa986-f1ea-4ac9-ace5-1bce10e3c0db/a91bb8f3-0fc2-4ac4-bce8-a1e755af9644.webp');

-- Available wrapping options for imported products; existing settings retained.
INSERT INTO product_wrapping(product_id,color_id)
SELECT p.product_id,w.color_id FROM products p CROSS JOIN wrapping_colors w
WHERE p.sku IN ('BO-CAMCHUONG-001', 'BO-CAMCHUONG-002', 'BO-CAMCHUONG-003', 'BO-CAMCHUONG-004', 'BO-GARDEN-PINK-001', 'BO-HONGDOECU-001', 'BO-HONGDOECU-002', 'BO-HONGDOECU-003', 'BO-HONGDOECU-004', 'BO-HONGDOECU-005', 'BO-HONGJOLIBEE-001', 'BO-HUONGDUONG-004', 'BO-LAMTINH-001', 'BO-LILY-002', 'BO-LILY-004', 'BO-LILY-005', 'BO-MAUMIX-001', 'BO-MAUMIX-BLUE-001', 'BO-SAOXANHLAMTINH-001', 'BO-SOPHIA-001', 'BO-SOPHIA-002', 'BO-SOPHIA-003', 'BO-SOPHIA-004', 'BO-SOPHIAMIX-001', 'BO-SOPHIAMIX-002', 'BO-TRAITIM-001', 'BO-TUCAU-002', 'BO-TUCAU-003', 'BO-TUCAU-004', 'BO-TUCAU-005', 'BO-TUCAU-006', 'BO-TUCAUMIX-001', 'BO-TUCAUXANHDUONG-002', 'BO-TULIP-001', 'CA-BO-HUONGDUONGMIX-P1UH3P') AND w.color_id IN (1,2,3)
AND NOT EXISTS (SELECT 1 FROM product_wrapping x WHERE x.product_id=p.product_id AND x.color_id=w.color_id);

COMMIT;

-- Verification
SELECT COUNT(*) AS imported_products FROM products WHERE sku IN ('BO-CAMCHUONG-001', 'BO-CAMCHUONG-002', 'BO-CAMCHUONG-003', 'BO-CAMCHUONG-004', 'BO-GARDEN-PINK-001', 'BO-HONGDOECU-001', 'BO-HONGDOECU-002', 'BO-HONGDOECU-003', 'BO-HONGDOECU-004', 'BO-HONGDOECU-005', 'BO-HONGJOLIBEE-001', 'BO-HUONGDUONG-004', 'BO-LAMTINH-001', 'BO-LILY-002', 'BO-LILY-004', 'BO-LILY-005', 'BO-MAUMIX-001', 'BO-MAUMIX-BLUE-001', 'BO-SAOXANHLAMTINH-001', 'BO-SOPHIA-001', 'BO-SOPHIA-002', 'BO-SOPHIA-003', 'BO-SOPHIA-004', 'BO-SOPHIAMIX-001', 'BO-SOPHIAMIX-002', 'BO-TRAITIM-001', 'BO-TUCAU-002', 'BO-TUCAU-003', 'BO-TUCAU-004', 'BO-TUCAU-005', 'BO-TUCAU-006', 'BO-TUCAUMIX-001', 'BO-TUCAUXANHDUONG-002', 'BO-TULIP-001', 'CA-BO-HUONGDUONGMIX-P1UH3P');
SELECT COUNT(*) AS imported_gallery_images FROM product_images i JOIN products p ON p.product_id=i.product_id WHERE p.sku IN ('BO-CAMCHUONG-001', 'BO-CAMCHUONG-002', 'BO-CAMCHUONG-003', 'BO-CAMCHUONG-004', 'BO-GARDEN-PINK-001', 'BO-HONGDOECU-001', 'BO-HONGDOECU-002', 'BO-HONGDOECU-003', 'BO-HONGDOECU-004', 'BO-HONGDOECU-005', 'BO-HONGJOLIBEE-001', 'BO-HUONGDUONG-004', 'BO-LAMTINH-001', 'BO-LILY-002', 'BO-LILY-004', 'BO-LILY-005', 'BO-MAUMIX-001', 'BO-MAUMIX-BLUE-001', 'BO-SAOXANHLAMTINH-001', 'BO-SOPHIA-001', 'BO-SOPHIA-002', 'BO-SOPHIA-003', 'BO-SOPHIA-004', 'BO-SOPHIAMIX-001', 'BO-SOPHIAMIX-002', 'BO-TRAITIM-001', 'BO-TUCAU-002', 'BO-TUCAU-003', 'BO-TUCAU-004', 'BO-TUCAU-005', 'BO-TUCAU-006', 'BO-TUCAUMIX-001', 'BO-TUCAUXANHDUONG-002', 'BO-TULIP-001', 'CA-BO-HUONGDUONGMIX-P1UH3P');


SELECT COUNT(*) AS table_count FROM information_schema.tables WHERE table_schema='cas_hoa' AND table_type='BASE TABLE';
SELECT COUNT(*) AS active_products FROM products WHERE status='active';
