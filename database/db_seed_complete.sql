-- =============================================================
-- QLBA - Dữ liệu mẫu hoàn chỉnh cho tất cả bảng
-- Ngày tạo: 2026-05-24
-- Mật khẩu mẫu: 123456 (bcrypt hash bên dưới)
-- Chạy trong phpMyAdmin: chọn meal_db → tab SQL → paste và chạy
-- =============================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- =============================================================
-- 1. TẠO CÁC BẢNG CÒN THIẾU (nếu chưa có)
-- =============================================================

-- Bảng meal_attendance (thiếu trong db_full_setup.sql)
CREATE TABLE IF NOT EXISTS meal_attendance (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    meal_date DATE NOT NULL,
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    meal_type ENUM('lunch','dinner','both') DEFAULT 'lunch',
    status VARCHAR(50) DEFAULT 'registered',
    registration_time DATETIME NULL,
    cancel_time DATETIME NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_user_date (user_id, meal_date),
    INDEX idx_meal_date (meal_date),
    INDEX idx_user_id (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Bảng suppliers (đúng schema theo PHP API)
CREATE TABLE IF NOT EXISTS suppliers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    company_name VARCHAR(150) NOT NULL,
    contact_person VARCHAR(100) NULL,
    phone VARCHAR(30) NULL,
    email VARCHAR(120) NULL,
    address VARCHAR(255) NULL,
    active TINYINT(1) NOT NULL DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Bảng ingredients (đúng schema theo PHP API)
CREATE TABLE IF NOT EXISTS ingredients (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(120) NOT NULL,
    unit VARCHAR(20) NOT NULL DEFAULT 'kg',
    stock_qty DECIMAL(12,2) NOT NULL DEFAULT 0,
    per_meal_norm DECIMAL(10,4) NOT NULL DEFAULT 0,
    low_stock_threshold DECIMAL(12,2) NOT NULL DEFAULT 0,
    last_unit_price DECIMAL(12,2) NOT NULL DEFAULT 0,
    category ENUM('dry','fresh') NOT NULL DEFAULT 'dry',
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uniq_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Bảng ingredient_orders
CREATE TABLE IF NOT EXISTS ingredient_orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    ingredient_name VARCHAR(150) NOT NULL,
    supplier_id INT,
    quantity_ordered DECIMAL(10,2) NOT NULL,
    unit VARCHAR(30),
    unit_price DECIMAL(10,2) DEFAULT 0,
    total_cost DECIMAL(15,2) DEFAULT 0,
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    expected_date DATE,
    received_date DATE,
    status ENUM('pending','received','cancelled') DEFAULT 'pending',
    notes TEXT,
    created_by INT,
    FOREIGN KEY (supplier_id) REFERENCES suppliers(id) ON DELETE SET NULL,
    FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Bảng meal_complaints
CREATE TABLE IF NOT EXISTS meal_complaints (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    complaint_type VARCHAR(100),
    description TEXT NOT NULL,
    status VARCHAR(50) DEFAULT 'pending',
    response_note TEXT,
    created_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    resolved_date DATETIME,
    FOREIGN KEY (user_id) REFERENCES students(user_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Bảng complaint_files
CREATE TABLE IF NOT EXISTS complaint_files (
    id INT AUTO_INCREMENT PRIMARY KEY,
    complaint_id INT NOT NULL,
    file_path VARCHAR(255) NOT NULL,
    uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (complaint_id) REFERENCES meal_complaints(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Bảng kitchen_ingredients
CREATE TABLE IF NOT EXISTS kitchen_ingredients (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    type VARCHAR(100) NOT NULL DEFAULT 'ingredient',
    unit VARCHAR(50) NOT NULL,
    quantity DECIMAL(12,2) NOT NULL DEFAULT 0,
    unit_price DECIMAL(15,0) NOT NULL DEFAULT 0,
    date_added DATE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Bảng stock_adjustments
CREATE TABLE IF NOT EXISTS stock_adjustments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    ingredient_id INT,
    type ENUM('in','out') NOT NULL DEFAULT 'in',
    qty DECIMAL(12,2) NOT NULL,
    note TEXT,
    date DATE NOT NULL,
    created_by INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (ingredient_id) REFERENCES ingredients(id) ON DELETE SET NULL,
    FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Bảng menu_templates
CREATE TABLE IF NOT EXISTS menu_templates (
    id INT AUTO_INCREMENT PRIMARY KEY,
    template_name VARCHAR(150) NOT NULL,
    description TEXT,
    created_by INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Bảng menu_template_meals
CREATE TABLE IF NOT EXISTS menu_template_meals (
    id INT AUTO_INCREMENT PRIMARY KEY,
    template_id INT NOT NULL,
    day_of_week TINYINT NOT NULL COMMENT '1=Thứ Hai, 7=Chủ Nhật',
    shift ENUM('lunch','dinner') NOT NULL DEFAULT 'lunch',
    meal_name VARCHAR(255) NOT NULL,
    image_url VARCHAR(500) NULL,
    calories INT DEFAULT 0,
    protein_g DECIMAL(6,2) DEFAULT 0,
    carbs_g DECIMAL(6,2) DEFAULT 0,
    fat_g DECIMAL(6,2) DEFAULT 0,
    FOREIGN KEY (template_id) REFERENCES menu_templates(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Bảng notices
CREATE TABLE IF NOT EXISTS notices (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255),
    content TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    expires_at DATETIME
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Bảng daily_menu
CREATE TABLE IF NOT EXISTS daily_menu (
    menu_date DATE PRIMARY KEY,
    lunch TEXT,
    dinner TEXT,
    created_by INT,
    approval_status ENUM('draft','pending_approval','approved','rejected') DEFAULT 'draft',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Bảng ingredient_recipes
CREATE TABLE IF NOT EXISTS ingredient_recipes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    menu_date DATE NOT NULL,
    meal_type ENUM('lunch','dinner') NOT NULL,
    ingredient_id INT NOT NULL,
    quantity_needed DECIMAL(10,2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Bảng inventory_transactions
CREATE TABLE IF NOT EXISTS inventory_transactions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    ingredient_id INT NOT NULL,
    transaction_type ENUM('in','out','adjustment'),
    quantity DECIMAL(10,2) NOT NULL,
    reference_type VARCHAR(50),
    reference_id INT,
    notes TEXT,
    created_by INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Bảng guest_bookings
CREATE TABLE IF NOT EXISTS guest_bookings (
    id INT AUTO_INCREMENT PRIMARY KEY,
    booked_by INT,
    booking_date DATE NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    note TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (booked_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================================
-- 2. THÊM CỘT CÒN THIẾU (migration an toàn)
-- =============================================================

-- Thêm cột meal_type vào meal_attendance nếu thiếu
SET @sql = IF(
    NOT EXISTS (SELECT 1 FROM information_schema.columns
                WHERE table_schema = DATABASE() AND table_name = 'meal_attendance' AND column_name = 'meal_type'),
    'ALTER TABLE meal_attendance ADD COLUMN meal_type ENUM(''lunch'',''dinner'',''both'') DEFAULT ''lunch'' AFTER is_active',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- Thêm cột status vào meal_attendance nếu thiếu
SET @sql2 = IF(
    NOT EXISTS (SELECT 1 FROM information_schema.columns
                WHERE table_schema = DATABASE() AND table_name = 'meal_attendance' AND column_name = 'status'),
    'ALTER TABLE meal_attendance ADD COLUMN status VARCHAR(50) DEFAULT ''registered'' AFTER meal_type',
    'SELECT 1'
);
PREPARE stmt2 FROM @sql2; EXECUTE stmt2; DEALLOCATE PREPARE stmt2;

-- Thêm cột active vào suppliers nếu thiếu
SET @sql3 = IF(
    NOT EXISTS (SELECT 1 FROM information_schema.columns
                WHERE table_schema = DATABASE() AND table_name = 'suppliers' AND column_name = 'active'),
    'ALTER TABLE suppliers ADD COLUMN active TINYINT(1) NOT NULL DEFAULT 1',
    'SELECT 1'
);
PREPARE stmt3 FROM @sql3; EXECUTE stmt3; DEALLOCATE PREPARE stmt3;

-- Thêm company_name vào suppliers nếu chỉ có cột "company"
SET @sql4 = IF(
    EXISTS (SELECT 1 FROM information_schema.columns
            WHERE table_schema = DATABASE() AND table_name = 'suppliers' AND column_name = 'company')
    AND NOT EXISTS (SELECT 1 FROM information_schema.columns
                   WHERE table_schema = DATABASE() AND table_name = 'suppliers' AND column_name = 'company_name'),
    'ALTER TABLE suppliers ADD COLUMN company_name VARCHAR(150) NULL AFTER id',
    'SELECT 1'
);
PREPARE stmt4 FROM @sql4; EXECUTE stmt4; DEALLOCATE PREPARE stmt4;

-- Đồng bộ company -> company_name nếu cần
SET @sql5 = IF(
    EXISTS (SELECT 1 FROM information_schema.columns
            WHERE table_schema = DATABASE() AND table_name = 'suppliers' AND column_name = 'company')
    AND EXISTS (SELECT 1 FROM information_schema.columns
                WHERE table_schema = DATABASE() AND table_name = 'suppliers' AND column_name = 'company_name'),
    'UPDATE suppliers SET company_name = company WHERE company_name IS NULL OR company_name = ''''',
    'SELECT 1'
);
PREPARE stmt5 FROM @sql5; EXECUTE stmt5; DEALLOCATE PREPARE stmt5;

-- Thêm stock_qty vào ingredients nếu chỉ có quantity_in_stock
SET @sql6 = IF(
    EXISTS (SELECT 1 FROM information_schema.columns
            WHERE table_schema = DATABASE() AND table_name = 'ingredients' AND column_name = 'quantity_in_stock')
    AND NOT EXISTS (SELECT 1 FROM information_schema.columns
                   WHERE table_schema = DATABASE() AND table_name = 'ingredients' AND column_name = 'stock_qty'),
    'ALTER TABLE ingredients ADD COLUMN stock_qty DECIMAL(12,2) NOT NULL DEFAULT 0 AFTER unit',
    'SELECT 1'
);
PREPARE stmt6 FROM @sql6; EXECUTE stmt6; DEALLOCATE PREPARE stmt6;

SET @sql7 = IF(
    EXISTS (SELECT 1 FROM information_schema.columns
            WHERE table_schema = DATABASE() AND table_name = 'ingredients' AND column_name = 'quantity_in_stock')
    AND EXISTS (SELECT 1 FROM information_schema.columns
                WHERE table_schema = DATABASE() AND table_name = 'ingredients' AND column_name = 'stock_qty'),
    'UPDATE ingredients SET stock_qty = quantity_in_stock WHERE stock_qty = 0 AND quantity_in_stock > 0',
    'SELECT 1'
);
PREPARE stmt7 FROM @sql7; EXECUTE stmt7; DEALLOCATE PREPARE stmt7;

-- Thêm per_meal_norm vào ingredients nếu thiếu
SET @sql8 = IF(
    NOT EXISTS (SELECT 1 FROM information_schema.columns
                WHERE table_schema = DATABASE() AND table_name = 'ingredients' AND column_name = 'per_meal_norm'),
    'ALTER TABLE ingredients ADD COLUMN per_meal_norm DECIMAL(10,4) NOT NULL DEFAULT 0',
    'SELECT 1'
);
PREPARE stmt8 FROM @sql8; EXECUTE stmt8; DEALLOCATE PREPARE stmt8;

-- Thêm low_stock_threshold vào ingredients nếu thiếu (ánh xạ từ min_threshold)
SET @sql9 = IF(
    NOT EXISTS (SELECT 1 FROM information_schema.columns
                WHERE table_schema = DATABASE() AND table_name = 'ingredients' AND column_name = 'low_stock_threshold'),
    'ALTER TABLE ingredients ADD COLUMN low_stock_threshold DECIMAL(12,2) NOT NULL DEFAULT 0',
    'SELECT 1'
);
PREPARE stmt9 FROM @sql9; EXECUTE stmt9; DEALLOCATE PREPARE stmt9;

SET @sql10 = IF(
    EXISTS (SELECT 1 FROM information_schema.columns
            WHERE table_schema = DATABASE() AND table_name = 'ingredients' AND column_name = 'min_threshold')
    AND EXISTS (SELECT 1 FROM information_schema.columns
                WHERE table_schema = DATABASE() AND table_name = 'ingredients' AND column_name = 'low_stock_threshold'),
    'UPDATE ingredients SET low_stock_threshold = min_threshold WHERE low_stock_threshold = 0 AND min_threshold > 0',
    'SELECT 1'
);
PREPARE stmt10 FROM @sql10; EXECUTE stmt10; DEALLOCATE PREPARE stmt10;

-- Thêm category vào ingredients nếu thiếu
SET @sql11 = IF(
    NOT EXISTS (SELECT 1 FROM information_schema.columns
                WHERE table_schema = DATABASE() AND table_name = 'ingredients' AND column_name = 'category'),
    'ALTER TABLE ingredients ADD COLUMN category ENUM(''dry'',''fresh'') NOT NULL DEFAULT ''dry''',
    'SELECT 1'
);
PREPARE stmt11 FROM @sql11; EXECUTE stmt11; DEALLOCATE PREPARE stmt11;

-- Thêm is_active vào ingredients nếu thiếu
SET @sql12 = IF(
    NOT EXISTS (SELECT 1 FROM information_schema.columns
                WHERE table_schema = DATABASE() AND table_name = 'ingredients' AND column_name = 'is_active'),
    'ALTER TABLE ingredients ADD COLUMN is_active TINYINT(1) NOT NULL DEFAULT 1',
    'SELECT 1'
);
PREPARE stmt12 FROM @sql12; EXECUTE stmt12; DEALLOCATE PREPARE stmt12;

-- Thêm employee_id vào students nếu thiếu (dùng trong get_complaints.php)
SET @sql13 = IF(
    NOT EXISTS (SELECT 1 FROM information_schema.columns
                WHERE table_schema = DATABASE() AND table_name = 'students' AND column_name = 'employee_id'),
    'ALTER TABLE students ADD COLUMN employee_id VARCHAR(50) DEFAULT ''''',
    'SELECT 1'
);
PREPARE stmt13 FROM @sql13; EXECUTE stmt13; DEALLOCATE PREPARE stmt13;

-- Them created_by vao daily_menu neu thieu
SET @sql14 = IF(
    NOT EXISTS (SELECT 1 FROM information_schema.columns
                WHERE table_schema = DATABASE() AND table_name = 'daily_menu' AND column_name = 'created_by'),
    'ALTER TABLE daily_menu ADD COLUMN created_by INT NULL',
    'SELECT 1'
);
PREPARE stmt14 FROM @sql14; EXECUTE stmt14; DEALLOCATE PREPARE stmt14;

-- Them approval_status vao daily_menu neu thieu
SET @sql15 = IF(
    NOT EXISTS (SELECT 1 FROM information_schema.columns
                WHERE table_schema = DATABASE() AND table_name = 'daily_menu' AND column_name = 'approval_status'),
    'ALTER TABLE daily_menu ADD COLUMN approval_status ENUM(''draft'',''pending_approval'',''approved'',''rejected'') DEFAULT ''draft''',
    'SELECT 1'
);
PREPARE stmt15 FROM @sql15; EXECUTE stmt15; DEALLOCATE PREPARE stmt15;

-- Them created_at vao daily_menu neu thieu
SET @sql16 = IF(
    NOT EXISTS (SELECT 1 FROM information_schema.columns
                WHERE table_schema = DATABASE() AND table_name = 'daily_menu' AND column_name = 'created_at'),
    'ALTER TABLE daily_menu ADD COLUMN created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP',
    'SELECT 1'
);
PREPARE stmt16 FROM @sql16; EXECUTE stmt16; DEALLOCATE PREPARE stmt16;

-- Them description vao meal_complaints neu thieu
SET @sql17 = IF(
    NOT EXISTS (SELECT 1 FROM information_schema.columns
                WHERE table_schema = DATABASE() AND table_name = 'meal_complaints' AND column_name = 'description'),
    'ALTER TABLE meal_complaints ADD COLUMN description TEXT NOT NULL DEFAULT ''''',
    'SELECT 1'
);
PREPARE stmt17 FROM @sql17; EXECUTE stmt17; DEALLOCATE PREPARE stmt17;

-- Them complaint_type vao meal_complaints neu thieu
SET @sql18 = IF(
    NOT EXISTS (SELECT 1 FROM information_schema.columns
                WHERE table_schema = DATABASE() AND table_name = 'meal_complaints' AND column_name = 'complaint_type'),
    'ALTER TABLE meal_complaints ADD COLUMN complaint_type VARCHAR(100) NULL',
    'SELECT 1'
);
PREPARE stmt18 FROM @sql18; EXECUTE stmt18; DEALLOCATE PREPARE stmt18;

-- Them response_note vao meal_complaints neu thieu
SET @sql19 = IF(
    NOT EXISTS (SELECT 1 FROM information_schema.columns
                WHERE table_schema = DATABASE() AND table_name = 'meal_complaints' AND column_name = 'response_note'),
    'ALTER TABLE meal_complaints ADD COLUMN response_note TEXT NULL',
    'SELECT 1'
);
PREPARE stmt19 FROM @sql19; EXECUTE stmt19; DEALLOCATE PREPARE stmt19;

-- Them resolved_date vao meal_complaints neu thieu
SET @sql20 = IF(
    NOT EXISTS (SELECT 1 FROM information_schema.columns
                WHERE table_schema = DATABASE() AND table_name = 'meal_complaints' AND column_name = 'resolved_date'),
    'ALTER TABLE meal_complaints ADD COLUMN resolved_date DATETIME NULL',
    'SELECT 1'
);
PREPARE stmt20 FROM @sql20; EXECUTE stmt20; DEALLOCATE PREPARE stmt20;

-- Them created_date vao meal_complaints neu thieu
SET @sql21 = IF(
    NOT EXISTS (SELECT 1 FROM information_schema.columns
                WHERE table_schema = DATABASE() AND table_name = 'meal_complaints' AND column_name = 'created_date'),
    'ALTER TABLE meal_complaints ADD COLUMN created_date DATETIME DEFAULT CURRENT_TIMESTAMP',
    'SELECT 1'
);
PREPARE stmt21 FROM @sql21; EXECUTE stmt21; DEALLOCATE PREPARE stmt21;

-- Them status vao meal_complaints neu thieu
SET @sql22 = IF(
    NOT EXISTS (SELECT 1 FROM information_schema.columns
                WHERE table_schema = DATABASE() AND table_name = 'meal_complaints' AND column_name = 'status'),
    'ALTER TABLE meal_complaints ADD COLUMN status VARCHAR(50) DEFAULT ''pending''',
    'SELECT 1'
);
PREPARE stmt22 FROM @sql22; EXECUTE stmt22; DEALLOCATE PREPARE stmt22;

-- Them content vao notices neu thieu
SET @sql23 = IF(
    NOT EXISTS (SELECT 1 FROM information_schema.columns
                WHERE table_schema = DATABASE() AND table_name = 'notices' AND column_name = 'content'),
    'ALTER TABLE notices ADD COLUMN content TEXT NULL',
    'SELECT 1'
);
PREPARE stmt23 FROM @sql23; EXECUTE stmt23; DEALLOCATE PREPARE stmt23;

-- Them expires_at vao notices neu thieu
SET @sql24 = IF(
    NOT EXISTS (SELECT 1 FROM information_schema.columns
                WHERE table_schema = DATABASE() AND table_name = 'notices' AND column_name = 'expires_at'),
    'ALTER TABLE notices ADD COLUMN expires_at DATETIME NULL',
    'SELECT 1'
);
PREPARE stmt24 FROM @sql24; EXECUTE stmt24; DEALLOCATE PREPARE stmt24;

-- Them title vao notices neu thieu
SET @sql25 = IF(
    NOT EXISTS (SELECT 1 FROM information_schema.columns
                WHERE table_schema = DATABASE() AND table_name = 'notices' AND column_name = 'title'),
    'ALTER TABLE notices ADD COLUMN title VARCHAR(255) NULL',
    'SELECT 1'
);
PREPARE stmt25 FROM @sql25; EXECUTE stmt25; DEALLOCATE PREPARE stmt25;

-- Them notes vao ingredient_orders neu thieu
SET @sql26 = IF(
    NOT EXISTS (SELECT 1 FROM information_schema.columns
                WHERE table_schema = DATABASE() AND table_name = 'ingredient_orders' AND column_name = 'notes'),
    'ALTER TABLE ingredient_orders ADD COLUMN notes TEXT NULL',
    'SELECT 1'
);
PREPARE stmt26 FROM @sql26; EXECUTE stmt26; DEALLOCATE PREPARE stmt26;

-- Them total_cost vao ingredient_orders neu thieu
SET @sql27 = IF(
    NOT EXISTS (SELECT 1 FROM information_schema.columns
                WHERE table_schema = DATABASE() AND table_name = 'ingredient_orders' AND column_name = 'total_cost'),
    'ALTER TABLE ingredient_orders ADD COLUMN total_cost DECIMAL(15,2) DEFAULT 0',
    'SELECT 1'
);
PREPARE stmt27 FROM @sql27; EXECUTE stmt27; DEALLOCATE PREPARE stmt27;

-- Them received_date vao ingredient_orders neu thieu
SET @sql28 = IF(
    NOT EXISTS (SELECT 1 FROM information_schema.columns
                WHERE table_schema = DATABASE() AND table_name = 'ingredient_orders' AND column_name = 'received_date'),
    'ALTER TABLE ingredient_orders ADD COLUMN received_date DATE NULL',
    'SELECT 1'
);
PREPARE stmt28 FROM @sql28; EXECUTE stmt28; DEALLOCATE PREPARE stmt28;

-- Them expected_date vao ingredient_orders neu thieu
SET @sql29 = IF(
    NOT EXISTS (SELECT 1 FROM information_schema.columns
                WHERE table_schema = DATABASE() AND table_name = 'ingredient_orders' AND column_name = 'expected_date'),
    'ALTER TABLE ingredient_orders ADD COLUMN expected_date DATE NULL',
    'SELECT 1'
);
PREPARE stmt29 FROM @sql29; EXECUTE stmt29; DEALLOCATE PREPARE stmt29;

-- =============================================================
-- 3. USERS (mat khau: 123456)
-- =============================================================
INSERT INTO users (id, role, name, email, password, is_approved, is_blocked) VALUES
(1,  'admin',        'Nguyễn Văn Hùng',   'admin@qlba.local',          '$2y$10$9vw521D5qjcC/5dTeNpApelwHE3CfRtkeiddIq7TohxEyWtFPKXNm', 1, 0),
(2,  'kitchen_staff','Trần Minh An',       'beptruong@qlba.local',      '$2y$10$9vw521D5qjcC/5dTeNpApelwHE3CfRtkeiddIq7TohxEyWtFPKXNm', 1, 0),
(3,  'kitchen_staff','Lê Quốc Bảo',       'bepphu@qlba.local',         '$2y$10$9vw521D5qjcC/5dTeNpApelwHE3CfRtkeiddIq7TohxEyWtFPKXNm', 1, 0),
(4,  'employee',     'Phạm Thị Thảo',     'phamthithao@qlba.local',    '$2y$10$9vw521D5qjcC/5dTeNpApelwHE3CfRtkeiddIq7TohxEyWtFPKXNm', 1, 0),
(5,  'employee',     'Nguyễn Văn Quân',   'nguyenvanquan@qlba.local',  '$2y$10$9vw521D5qjcC/5dTeNpApelwHE3CfRtkeiddIq7TohxEyWtFPKXNm', 1, 0),
(6,  'employee',     'Trần Thị Bích',     'tranthibich@qlba.local',    '$2y$10$9vw521D5qjcC/5dTeNpApelwHE3CfRtkeiddIq7TohxEyWtFPKXNm', 1, 0),
(7,  'employee',     'Lê Minh Anh',       'leminhanh@qlba.local',      '$2y$10$9vw521D5qjcC/5dTeNpApelwHE3CfRtkeiddIq7TohxEyWtFPKXNm', 1, 0),
(8,  'employee',     'Võ Thị Lan',        'vothilan@qlba.local',       '$2y$10$9vw521D5qjcC/5dTeNpApelwHE3CfRtkeiddIq7TohxEyWtFPKXNm', 1, 0),
(9,  'employee',     'Đặng Hữu Phúc',     'danghuuphuc@qlba.local',    '$2y$10$9vw521D5qjcC/5dTeNpApelwHE3CfRtkeiddIq7TohxEyWtFPKXNm', 1, 0),
(10, 'employee',     'Hoàng Thị Nga',     'hoangthinga@qlba.local',    '$2y$10$9vw521D5qjcC/5dTeNpApelwHE3CfRtkeiddIq7TohxEyWtFPKXNm', 1, 0)
ON DUPLICATE KEY UPDATE
    role=VALUES(role), name=VALUES(name), email=VALUES(email),
    password=VALUES(password), is_approved=VALUES(is_approved), is_blocked=VALUES(is_blocked);

-- =============================================================
-- 4. STUDENTS (hồ sơ nhân viên)
-- =============================================================
INSERT INTO students (id, user_id, full_name, student_id_no, employee_id, department, employee_type, subsidy_rate, phone, wallet_balance) VALUES
(1, 4,  'Phạm Thị Thảo',   'NV004', 'NV004', 'Kế Toán',          'production', 0.00, '0901234001', 0),
(2, 5,  'Nguyễn Văn Quân', 'NV005', 'NV005', 'Kinh Doanh',       'production', 0.00, '0901234002', 0),
(3, 6,  'Trần Thị Bích',   'NV006', 'NV006', 'Hành Chính',       'production', 0.00, '0901234003', 0),
(4, 7,  'Lê Minh Anh',     'NV007', 'NV007', 'IT',               'production', 0.00, '0901234004', 0),
(5, 8,  'Võ Thị Lan',      'NV008', 'NV008', 'Nhân Sự',          'production', 0.00, '0901234005', 0),
(6, 9,  'Đặng Hữu Phúc',   'NV009', 'NV009', 'Kỹ Thuật',        'production', 0.00, '0901234006', 0),
(7, 10, 'Hoàng Thị Nga',   'NV010', 'NV010', 'Kinh Doanh',       'production', 0.00, '0901234007', 0)
ON DUPLICATE KEY UPDATE
    full_name=VALUES(full_name), student_id_no=VALUES(student_id_no),
    employee_id=VALUES(employee_id), department=VALUES(department),
    employee_type=VALUES(employee_type), phone=VALUES(phone);

-- =============================================================
-- 5. SUPPLIERS (nhà cung cấp)
-- =============================================================
INSERT INTO suppliers (id, company_name, contact_person, phone, email, address, active) VALUES
(1, 'Công ty Rau Củ An Phú',       'Trần Minh An',    '0283000001', 'contact@anphu.vn',        'Bình Chánh, TP.HCM',  1),
(2, 'Thực Phẩm Miền Nam',          'Nguyễn Thị Bình', '0283000002', 'sales@miennamfood.vn',    'Quận 12, TP.HCM',     1),
(3, 'Gia Vị Việt Hưng',            'Phạm Quốc Hưng',  '0283000003', 'info@viethung.vn',        'Hóc Môn, TP.HCM',     1),
(4, 'Trứng Sạch Đồng Nai',         'Lê Văn Long',     '0251000004', 'hello@trungsachdn.vn',    'Biên Hòa, Đồng Nai',  1),
(5, 'Thủy Hải Sản Tươi Sống',      'Mai Thị Hoa',     '0283000005', 'hai.san.tuoisong@vn.vn',  'Quận 4, TP.HCM',      1)
ON DUPLICATE KEY UPDATE
    company_name=VALUES(company_name), contact_person=VALUES(contact_person),
    phone=VALUES(phone), email=VALUES(email), address=VALUES(address), active=VALUES(active);

-- =============================================================
-- 6. DAILY_MENU (thực đơn 14 ngày)
-- =============================================================
INSERT INTO daily_menu (menu_date, lunch, dinner, created_by, approval_status) VALUES
('2026-05-17', 'Cơm trắng; Thịt heo kho tiêu; Canh rau cải; Dưa muối',        'Cơm trắng; Cá basa kho tộ; Cà rốt luộc',           2, 'approved'),
('2026-05-18', 'Cơm trắng; Gà chiên nước mắm; Rau muống xào tỏi; Canh bí',    'Cơm trắng; Trứng hấp; Canh cải thảo',              2, 'approved'),
('2026-05-19', 'Cơm trắng; Bò xào hành tây; Đậu hũ chiên; Canh rau củ',       'Cơm trắng; Thịt heo rim mặn; Bắp cải luộc',        2, 'approved'),
('2026-05-20', 'Cơm trắng; Cá basa sốt cà; Rau cải xào; Canh chua',           'Cơm trắng; Thịt heo kho dừa; Đậu que luộc',        2, 'approved'),
('2026-05-21', 'Cơm tấm sườn non; Bì chả; Đồ chua; Nước mắm',                 'Cơm trắng; Cá kho gừng; Canh khổ qua',             2, 'approved'),
('2026-05-22', 'Cơm trắng; Thịt gà kho gừng; Cải xanh luộc; Canh bầu',       'Cơm trắng; Cá chiên giòn; Dưa cải muối',           2, 'approved'),
('2026-05-23', 'Cơm trắng; Trứng chiên hành; Rau cải luộc; Đậu hũ',           'Cơm trắng; Thịt bò xào rau cần; Canh rau củ',     2, 'approved'),
('2026-05-24', 'Cơm trắng; Thịt heo chiên sả ớt; Rau muống xào; Canh bí đỏ', 'Cơm trắng; Cá basa hấp gừng; Cà rốt xào',         2, 'approved'),
('2026-05-25', 'Cơm trắng; Gà luộc chấm muối tiêu; Rau sống; Canh cải',       'Cơm trắng; Thịt heo kho trứng; Rau muống luộc',   2, 'approved'),
('2026-05-26', 'Cơm trắng; Cá basa chiên giòn; Rau cải xào; Canh mồng tơi',   'Cơm trắng; Đậu hũ sốt nấm; Canh rau cải',         2, 'approved'),
('2026-05-27', 'Cơm trắng; Sườn heo nướng; Salad rau củ; Canh bí',            'Cơm trắng; Bò kho; Bánh mì',                       2, 'draft'),
('2026-05-28', 'Cơm trắng; Gà xào sả ớt; Rau cải luộc; Canh chua cá',        'Cơm trắng; Thịt heo xào hành; Canh bầu',           2, 'draft'),
('2026-05-29', 'Cơm trắng; Thịt bò lúc lắc; Rau muống xào; Canh rau củ',     'Cơm trắng; Cá kho tiêu; Đậu cô ve luộc',           2, 'draft'),
('2026-05-30', 'Cơm trắng; Trứng chiên cà chua; Bắp cải xào; Canh rau cải',  'Cơm trắng; Thịt heo quay; Dưa cải muối',           2, 'draft')
ON DUPLICATE KEY UPDATE
    lunch=VALUES(lunch), dinner=VALUES(dinner),
    created_by=VALUES(created_by), approval_status=VALUES(approval_status);

-- =============================================================
-- 7. INGREDIENTS (nguyên liệu)
-- =============================================================
INSERT INTO ingredients (id, name, unit, stock_qty, per_meal_norm, low_stock_threshold, last_unit_price, category, is_active) VALUES
(1,  'Gạo Tẻ',          'kg',   185.00, 0.200, 40.00,  17200, 'dry',   1),
(2,  'Thịt Heo Nạc',    'kg',    38.00, 0.120, 12.00,  98000, 'fresh', 1),
(3,  'Cá Basa Fillet',  'kg',    32.00, 0.110, 10.00,  92000, 'fresh', 1),
(4,  'Gà Nguyên Con',   'kg',    25.00, 0.150, 8.00,   75000, 'fresh', 1),
(5,  'Thịt Bò',         'kg',    15.00, 0.100,  5.00, 165000, 'fresh', 1),
(6,  'Rau Cải Xanh',    'kg',    52.00, 0.080, 15.00,  22000, 'fresh', 1),
(7,  'Cà Rốt',          'kg',    28.00, 0.060, 8.00,   20000, 'fresh', 1),
(8,  'Trứng Gà',        'quả',  310.00, 0.050, 80.00,   2500, 'fresh', 1),
(9,  'Dầu Ăn',          'lít',   26.00, 0.010, 8.00,   47000, 'dry',   1),
(10, 'Nước Mắm',        'lít',   16.00, 0.010, 5.00,   65000, 'dry',   1),
(11, 'Muối',            'kg',    12.00, 0.005, 3.00,    8000, 'dry',   1),
(12, 'Đường Cát',       'kg',     8.00, 0.005, 2.00,   22000, 'dry',   1),
(13, 'Tỏi',             'kg',     4.50, 0.010, 2.00,   60000, 'fresh', 1),
(14, 'Hành Tím',        'kg',     5.00, 0.010, 2.00,   45000, 'fresh', 1),
(15, 'Bí Đỏ',           'kg',    18.00, 0.080, 6.00,   18000, 'fresh', 1)
ON DUPLICATE KEY UPDATE
    unit=VALUES(unit), stock_qty=VALUES(stock_qty), per_meal_norm=VALUES(per_meal_norm),
    low_stock_threshold=VALUES(low_stock_threshold), last_unit_price=VALUES(last_unit_price),
    category=VALUES(category), is_active=VALUES(is_active);

-- =============================================================
-- 8. MEAL_ATTENDANCE (đăng ký suất ăn - 14 ngày qua)
-- =============================================================
-- Ngày 2026-05-17
INSERT INTO meal_attendance (user_id, meal_date, is_active, meal_type, status, registration_time) VALUES
(4, '2026-05-17', 1, 'both',   'checked_in',  '2026-05-16 08:30:00'),
(5, '2026-05-17', 1, 'lunch',  'checked_in',  '2026-05-16 09:00:00'),
(6, '2026-05-17', 1, 'both',   'checked_in',  '2026-05-16 10:00:00'),
(7, '2026-05-17', 0, 'lunch',  'cancelled',   '2026-05-16 09:30:00'),
(8, '2026-05-17', 1, 'lunch',  'checked_in',  '2026-05-16 08:45:00'),
(9, '2026-05-17', 1, 'both',   'checked_in',  '2026-05-16 11:00:00'),
(10,'2026-05-17', 1, 'dinner', 'checked_in',  '2026-05-16 10:30:00')
ON DUPLICATE KEY UPDATE is_active=VALUES(is_active), meal_type=VALUES(meal_type), status=VALUES(status);

-- Ngày 2026-05-18
INSERT INTO meal_attendance (user_id, meal_date, is_active, meal_type, status, registration_time) VALUES
(4, '2026-05-18', 1, 'both',   'checked_in',  '2026-05-17 08:00:00'),
(5, '2026-05-18', 1, 'both',   'checked_in',  '2026-05-17 08:15:00'),
(6, '2026-05-18', 0, 'lunch',  'cancelled',   '2026-05-17 07:30:00'),
(7, '2026-05-18', 1, 'lunch',  'checked_in',  '2026-05-17 09:00:00'),
(8, '2026-05-18', 1, 'both',   'checked_in',  '2026-05-17 08:30:00'),
(9, '2026-05-18', 1, 'lunch',  'checked_in',  '2026-05-17 10:00:00'),
(10,'2026-05-18', 1, 'both',   'checked_in',  '2026-05-17 09:30:00')
ON DUPLICATE KEY UPDATE is_active=VALUES(is_active), meal_type=VALUES(meal_type), status=VALUES(status);

-- Ngày 2026-05-19
INSERT INTO meal_attendance (user_id, meal_date, is_active, meal_type, status, registration_time) VALUES
(4, '2026-05-19', 1, 'lunch',  'checked_in',  '2026-05-18 08:00:00'),
(5, '2026-05-19', 1, 'both',   'checked_in',  '2026-05-18 08:10:00'),
(6, '2026-05-19', 1, 'both',   'no_show',     '2026-05-18 08:20:00'),
(7, '2026-05-19', 1, 'both',   'checked_in',  '2026-05-18 08:30:00'),
(8, '2026-05-19', 0, 'lunch',  'cancelled',   '2026-05-18 07:45:00'),
(9, '2026-05-19', 1, 'both',   'checked_in',  '2026-05-18 09:00:00'),
(10,'2026-05-19', 1, 'lunch',  'checked_in',  '2026-05-18 08:50:00')
ON DUPLICATE KEY UPDATE is_active=VALUES(is_active), meal_type=VALUES(meal_type), status=VALUES(status);

-- Ngày 2026-05-20
INSERT INTO meal_attendance (user_id, meal_date, is_active, meal_type, status, registration_time) VALUES
(4, '2026-05-20', 1, 'both',   'checked_in',  '2026-05-19 08:00:00'),
(5, '2026-05-20', 1, 'both',   'checked_in',  '2026-05-19 09:00:00'),
(6, '2026-05-20', 1, 'lunch',  'checked_in',  '2026-05-19 10:00:00'),
(7, '2026-05-20', 1, 'both',   'checked_in',  '2026-05-19 08:45:00'),
(8, '2026-05-20', 1, 'both',   'checked_in',  '2026-05-19 08:30:00'),
(9, '2026-05-20', 0, 'lunch',  'cancelled',   '2026-05-19 07:00:00'),
(10,'2026-05-20', 1, 'both',   'checked_in',  '2026-05-19 11:00:00')
ON DUPLICATE KEY UPDATE is_active=VALUES(is_active), meal_type=VALUES(meal_type), status=VALUES(status);

-- Ngày 2026-05-21
INSERT INTO meal_attendance (user_id, meal_date, is_active, meal_type, status, registration_time) VALUES
(4, '2026-05-21', 1, 'both',   'checked_in',  '2026-05-20 08:00:00'),
(5, '2026-05-21', 1, 'lunch',  'no_show',     '2026-05-20 08:05:00'),
(6, '2026-05-21', 1, 'both',   'checked_in',  '2026-05-20 08:10:00'),
(7, '2026-05-21', 1, 'both',   'checked_in',  '2026-05-20 08:15:00'),
(8, '2026-05-21', 1, 'lunch',  'checked_in',  '2026-05-20 08:20:00'),
(9, '2026-05-21', 1, 'both',   'checked_in',  '2026-05-20 09:00:00'),
(10,'2026-05-21', 0, 'dinner', 'cancelled',   '2026-05-20 07:30:00')
ON DUPLICATE KEY UPDATE is_active=VALUES(is_active), meal_type=VALUES(meal_type), status=VALUES(status);

-- Ngày 2026-05-22
INSERT INTO meal_attendance (user_id, meal_date, is_active, meal_type, status, registration_time) VALUES
(4, '2026-05-22', 1, 'both',   'checked_in',  '2026-05-21 08:00:00'),
(5, '2026-05-22', 1, 'both',   'checked_in',  '2026-05-21 08:00:00'),
(6, '2026-05-22', 1, 'both',   'checked_in',  '2026-05-21 08:00:00'),
(7, '2026-05-22', 1, 'lunch',  'checked_in',  '2026-05-21 08:00:00'),
(8, '2026-05-22', 0, 'both',   'cancelled',   '2026-05-21 07:00:00'),
(9, '2026-05-22', 1, 'both',   'checked_in',  '2026-05-21 10:00:00'),
(10,'2026-05-22', 1, 'lunch',  'checked_in',  '2026-05-21 09:00:00')
ON DUPLICATE KEY UPDATE is_active=VALUES(is_active), meal_type=VALUES(meal_type), status=VALUES(status);

-- Ngày 2026-05-23
INSERT INTO meal_attendance (user_id, meal_date, is_active, meal_type, status, registration_time) VALUES
(4, '2026-05-23', 1, 'both',   'checked_in',  '2026-05-22 08:00:00'),
(5, '2026-05-23', 1, 'both',   'checked_in',  '2026-05-22 08:00:00'),
(6, '2026-05-23', 1, 'lunch',  'checked_in',  '2026-05-22 08:00:00'),
(7, '2026-05-23', 1, 'both',   'no_show',     '2026-05-22 08:00:00'),
(8, '2026-05-23', 1, 'both',   'checked_in',  '2026-05-22 08:00:00'),
(9, '2026-05-23', 1, 'lunch',  'checked_in',  '2026-05-22 08:00:00'),
(10,'2026-05-23', 1, 'both',   'checked_in',  '2026-05-22 08:00:00')
ON DUPLICATE KEY UPDATE is_active=VALUES(is_active), meal_type=VALUES(meal_type), status=VALUES(status);

-- Ngày 2026-05-24 (hôm nay - trạng thái checked_in một phần)
INSERT INTO meal_attendance (user_id, meal_date, is_active, meal_type, status, registration_time) VALUES
(4, '2026-05-24', 1, 'both',   'checked_in',  '2026-05-23 08:00:00'),
(5, '2026-05-24', 1, 'both',   'checked_in',  '2026-05-23 09:00:00'),
(6, '2026-05-24', 1, 'lunch',  'checked_in',  '2026-05-23 08:30:00'),
(7, '2026-05-24', 1, 'both',   'registered',  '2026-05-23 10:00:00'),
(8, '2026-05-24', 1, 'lunch',  'registered',  '2026-05-23 08:00:00'),
(9, '2026-05-24', 1, 'both',   'registered',  '2026-05-23 11:00:00'),
(10,'2026-05-24', 0, 'lunch',  'cancelled',   '2026-05-23 07:00:00')
ON DUPLICATE KEY UPDATE is_active=VALUES(is_active), meal_type=VALUES(meal_type), status=VALUES(status);

-- Ngày mai 2026-05-25 (đăng ký trước)
INSERT INTO meal_attendance (user_id, meal_date, is_active, meal_type, status, registration_time) VALUES
(4, '2026-05-25', 1, 'both',   'registered',  '2026-05-24 08:00:00'),
(5, '2026-05-25', 1, 'lunch',  'registered',  '2026-05-24 08:00:00'),
(6, '2026-05-25', 1, 'both',   'registered',  '2026-05-24 08:00:00'),
(7, '2026-05-25', 1, 'both',   'registered',  '2026-05-24 08:00:00'),
(8, '2026-05-25', 1, 'dinner', 'registered',  '2026-05-24 08:00:00'),
(9, '2026-05-25', 1, 'both',   'registered',  '2026-05-24 08:00:00')
ON DUPLICATE KEY UPDATE is_active=VALUES(is_active), meal_type=VALUES(meal_type), status=VALUES(status);

-- Ngày 2026-05-26
INSERT INTO meal_attendance (user_id, meal_date, is_active, meal_type, status, registration_time) VALUES
(4, '2026-05-26', 1, 'both',   'registered',  '2026-05-24 09:00:00'),
(5, '2026-05-26', 1, 'both',   'registered',  '2026-05-24 09:00:00'),
(7, '2026-05-26', 1, 'lunch',  'registered',  '2026-05-24 09:00:00'),
(9, '2026-05-26', 1, 'both',   'registered',  '2026-05-24 09:00:00'),
(10,'2026-05-26', 1, 'dinner', 'registered',  '2026-05-24 09:00:00')
ON DUPLICATE KEY UPDATE is_active=VALUES(is_active), meal_type=VALUES(meal_type), status=VALUES(status);

-- =============================================================
-- 9. INGREDIENT_ORDERS (đơn đặt hàng nguyên liệu)
-- =============================================================
INSERT INTO ingredient_orders (id, ingredient_name, supplier_id, quantity_ordered, unit, unit_price, total_cost, order_date, expected_date, received_date, status, notes, created_by) VALUES
(1, 'Gạo Tẻ',         1, 200.00, 'kg',   17200, 3440000, '2026-05-17 09:00:00', '2026-05-18', '2026-05-18', 'received',  'Đơn gạo tuần 3',                    2),
(2, 'Thịt Heo Nạc',   2,  60.00, 'kg',   98000, 5880000, '2026-05-19 08:30:00', '2026-05-20', '2026-05-20', 'received',  'Giao sáng sớm trước 6h',            2),
(3, 'Cá Basa Fillet', 5,  40.00, 'kg',   92000, 3680000, '2026-05-20 10:00:00', '2026-05-21', '2026-05-21', 'received',  'Cá tươi, giao lạnh',                2),
(4, 'Dầu Ăn',         3,  30.00, 'lít',  47000, 1410000, '2026-05-21 11:00:00', '2026-05-23', NULL,         'pending',   'Dầu cọ nhãn Tường An',              3),
(5, 'Gà Nguyên Con',  2,  20.00, 'kg',   75000, 1500000, '2026-05-22 09:00:00', '2026-05-24', NULL,         'pending',   'Gà ta làm sẵn',                     2),
(6, 'Rau Cải Xanh',   1,  30.00, 'kg',   22000,  660000, '2026-05-22 14:00:00', '2026-05-23', '2026-05-23', 'received',  'Rau sáng sớm',                      3),
(7, 'Trứng Gà',       4, 500.00, 'quả',   2500, 1250000, '2026-05-23 08:00:00', '2026-05-25', NULL,         'pending',   'Trứng sạch size M',                 2),
(8, 'Thịt Bò',        2,  10.00, 'kg',  165000, 1650000, '2026-05-23 15:00:00', '2026-05-26', NULL,         'cancelled', 'Hủy do hết ngân sách tuần này',     2)
ON DUPLICATE KEY UPDATE
    ingredient_name=VALUES(ingredient_name), quantity_ordered=VALUES(quantity_ordered),
    unit_price=VALUES(unit_price), total_cost=VALUES(total_cost), status=VALUES(status);

-- =============================================================
-- 10. MEAL_COMPLAINTS (khiếu nại bếp ăn)
-- =============================================================
INSERT INTO meal_complaints (id, user_id, complaint_type, description, status, response_note, created_date, resolved_date) VALUES
(1, 4, 'food_quality', 'Món thịt kho ngày 20/05 quá mặn, không ăn được. Đề nghị bếp điều chỉnh lượng muối.', 'resolved', 'Cảm ơn phản hồi. Bếp đã điều chỉnh công thức giảm muối 20% từ tuần sau.', '2026-05-20 12:30:00', '2026-05-21 09:00:00'),
(2, 5, 'portion',      'Suất ăn ngày 21/05 phần cơm quá ít, không đủ no. Nhân viên làm ca dài cần ăn nhiều hơn.', 'resolved', 'Đã tăng phần cơm thêm 20% từ tuần này. Xin lỗi vì bất tiện.', '2026-05-21 13:00:00', '2026-05-22 08:30:00'),
(3, 6, 'hygiene',      'Phát hiện tóc trong món canh bữa trưa ngày 22/05. Đây là vấn đề vệ sinh nghiêm trọng.', 'resolved', 'Đã nhắc nhở toàn bộ nhân viên bếp đội mũ và lưới tóc đúng quy định.', '2026-05-22 12:15:00', '2026-05-22 14:00:00'),
(4, 7, 'service',      'Thức ăn hết sớm trước 12h30, nhiều nhân viên ca sau không có gì ăn. Cần phân chia hợp lý hơn.', 'pending', NULL, '2026-05-23 12:45:00', NULL),
(5, 8, 'food_quality', 'Cá basa ngày 24/05 có mùi lạ, không tươi. Đề nghị kiểm tra nguồn nguyên liệu đầu vào.', 'pending', NULL, '2026-05-24 11:30:00', NULL)
ON DUPLICATE KEY UPDATE
    complaint_type=VALUES(complaint_type), description=VALUES(description),
    status=VALUES(status), response_note=VALUES(response_note),
    created_date=VALUES(created_date), resolved_date=VALUES(resolved_date);

-- =============================================================
-- 11. COMPLAINT_FILES
-- =============================================================
INSERT INTO complaint_files (id, complaint_id, file_path, uploaded_at) VALUES
(1, 3, 'uploads/complaints/complaint_3_photo1.jpg', '2026-05-22 12:16:00'),
(2, 5, 'uploads/complaints/complaint_5_photo1.jpg', '2026-05-24 11:31:00'),
(3, 5, 'uploads/complaints/complaint_5_photo2.jpg', '2026-05-24 11:31:00')
ON DUPLICATE KEY UPDATE file_path=VALUES(file_path);

-- =============================================================
-- 12. KITCHEN_INGREDIENTS
-- =============================================================
INSERT INTO kitchen_ingredients (id, name, type, unit, quantity, unit_price, date_added) VALUES
(1,  'Gạo Tẻ Thượng Hạng',   'ingredient', 'kg',   180,  17500, '2026-05-18'),
(2,  'Thịt Heo Vai',          'ingredient', 'kg',    45,  95000, '2026-05-20'),
(3,  'Cá Basa Fillet',        'ingredient', 'kg',    35,  90000, '2026-05-21'),
(4,  'Rau Cải Xanh',          'ingredient', 'kg',    50,  22000, '2026-05-22'),
(5,  'Trứng Gà Size M',       'ingredient', 'quả',  300,   2500, '2026-05-23'),
(6,  'Dầu Ăn Tường An 5L',   'supply',     'can',    5,  235000,'2026-05-20'),
(7,  'Nước Mắm Chinsu 750ml', 'supply',     'chai',  10,  45000, '2026-05-19'),
(8,  'Muối I-ốt',             'supply',     'kg',    10,   8000, '2026-05-17'),
(9,  'Đường Cát Trắng',       'supply',     'kg',     8,  22000, '2026-05-17'),
(10, 'Tỏi Khô',               'ingredient', 'kg',     5,  60000, '2026-05-22')
ON DUPLICATE KEY UPDATE
    type=VALUES(type), unit=VALUES(unit), quantity=VALUES(quantity), unit_price=VALUES(unit_price);

-- =============================================================
-- 13. NOTICES (thông báo)
-- =============================================================
INSERT INTO notices (id, title, content, created_at, expires_at) VALUES
(1, 'Kiểm tra an toàn bếp định kỳ',
   'Đội bếp kiểm tra kho lạnh, hệ thống gas và nguồn điện trước 17:00 mỗi ngày. Ghi chép kết quả vào sổ kiểm tra.',
   '2026-05-20 07:30:00', '2026-05-31 23:59:59'),
(2, 'Thực đơn tuần 22 đã được duyệt',
   'Thực đơn từ ngày 25/05 đến 30/05/2026 đã được Ban Giám Đốc phê duyệt. Bếp chuẩn bị nguyên liệu theo kế hoạch.',
   '2026-05-23 15:00:00', '2026-05-30 23:59:59'),
(3, 'Nhắc nhở vệ sinh an toàn thực phẩm',
   'Toàn bộ nhân viên bếp phải đội mũ, mang tạp dề và găng tay khi làm việc. Vi phạm sẽ bị nhắc nhở lần đầu và kỷ luật lần sau.',
   '2026-05-24 08:00:00', '2026-06-30 23:59:59')
ON DUPLICATE KEY UPDATE title=VALUES(title), content=VALUES(content), expires_at=VALUES(expires_at);

-- =============================================================
-- 14. STOCK_ADJUSTMENTS (điều chỉnh tồn kho)
-- =============================================================
INSERT INTO stock_adjustments (id, ingredient_id, type, qty, note, date, created_by) VALUES
(1, 1, 'in',  200.00, 'Nhập gạo đầu tuần từ đơn PO-001',              '2026-05-18', 2),
(2, 2, 'in',   60.00, 'Nhập thịt heo từ đơn PO-002',                   '2026-05-20', 2),
(3, 1, 'out',  42.50, 'Xuất kho cho bữa trưa và tối tuần 20-24/05',   '2026-05-24', 2),
(4, 2, 'out',  22.00, 'Xuất kho cho thịt kho và xào tuần này',        '2026-05-24', 2),
(5, 8, 'out',  45.00, 'Xuất trứng cho bữa trưa 3 ngày',               '2026-05-22', 3)
ON DUPLICATE KEY UPDATE type=VALUES(type), qty=VALUES(qty), note=VALUES(note);

-- =============================================================
-- 15. INGREDIENT_RECIPES (công thức nguyên liệu theo thực đơn)
-- =============================================================
INSERT INTO ingredient_recipes (menu_date, meal_type, ingredient_id, quantity_needed) VALUES
('2026-05-24', 'lunch',  1, 18.00),
('2026-05-24', 'lunch',  2, 10.00),
('2026-05-24', 'lunch',  9,  0.50),
('2026-05-24', 'lunch', 10,  0.30),
('2026-05-24', 'dinner', 1, 16.00),
('2026-05-24', 'dinner', 3, 12.00),
('2026-05-24', 'dinner', 7,  5.00),
('2026-05-25', 'lunch',  1, 17.00),
('2026-05-25', 'lunch',  4, 15.00),
('2026-05-25', 'lunch',  6,  8.00),
('2026-05-25', 'dinner', 1, 15.00),
('2026-05-25', 'dinner', 2, 11.00),
('2026-05-25', 'dinner', 6,  7.00)
ON DUPLICATE KEY UPDATE quantity_needed=VALUES(quantity_needed);

-- =============================================================
-- 16. INVENTORY_TRANSACTIONS (lịch sử giao dịch kho)
-- =============================================================
INSERT INTO inventory_transactions (id, ingredient_id, transaction_type, quantity, reference_type, reference_id, notes, created_by) VALUES
(1, 1, 'in',         200.00, 'ingredient_order', 1, 'Nhập gạo từ đơn hàng #1',          2),
(2, 2, 'in',          60.00, 'ingredient_order', 2, 'Nhập thịt từ đơn hàng #2',         2),
(3, 3, 'in',          40.00, 'ingredient_order', 3, 'Nhập cá từ đơn hàng #3',           2),
(4, 6, 'in',          30.00, 'ingredient_order', 6, 'Nhập rau cải từ đơn hàng #6',     3),
(5, 1, 'out',         42.50, 'daily_usage',  NULL, 'Xuất gạo sử dụng tuần 18-24/05',   2),
(6, 2, 'out',         22.00, 'daily_usage',  NULL, 'Xuất thịt sử dụng tuần 18-24/05',  2),
(7, 8, 'adjustment', -10.00, 'manual_adjustment', NULL, 'Điều chỉnh sau kiểm kê tháng 5', 3)
ON DUPLICATE KEY UPDATE quantity=VALUES(quantity), notes=VALUES(notes);

-- =============================================================
-- 17. MENU_TEMPLATES (mẫu thực đơn tuần)
-- =============================================================
INSERT INTO menu_templates (id, template_name, description, created_by) VALUES
(1, 'Thực đơn tuần chuẩn',     'Thực đơn cân bằng dinh dưỡng cho tuần làm việc bình thường',      2),
(2, 'Thực đơn tiết kiệm',      'Thực đơn chi phí thấp hơn, phù hợp cuối tháng hoặc ngân sách hẹp', 2)
ON DUPLICATE KEY UPDATE template_name=VALUES(template_name), description=VALUES(description);

INSERT INTO menu_template_meals (id, template_id, day_of_week, shift, meal_name, calories) VALUES
(1,  1, 2, 'lunch',  'Cơm trắng; Thịt heo kho tiêu; Canh rau cải', 650),
(2,  1, 2, 'dinner', 'Cơm trắng; Cá basa kho tộ; Rau luộc',         580),
(3,  1, 3, 'lunch',  'Cơm trắng; Gà chiên nước mắm; Canh bí',       700),
(4,  1, 3, 'dinner', 'Cơm trắng; Trứng hấp; Rau cải luộc',          550),
(5,  1, 4, 'lunch',  'Cơm trắng; Bò xào hành tây; Canh chua',       720),
(6,  1, 4, 'dinner', 'Cơm trắng; Thịt rim mặn; Bắp cải luộc',      600),
(7,  1, 5, 'lunch',  'Cơm tấm sườn; Bì chả; Đồ chua',               750),
(8,  1, 5, 'dinner', 'Cơm trắng; Cá kho gừng; Canh khổ qua',        580),
(9,  1, 6, 'lunch',  'Cơm trắng; Gà kho gừng; Cải xanh luộc',       680),
(10, 1, 6, 'dinner', 'Cơm trắng; Cá chiên; Dưa cải',                 560),
(11, 2, 2, 'lunch',  'Cơm trắng; Trứng chiên; Rau cải luộc',         500),
(12, 2, 2, 'dinner', 'Cơm trắng; Đậu hũ sốt cà; Canh rau',          470),
(13, 2, 3, 'lunch',  'Cơm trắng; Thịt heo rim; Bắp cải xào',        530),
(14, 2, 3, 'dinner', 'Cơm trắng; Cá basa chiên; Rau muống xào',     510)
ON DUPLICATE KEY UPDATE meal_name=VALUES(meal_name), calories=VALUES(calories);

-- Bảng lịch sử đăng ký suất ăn (dùng bởi toggle_meal, cancel_meal, checkin)
CREATE TABLE IF NOT EXISTS meal_registration_history (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    meal_date DATE NOT NULL,
    action VARCHAR(50) NOT NULL,
    previous_status VARCHAR(50) NULL,
    new_status VARCHAR(50) NULL,
    reason TEXT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_user_date (user_id, meal_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Thêm cột check_in_time vào meal_attendance nếu thiếu
SET @sql_chk = IF(
    NOT EXISTS (SELECT 1 FROM information_schema.columns
                WHERE table_schema = DATABASE() AND table_name = 'meal_attendance' AND column_name = 'check_in_time'),
    'ALTER TABLE meal_attendance ADD COLUMN check_in_time TIME NULL',
    'SELECT 1'
);
PREPARE stmt_chk FROM @sql_chk; EXECUTE stmt_chk; DEALLOCATE PREPARE stmt_chk;

-- =============================================================
-- XONG - BẬT LẠI FOREIGN KEY CHECKS
-- =============================================================
SET FOREIGN_KEY_CHECKS = 1;

SELECT 'Seed data đã được thêm thành công!' AS result;
