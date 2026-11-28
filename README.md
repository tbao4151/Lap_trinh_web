# CÁ’S HOA – Website thương mại điện tử bán hoa tươi và quản lý cửa hàng

CÁ’S HOA tích hợp website mua sắm hoa tươi và hệ thống quản lý vận hành cửa hàng trên nền tảng PHP và MySQL/MariaDB.

- Mã nguồn: https://github.com/tbao4151/Lap_trinh_web
- Phiên bản nguồn: nhánh main, commit `8cbe70b`.
- Website thương hiệu: https://cashoa.vn (hệ thống trực tuyến riêng, không mặc định dùng chung cơ sở dữ liệu với bản PHP).

## 1. Chức năng

**Khách hàng:** xem, tìm kiếm, lọc sản phẩm; chọn giấy gói; quản lý giỏ hàng; đặt giao tận nơi hoặc nhận tại cửa hàng; tra cứu đơn; đăng ký, đăng nhập, cập nhật hồ sơ, xem lịch sử đơn; tư vấn chọn hoa; tin tức và liên hệ.

**Quản trị:** quản lý sản phẩm, danh mục, khách hàng, đơn hàng, giao nhận, kho nguyên liệu, định mức vật tư, hoàn tiền, doanh thu, lợi nhuận gộp và tài khoản nội bộ theo quyền Staff, Admin, Owner.

## 2. Công nghệ và yêu cầu môi trường

- HTML5, CSS3, Bootstrap 5, JavaScript; Apache, PHP 8.2+, PDO.
- XAMPP có PHP 8.2 trở lên và MariaDB 10.4+ hoặc MySQL 8.0+ tương thích.
- Bật các extension PHP `pdo_mysql`, `mbstring`, `fileinfo`; `curl` chỉ cần cho dịch vụ AI tùy chọn.
- Không cần Git, Node.js hoặc Composer để chạy bản PHP đã đóng gói. Bootstrap và ảnh mẫu được lưu cục bộ.

## 3. Cài đặt trên Windows bằng XAMPP

### Bước 1. Giải nén

Giải nén ZIP, đổi tên thư mục chứa mã nguồn thành `Lap_trinh_web` nếu tên khác, rồi đặt trong thư mục `htdocs` của XAMPP. Đảm bảo không lồng thêm một cấp thư mục:

```text
C:\xampp\htdocs\Lap_trinh_web\index.php
C:\xampp\htdocs\Lap_trinh_web\admin\dang-nhap.php
C:\xampp\htdocs\Lap_trinh_web\database\install.sql
```

Nếu cài XAMPP ở ổ D, thay `C:\xampp` bằng `D:\xampp`.

### Bước 2. Khởi động dịch vụ

Mở XAMPP Control Panel, Start Apache và MySQL. Mở http://localhost/phpmyadmin/.

### Bước 3. Khởi tạo cơ sở dữ liệu

Trong phpMyAdmin, chọn Import ở cấp máy chủ và import duy nhất `database/install.sql` (UTF-8). File này tạo database `cas_hoa`, cấu trúc bảng, dữ liệu mẫu và năm migration theo đúng thứ tự.

Chỉ sử dụng trên cơ sở dữ liệu mới. Nếu đã có database `cas_hoa`, sao lưu dữ liệu cần giữ trước khi chuẩn bị môi trường sạch. Không import lại từng SQL thành phần sau khi đã chạy install.sql.

Kết quả dự kiến: 26 bảng, 11 sản phẩm gốc và 35 sản phẩm bổ sung, 55 ảnh catalog bổ sung. Kiểm tra bằng tab SQL:

```sql
USE cas_hoa;
SHOW TABLES;
SELECT COUNT(*) AS active_products FROM products WHERE status = 'active';
SELECT COUNT(*) AS catalog_images FROM product_images
WHERE path LIKE 'assets/images/cashoa_catalog/%';
```

Cấu hình mặc định trong `config/database.php`:

| Biến | Giá trị |
| --- | --- |
| DB_HOST | 127.0.0.1 |
| DB_PORT | 3306 |
| DB_NAME | cas_hoa |
| DB_USER | root |
| DB_PASSWORD | rỗng |

Nếu cấu hình MySQL khác mặc định, đặt biến môi trường tương ứng cho Apache và PHP CLI. Không đưa mật khẩu thật hoặc khóa API vào mã nguồn.

### Bước 4. Tạo tài khoản quản trị

