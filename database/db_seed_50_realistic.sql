-- Realistic seed data for QLBA
-- Total sample rows: 50
-- Intended for a development database that already has the schema from db_full_setup.sql

SET NAMES utf8mb4;
START TRANSACTION;

INSERT INTO users (id, role, name, email, password, is_approved, is_blocked) VALUES
(1, 'admin', 'Nguyễn Văn Hùng', 'admin@qlba.local', '$2y$10$9vw521D5qjcC/5dTeNpApelwHE3CfRtkeiddIq7TohxEyWtFPKXNm', 1, 0),
(2, 'kitchen_staff', 'Trần Minh An', 'beptruong@qlba.local', '$2y$10$9vw521D5qjcC/5dTeNpApelwHE3CfRtkeiddIq7TohxEyWtFPKXNm', 1, 0),
(3, 'kitchen_staff', 'Lê Quốc Bảo', 'bepphu@qlba.local', '$2y$10$9vw521D5qjcC/5dTeNpApelwHE3CfRtkeiddIq7TohxEyWtFPKXNm', 1, 0),
(4, 'employee', 'Phạm Thị Thảo', 'phamthithao@qlba.local', '$2y$10$9vw521D5qjcC/5dTeNpApelwHE3CfRtkeiddIq7TohxEyWtFPKXNm', 1, 0),
(5, 'employee', 'Nguyễn Văn Quân', 'nguyenvanquan@qlba.local', '$2y$10$9vw521D5qjcC/5dTeNpApelwHE3CfRtkeiddIq7TohxEyWtFPKXNm', 1, 0),
(6, 'employee', 'Trần Thị Bích', 'tranthibich@qlba.local', '$2y$10$9vw521D5qjcC/5dTeNpApelwHE3CfRtkeiddIq7TohxEyWtFPKXNm', 1, 0),
(7, 'employee', 'Lê Minh Anh', 'leminhanh@qlba.local', '$2y$10$9vw521D5qjcC/5dTeNpApelwHE3CfRtkeiddIq7TohxEyWtFPKXNm', 1, 0)
ON DUPLICATE KEY UPDATE
	role = VALUES(role),
	name = VALUES(name),
	email = VALUES(email),
	password = VALUES(password),
	is_approved = VALUES(is_approved),
	is_blocked = VALUES(is_blocked);

INSERT INTO suppliers (id, company_name, contact_person, phone, email, address) VALUES
(1, 'Công ty Rau Củ An Phú', 'Trần Minh An', '0283000001', 'contact@anphu.vn', 'Bình Chánh, TP.HCM'),
(2, 'Thực Phẩm Miền Nam', 'Nguyễn Thị Bình', '0283000002', 'sales@miennamfood.vn', 'Quận 12, TP.HCM'),
(3, 'Gia Vị Việt Hưng', 'Phạm Quốc Hưng', '0283000003', 'info@viethung.vn', 'Hóc Môn, TP.HCM'),
(4, 'Trứng Sạch Đồng Nai', 'Lê Văn Long', '0251000004', 'hello@trungsachdn.vn', 'Biên Hòa, Đồng Nai')
ON DUPLICATE KEY UPDATE
	company_name = VALUES(company_name),
	contact_person = VALUES(contact_person),
	phone = VALUES(phone),
	email = VALUES(email),
	address = VALUES(address);

