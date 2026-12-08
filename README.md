# 🍽️ HỆ THỐNG QUẢN LÝ BẾP ĂN CÔNG NGHIỆP (QLBA)

[![PHP](https://img.shields.io/badge/PHP-8.1%2B-777BB4?style=for-the-badge&logo=php&logoColor=white)](https://php.net)
[![MySQL](https://img.shields.io/badge/MySQL-Database-4479A1?style=for-the-badge&logo=mysql&logoColor=white)](https://www.mysql.com/)
[![Bootstrap](https://img.shields.io/badge/Bootstrap-5-7952B3?style=for-the-badge&logo=bootstrap&logoColor=white)](https://getbootstrap.com/)
[![Docker](https://img.shields.io/badge/Docker-Ready-2496ED?style=for-the-badge&logo=docker&logoColor=white)](https://www.docker.com/)
[![License](https://img.shields.io/badge/License-MIT-green.svg?style=for-the-badge)](LICENSE)

**QLBA** là một nền tảng quản lý bếp ăn công nghiệp toàn diện, được thiết kế để số hóa và tối ưu hóa mọi quy trình từ đăng ký suất ăn, quản lý thực đơn, đến vận hành và báo cáo. Hệ thống giúp giảm thiểu công việc thủ công, tăng cường hiệu quả và đảm bảo dịch vụ ăn uống tại nơi làm việc được vận hành một cách trơn tru.

Nhân viên có thể đăng ký suất ăn và đăng ký khuôn mặt, bếp có thể quản lý thực đơn và kiểm soát điểm danh, và quản trị viên có thể giám sát toàn bộ hoạt động — tất cả trên một nền tảng hợp nhất.

---

# ✨ Features

### 👨‍💼 Cổng thông tin nhân viên

- **Đăng ký khuôn mặt**: Giao diện hiện đại, thông minh với hướng dẫn trực quan để tự đăng ký.
- **Đăng ký/hủy suất ăn**: Dễ dàng đăng ký hoặc hủy suất ăn trưa/tối hàng ngày.
- **Xem thực đơn**: Xem thực đơn chi tiết và các món ăn có sẵn.
- **Lịch sử suất ăn**: Theo dõi lịch sử đăng ký và điểm danh ăn.
- **Thông báo**: Nhận thông báo nội bộ từ quản trị viên và nhà bếp.

### 👨‍🍳 Quản lý bếp & Admin

- **Quản lý thực đơn & Quy trình duyệt**:
  - Tạo và quản lý thực đơn hàng ngày.
  - Quy trình duyệt thực đơn: Bếp trình duyệt, admin phê duyệt/từ chối.
  - **Tự động hóa**: Cron job tự động nhắc nhở, đánh dấu thực đơn hết hạn.
- **Điểm danh suất ăn**:
  - Hỗ trợ điểm danh bằng thẻ nhân viên (ID card).
  - **Điểm danh bằng nhận diện khuôn mặt** cho quy trình nhanh chóng, không chạm.
  - Ghi nhận suất ăn phát sinh (walk-in) ngay tại quầy.
- **Quản lý kho & NCC**:
  - Quản lý danh mục nguyên vật liệu, định mức, tồn kho.
  - Quản lý nhà cung cấp và đơn đặt hàng nguyên vật liệu.
- **Quản lý người dùng**: Phê duyệt tài khoản, quản lý vai trò (Admin, Bếp, Nhân viên).
- **Báo cáo & Thống kê**: Xem báo cáo tổng hợp về số lượng suất ăn, chi phí, và các chỉ số vận hành khác.

---

# 🧰 Technology Stack

| Layer | Technology |
|-------|-----------|
| Frontend | HTML5, CSS3, JavaScript, Bootstrap 5 |
| Backend | PHP 8.1+ |
| Database | MySQL / MariaDB |
| API | REST-style PHP endpoints |
| Web Server | Apache / Nginx |
| Deployment | Docker, Google Cloud Run, Vercel |

---

# 📁 Project Structure

```
Smart-Meal-Management-System-main/
│
├── api/                    # API endpoints (80+ endpoints)
│   ├── config.php         # Database configuration
│   ├── login.php          # Authentication
│   ├── get_daily_meals.php
│   ├── toggle_meal.php
│   ├── save_menu.php
│   └── ... (other endpoints)
│
├── assets/                # Static files (CSS, JS, images)
├── uploads/               # Uploaded files directory
├── logs/                  # System logs
│
├── index.html             # Home page
├── login.html             # Login page
├── admin_dashboard.html   # Admin dashboard
├── kitchen_staff_dashboard.html  # Kitchen dashboard
├── signup.html            # Registration page
│
└── README.md
```

---

# ⚙️ Quick Start Setup

## 1️⃣ Prerequisites

- XAMPP (or similar local server: WAMP, Laragon)
- PHP 7.4 or higher
- MySQL 5.7+

## 2️⃣ Installation

1. **Place project folder** in `xampp/htdocs/`
   ```
   xampp/htdocs/Smart-Meal-Management-System-main
   ```

2. **Create MySQL database**
   ```sql
   CREATE DATABASE meal_db;
   USE meal_db;
   ```

3. **Update configuration** in `api/config.php` if needed:
   ```php
   const DB_HOST = 'localhost';
   const DB_USER = 'root';
   const DB_PASSWORD = '';
   const DB_NAME = 'meal_db';
   ```

4. **Access the system**
   ```
   http://localhost/Smart-Meal-Management-System-main/
   ```

---

# 👥 Test Accounts

| Email | Password | Role |
|-------|----------|------|
| admin@company.com | Admin@12345 | Admin |
| kitchen@company.com | Kitchen@12345 | Kitchen Staff |
| emp1@company.com | Employee@12345 | Employee |
| emp2@company.com | Employee@12345 | Employee |

---

# 🔗 Core API Endpoints

### Authentication
- `POST /api/login.php` - User login
- `POST /api/logout.php` - User logout
- `GET /api/check_auth.php` - Verify session

### Meal Management
- `POST /api/toggle_meal.php` - Reserve/cancel meal
- `GET /api/get_daily_meals.php` - Get meal list
- `GET /api/check_user_meal.php` - Check user meal status
- `POST /api/cancel_meal.php` - Cancel reservation

### Menu Management
- `GET /api/get_menu.php` - Get daily menu
- `POST /api/save_menu.php` - Create/update menu
- `POST /api/toggle_meal_approval.php` - Approve menu

### User Management
- `GET /api/get_profile.php` - Get user profile
- `POST /api/update_profile.php` - Update profile
- `GET /api/get_transactions.php` - Transaction history
- `POST /api/admin_recharge.php` - Top up account

### Admin Management
- `GET /api/get_pending_users.php` - Pending approvals
- `POST /api/approve_user.php` - Approve registration
- `GET /api/get_all_users.php` - List all users
- `GET /api/admin_stats.php` - System statistics

---

# 🔒 Security Features

✅ Bcrypt password hashing  
✅ Session-based authentication  
✅ SQL injection prevention (prepared statements)  
✅ Role-based access control  
✅ CSRF token validation  
✅ Input sanitization  

---

# 📊 Database Tables

### Core Tables
- **users** - Employee and staff accounts
- **kitchen_staff** - Kitchen team members
- **daily_menu** - Daily meal menus
- **meal_attendance** - Meal reservations
- **notices** - Internal announcements
- **meal_complaints** - Feedback and complaints

---

# 🚀 Deployment

For production deployment:

1. Move to production server
2. Update `api/config.php` with production database credentials
3. Enable HTTPS (SSL certificate)
4. Set appropriate file permissions
5. Configure daily menu approval workflows
6. Set up backup schedule for database

---

# 📞 Support

For technical support, contact the admin team at **admin@company.com**

---

# 📜 License

This project is licensed under the MIT License.

---

**Last Updated**: March 24, 2026  
**Version**: 1.0 (Company Edition)  
**Status**: ✅ Production Ready

You can use these online tools:

- https://bcrypt-generator.com  
- https://www.browserling.com/tools/bcrypt  

Then insert the generated hash into the `users` table.

Example:

```sql
INSERT INTO users (email, password, role, is_approved)
VALUES ('newadmin@email.com', 'BCRYPT_HASH_HERE', 'admin', 1);
```


# ⚙️ Configure Database Connection

Edit:

```
api/config.php
```

Example configuration:

```php
<?php

$host = "localhost";
$db_name = "meal_db";
$username = "root";
$password = "";

try {
 $conn = new PDO("mysql:host=$host;dbname=$db_name", $username, $password);
} catch(PDOException $exception){
 echo "Connection error: " . $exception->getMessage();
}

?>
```

---

# 📂 File Upload Permissions

Ensure the uploads directory is writable:

```bash
chmod -R 775 uploads
```

---

# 🚀 Running the Project

Open in browser:

```
http://localhost/Smart-Meal-Management-System-main
```

Login page:

```
http://localhost/Smart-Meal-Management-System-main/auth/login.html
```

---

# 🚀 Deployment

To deploy on a VPS:

1. Upload project files
2. Create database `meal_db`
3. Run the SQL queries above
4. Configure `api/config.php`
5. Ensure `uploads/` folder is writable
6. Configure domain or web server

Example server path:

```
/var/www/html/meal
```