Mở Command Prompt (CMD), chạy từng dòng dưới đây. Thay email, mật khẩu ví dụ bằng thông tin tự chọn; mật khẩu từ 10 đến 72 ký tự, có chữ hoa, chữ thường, số và ký tự đặc biệt. Đổi ổ đĩa nếu cần.

```bat
cd /d C:\xampp\htdocs\Lap_trinh_web
set "CAS_ADMIN_EMAIL=owner@example.com"
set "CAS_ADMIN_PASSWORD=DemoHoa2026@"
set "CAS_ADMIN_ROLE=owner"
C:\xampp\php\php.exe scripts\create-admin.php
set "CAS_ADMIN_PASSWORD="
```

Ghi nhớ thông tin đã chọn. Script tạo tài khoản mới và băm mật khẩu trước khi lưu; không có tài khoản Owner mặc định gắn cứng.

### Bước 5. Truy cập

| Phân hệ | Địa chỉ |
| --- | --- |
| Khách hàng | http://localhost/Lap_trinh_web/ |
| Quản trị | http://localhost/Lap_trinh_web/admin/dang-nhap.php |

Nếu Apache sử dụng cổng khác, bổ sung cổng vào URL. Mở qua Apache, không mở file PHP bằng file:// hoặc Live Server.

## 4. Sử dụng website

- Khách hàng: xem danh mục, chọn hoa và giấy gói, thêm giỏ, nhập thông tin nhận hàng, đặt hàng và tra cứu bằng mã đơn cùng số điện thoại người nhận.
- Quản trị: đăng nhập, kiểm tra tồn kho và định mức nguyên liệu, xác nhận đơn, chuyển sang chuẩn bị, điều phối giao/nhận, ghi nhận thanh toán, hoàn tiền và đối chiếu báo cáo. Mẫu hoa chưa có định mức cần được cấu hình vật tư và tồn kho trước khi xử lý đơn.
- Khi hủy đơn hợp lệ đã xuất kho, hệ thống hoàn nguyên liệu theo dữ liệu đã ghi nhận.

## 5. Cấu trúc mã nguồn

| Thư mục hoặc tệp | Vai trò |
| --- | --- |
| Các tệp PHP ở thư mục gốc | Trang khách hàng và xác thực |
| admin/ | Giao diện và nghiệp vụ quản trị |
| actions/ | HTTP action khách hàng |
| includes/ | Hàm dùng chung, xác thực, phiên, nghiệp vụ |
| config/ | Cấu hình kết nối PDO |
| assets/ | CSS, JavaScript, Bootstrap, ảnh và tệp tải lên |
| database/install.sql | SQL cài đặt tổng hợp |
| database/schema.sql, seed.sql, migrations/ | Cấu trúc và dữ liệu nguồn |
| database/catalog.sql | Dữ liệu catalog bổ sung |
| scripts/create-admin.php | Khởi tạo tài khoản quản trị bằng CLI |
| .htaccess | Kiểm soát truy cập nội bộ qua Apache |

## 6. Lưu ý vận hành

- Quên mật khẩu cần cấu hình dịch vụ gửi email. XAMPP mặc định không bảo đảm gửi được email Internet; cấu hình `CAS_APP_URL` khi URL khác mặc định.
- Tư vấn hoa sử dụng bộ lọc dữ liệu nội bộ; gọi AI là tùy chọn, cần `OPENAI_API_KEY` và cURL.
- Hoàn tiền là nghiệp vụ ghi nhận nội bộ, không tự chuyển khoản ngân hàng. Lợi nhuận gộp nguyên liệu chưa bao gồm các chi phí vận hành.
- Khi không có Internet, Google Fonts có thể không tải; trình duyệt dùng font dự phòng. Ảnh mẫu và Bootstrap có sẵn trong mã nguồn.
- Nếu Apache báo lỗi bất thường, kiểm tra AllowOverride, module Apache và quyền đọc thư mục; không xóa các tệp .htaccess. Thư mục assets/uploads cần quyền ghi để quản trị tải ảnh.
- Bộ dữ liệu khởi tạo dùng cho môi trường học tập và trải nghiệm, không chứa tài khoản hoặc thông tin đơn hàng thực tế của khách hàng.

## 7. Thông tin dự án

Dự án được phát triển trong học phần Lập trình Web và Ứng dụng tại Trường Đại học Tôn Đức Thắng.

| Thành viên phát triển |
| --- |
| Nguyễn Văn Thiên Bảo |
| Trần Gia Hưng |
| Phạm Hiệp Phú |