INSERT INTO ingredients (id, name, unit, stock_qty, per_meal_norm, low_stock_threshold, last_unit_price, is_active) VALUES (1, 'Gạo Tẻ', 'kg', 180.00, 0.20, 40.00, 17200.00, 1) ON DUPLICATE KEY UPDATE name=VALUES(name),unit=VALUES(unit),stock_qty=VALUES(stock_qty),per_meal_norm=VALUES(per_meal_norm),low_stock_threshold=VALUES(low_stock_threshold),last_unit_price=VALUES(last_unit_price),is_active=VALUES(is_active);
INSERT INTO ingredients (id, name, unit, stock_qty, per_meal_norm, low_stock_threshold, last_unit_price, is_active) VALUES (2, 'Thịt Heo Nạc', 'kg', 42.00, 0.12, 12.00, 98000.00, 1) ON DUPLICATE KEY UPDATE name=VALUES(name),unit=VALUES(unit),stock_qty=VALUES(stock_qty),per_meal_norm=VALUES(per_meal_norm),low_stock_threshold=VALUES(low_stock_threshold),last_unit_price=VALUES(last_unit_price),is_active=VALUES(is_active);
INSERT INTO ingredients (id, name, unit, stock_qty, per_meal_norm, low_stock_threshold, last_unit_price, is_active) VALUES (3, 'Cá Basa Fillet', 'kg', 36.00, 0.11, 10.00, 92000.00, 1) ON DUPLICATE KEY UPDATE name=VALUES(name),unit=VALUES(unit),stock_qty=VALUES(stock_qty),per_meal_norm=VALUES(per_meal_norm),low_stock_threshold=VALUES(low_stock_threshold),last_unit_price=VALUES(last_unit_price),is_active=VALUES(is_active);
INSERT INTO ingredients (id, name, unit, stock_qty, per_meal_norm, low_stock_threshold, last_unit_price, is_active) VALUES (4, 'Rau Cải Xanh', 'kg', 58.00, 0.08, 15.00, 22000.00, 1) ON DUPLICATE KEY UPDATE name=VALUES(name),unit=VALUES(unit),stock_qty=VALUES(stock_qty),per_meal_norm=VALUES(per_meal_norm),low_stock_threshold=VALUES(low_stock_threshold),last_unit_price=VALUES(last_unit_price),is_active=VALUES(is_active);
INSERT INTO ingredients (id, name, unit, stock_qty, per_meal_norm, low_stock_threshold, last_unit_price, is_active) VALUES (5, 'Cà Rốt', 'kg', 24.00, 0.06, 8.00, 20000.00, 1) ON DUPLICATE KEY UPDATE name=VALUES(name),unit=VALUES(unit),stock_qty=VALUES(stock_qty),per_meal_norm=VALUES(per_meal_norm),low_stock_threshold=VALUES(low_stock_threshold),last_unit_price=VALUES(last_unit_price),is_active=VALUES(is_active);
INSERT INTO ingredients (id, name, unit, stock_qty, per_meal_norm, low_stock_threshold, last_unit_price, is_active) VALUES (6, 'Trứng Gà', 'quả', 320.00, 0.05, 80.00, 2500.00, 1) ON DUPLICATE KEY UPDATE name=VALUES(name),unit=VALUES(unit),stock_qty=VALUES(stock_qty),per_meal_norm=VALUES(per_meal_norm),low_stock_threshold=VALUES(low_stock_threshold),last_unit_price=VALUES(last_unit_price),is_active=VALUES(is_active);
INSERT INTO ingredients (id, name, unit, stock_qty, per_meal_norm, low_stock_threshold, last_unit_price, is_active) VALUES (7, 'Dầu Ăn', 'lít', 28.00, 0.01, 8.00, 47000.00, 1) ON DUPLICATE KEY UPDATE name=VALUES(name),unit=VALUES(unit),stock_qty=VALUES(stock_qty),per_meal_norm=VALUES(per_meal_norm),low_stock_threshold=VALUES(low_stock_threshold),last_unit_price=VALUES(last_unit_price),is_active=VALUES(is_active);
INSERT INTO ingredients (id, name, unit, stock_qty, per_meal_norm, low_stock_threshold, last_unit_price, is_active) VALUES (8, 'Nước Mắm', 'lít', 18.00, 0.01, 5.00, 65000.00, 1) ON DUPLICATE KEY UPDATE name=VALUES(name),unit=VALUES(unit),stock_qty=VALUES(stock_qty),per_meal_norm=VALUES(per_meal_norm),low_stock_threshold=VALUES(low_stock_threshold),last_unit_price=VALUES(last_unit_price),is_active=VALUES(is_active);

INSERT INTO daily_menu (menu_date, lunch, dinner, created_by, approval_status) VALUES
('2026-05-20', 'Cơm trắng; Thịt heo kho tiêu; Canh rau cải', 'Cơm trắng; Cá basa kho tộ; Cà rốt luộc', 2, 'approved'),
('2026-05-21', 'Cơm trắng; Trứng chiên hành; Rau cải luộc', 'Cơm trắng; Thịt heo rim mặn', 2, 'approved'),
('2026-05-22', 'Cơm trắng; Cá basa sốt cà; Canh rau cải', 'Cơm trắng; Trứng hấp; Nước mắm gừng', 2, 'pending_approval'),
('2026-05-23', 'Cơm tấm sườn non; Cà rốt xào', 'Cơm trắng; Cá basa kho tiêu', 2, 'draft')
ON DUPLICATE KEY UPDATE
	lunch = VALUES(lunch),
	dinner = VALUES(dinner),
	created_by = VALUES(created_by),
	approval_status = VALUES(approval_status);

INSERT INTO ingredient_recipes (id, menu_date, meal_type, ingredient_id, quantity_needed) VALUES
(1, '2026-05-20', 'lunch', 1, 18.00),
(2, '2026-05-20', 'lunch', 2, 12.00),
(3, '2026-05-20', 'dinner', 3, 10.50),
(4, '2026-05-21', 'lunch', 1, 17.00),
(5, '2026-05-21', 'lunch', 6, 14.00),
(6, '2026-05-21', 'dinner', 2, 9.00),
(7, '2026-05-22', 'lunch', 1, 16.50),
(8, '2026-05-22', 'lunch', 4, 8.00),
(9, '2026-05-22', 'dinner', 3, 11.00),
(10, '2026-05-23', 'lunch', 1, 18.00),
(11, '2026-05-23', 'lunch', 5, 6.00),
(12, '2026-05-23', 'dinner', 6, 12.00)
ON DUPLICATE KEY UPDATE
	menu_date = VALUES(menu_date),
	meal_type = VALUES(meal_type),
	ingredient_id = VALUES(ingredient_id),
	quantity_needed = VALUES(quantity_needed);

