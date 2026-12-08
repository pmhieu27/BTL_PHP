-- Seed sample data for "Thuc Don Hom Nay" and related sections
-- Aligned with current schema in meal_db

SET NAMES utf8mb4;

SET @kitchen_user := (
    SELECT id FROM users
    WHERE role IN ('kitchen_staff', 'admin')
    ORDER BY id ASC
    LIMIT 1
);

-- Suppliers
INSERT INTO suppliers (company_name, contact_person, phone, email, address)
SELECT 'NCC Rau Cu Sai Gon', 'Tran Van An', '0901112233', 'rau.cu@example.com', 'Thu Duc, TP.HCM'
WHERE NOT EXISTS (SELECT 1 FROM suppliers WHERE company_name = 'NCC Rau Cu Sai Gon');

INSERT INTO suppliers (company_name, contact_person, phone, email, address)
SELECT 'NCC Thit Ca Mien Nam', 'Nguyen Thi Binh', '0902223344', 'thit.ca@example.com', 'Quan 12, TP.HCM'
WHERE NOT EXISTS (SELECT 1 FROM suppliers WHERE company_name = 'NCC Thit Ca Mien Nam');

-- Ingredients
INSERT INTO ingredients (name, unit, stock_qty, per_meal_norm, low_stock_threshold, is_active, last_unit_price)
VALUES
('Gao Te', 'kg', 180, 0.20, 40, 1, 18000),
('Thit Heo', 'kg', 52, 0.12, 15, 1, 98000),
('Ca Basa', 'kg', 46, 0.11, 12, 1, 92000),
('Rau Cai Xanh', 'kg', 60, 0.08, 15, 1, 22000),
('Ca Rot', 'kg', 28, 0.06, 8, 1, 20000),
('Dau An', 'lit', 32, 0.01, 10, 1, 48000),
('Nuoc Mam', 'lit', 20, 0.01, 6, 1, 68000)
ON DUPLICATE KEY UPDATE
    stock_qty = VALUES(stock_qty),
    per_meal_norm = VALUES(per_meal_norm),
    low_stock_threshold = VALUES(low_stock_threshold),
    is_active = VALUES(is_active),
    last_unit_price = VALUES(last_unit_price);

-- Daily menu: today + tomorrow + day after tomorrow
INSERT INTO daily_menu (menu_date, lunch, dinner, submitted_by, approval_status)
VALUES
(CURDATE(), 'Com trang; Thit heo kho tieu; Canh cai xanh', 'Com trang; Ca basa kho; Rau luoc', @kitchen_user, 'approved'),
(DATE_ADD(CURDATE(), INTERVAL 1 DAY), 'Com tam; Suon nuong; Canh ca rot', 'Bun bo; Rau cai xao', @kitchen_user, 'pending_approval'),
(DATE_ADD(CURDATE(), INTERVAL 2 DAY), 'Com ga xoi mo; Canh bi do', 'Com chien duong chau; Canh chua ca', @kitchen_user, 'draft')
ON DUPLICATE KEY UPDATE
    lunch = VALUES(lunch),
    dinner = VALUES(dinner),
    submitted_by = VALUES(submitted_by),
    approval_status = VALUES(approval_status);

-- Ingredient recipes for today's menu (avoid duplicates)
INSERT INTO ingredient_recipes (menu_date, meal_type, ingredient_id, quantity_needed)
SELECT CURDATE(), 'lunch', i.id, q.qty
FROM (
    SELECT 'Gao Te' AS ingredient_name, 18.00 AS qty
    UNION ALL SELECT 'Thit Heo', 12.00
    UNION ALL SELECT 'Rau Cai Xanh', 8.50
    UNION ALL SELECT 'Nuoc Mam', 1.20
) q
JOIN ingredients i ON i.name = q.ingredient_name
LEFT JOIN ingredient_recipes r
    ON r.menu_date = CURDATE() AND r.meal_type = 'lunch' AND r.ingredient_id = i.id
WHERE r.id IS NULL;

INSERT INTO ingredient_recipes (menu_date, meal_type, ingredient_id, quantity_needed)
SELECT CURDATE(), 'dinner', i.id, q.qty
FROM (
    SELECT 'Gao Te' AS ingredient_name, 15.00 AS qty
    UNION ALL SELECT 'Ca Basa', 11.00
    UNION ALL SELECT 'Rau Cai Xanh', 7.00
    UNION ALL SELECT 'Dau An', 1.10
) q
JOIN ingredients i ON i.name = q.ingredient_name
LEFT JOIN ingredient_recipes r
    ON r.menu_date = CURDATE() AND r.meal_type = 'dinner' AND r.ingredient_id = i.id
WHERE r.id IS NULL;

-- Optional: attendance/meals sample rows to make dashboard widgets meaningful
INSERT INTO meals (user_id, meal_date, meal_type, status, check_in_time)
SELECT u.id, CURDATE(), 'lunch', 'registered', NULL
FROM users u
WHERE u.role = 'employee'
  AND NOT EXISTS (
      SELECT 1 FROM meals m
      WHERE m.user_id = u.id AND m.meal_date = CURDATE() AND m.meal_type = 'lunch'
  )
LIMIT 12;