INSERT INTO inventory_transactions (id, ingredient_id, transaction_type, quantity, reference_type, reference_id, notes, created_by) VALUES
(1, 1, 'in', 200.00, 'purchase_order', 1, 'Nhập lô gạo cho thực đơn tuần này', 2),
(2, 7, 'in', 30.00, 'purchase_order', 3, 'Bổ sung dầu ăn dự phòng', 2),
(3, 2, 'out', 18.00, 'daily_usage', 1, 'Xuất kho cho suất trưa 20/05', 2),
(4, 3, 'adjustment', -2.00, 'manual_adjustment', NULL, 'Điều chỉnh hao hụt sau kiểm kê', 3)
ON DUPLICATE KEY UPDATE
	ingredient_id = VALUES(ingredient_id),
	transaction_type = VALUES(transaction_type),
	quantity = VALUES(quantity),
	reference_type = VALUES(reference_type),
	reference_id = VALUES(reference_id),
	notes = VALUES(notes),
	created_by = VALUES(created_by);

INSERT INTO purchase_orders (id, order_number, supplier_id, ingredient_id, quantity, unit_price, total_cost, vat_percent, order_status, order_date, expected_delivery_date, received_date, received_by, notes, created_by) VALUES
(1, 'PO-20260520-001', 1, 1, 200.00, 17200.00, 3784000.00, 10.00, 'received', '2026-05-19 08:20:00', '2026-05-20', '2026-05-19', 2, 'Đơn gạo cho tuần cao điểm', 1),
(2, 'PO-20260520-002', 2, 2, 60.00, 98000.00, 6468000.00, 10.00, 'confirmed', '2026-05-20 09:10:00', '2026-05-21', NULL, NULL, 'Thịt heo nạc giao buổi sáng', 2),
(3, 'PO-20260520-003', 3, 7, 30.00, 47000.00, 1551000.00, 10.00, 'pending', '2026-05-20 14:05:00', '2026-05-22', NULL, NULL, 'Dầu ăn dự trữ', 2)
ON DUPLICATE KEY UPDATE
	order_number = VALUES(order_number),
	supplier_id = VALUES(supplier_id),
	ingredient_id = VALUES(ingredient_id),
	quantity = VALUES(quantity),
	unit_price = VALUES(unit_price),
	total_cost = VALUES(total_cost),
	vat_percent = VALUES(vat_percent),
	order_status = VALUES(order_status),
	order_date = VALUES(order_date),
	expected_delivery_date = VALUES(expected_delivery_date),
	received_date = VALUES(received_date),
	received_by = VALUES(received_by),
	notes = VALUES(notes),
	created_by = VALUES(created_by);

INSERT INTO meals (id, user_id, meal_date, meal_type, status, check_in_time) VALUES
(1, 4, '2026-05-20', 'lunch', 'registered', NULL),
(2, 5, '2026-05-20', 'dinner', 'checked_in', '17:52:00'),
(3, 6, '2026-05-21', 'lunch', 'no_show', NULL),
(4, 7, '2026-05-22', 'dinner', 'cancelled', NULL)
ON DUPLICATE KEY UPDATE
	user_id = VALUES(user_id),
	meal_date = VALUES(meal_date),
	meal_type = VALUES(meal_type),
	status = VALUES(status),
	check_in_time = VALUES(check_in_time);

INSERT INTO complaints (id, employee_id, complaint_type, description, status) VALUES
(1, 4, 'Suất ăn', 'Suất trưa 20/05 hơi mặn, đề nghị bếp giảm muối ở món kho.', 'resolved')
ON DUPLICATE KEY UPDATE
	employee_id = VALUES(employee_id),
	complaint_type = VALUES(complaint_type),
	description = VALUES(description),
	status = VALUES(status);

INSERT INTO notices (id, title, content, created_at, expires_at) VALUES
(1, 'Lịch kiểm tra an toàn bếp tuần này', 'Đội bếp kiểm tra kho lạnh, gas và nguồn điện trước 17:00 mỗi ngày.', '2026-05-20 07:30:00', '2026-05-27 23:59:59')
ON DUPLICATE KEY UPDATE
	title = VALUES(title),
	content = VALUES(content),
	created_at = VALUES(created_at),
	expires_at = VALUES(expires_at);

INSERT INTO face_embeddings (id, user_id, embedding) VALUES
(1, 4, '[0.124,-0.083,0.201,-0.044,0.019,0.087,-0.132,0.056]')
ON DUPLICATE KEY UPDATE
	user_id = VALUES(user_id),
	embedding = VALUES(embedding);

INSERT INTO user_face_data (id, user_id, face_encodings, sample_images) VALUES
(1, 4, '[[0.124,-0.083,0.201,-0.044,0.019,0.087,-0.132,0.056]]', '["uploads/faces/user_4_1.jpg","uploads/faces/user_4_2.jpg"]')
ON DUPLICATE KEY UPDATE
	user_id = VALUES(user_id),
	face_encodings = VALUES(face_encodings),
	sample_images = VALUES(sample_images);

COMMIT;
