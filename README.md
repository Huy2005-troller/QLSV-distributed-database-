# Hệ thống quản lý lớp học, sinh viên và điểm thi

Đồ án môn học: Cơ sở dữ liệu phân tán

## 📋 Mô tả

Ứng dụng web ASP.NET Core MVC mô phỏng hệ thống quản lý lớp học, sinh viên và điểm thi với cơ sở dữ liệu phân tán trên SQL Server.

## 🏗️ Kiến trúc

- **Mô hình**: Toàn cục duy nhất (Global Schema)
- **Database**: SQL Server với 4 database:
  - `StudentManagementGlobal`: Database toàn cục chứa các view
  - `SiteA`: Chứa dữ liệu khoa Công nghệ thông tin
  - `SiteB`: Chứa dữ liệu khoa Kinh tế
  - `SiteC`: Chứa dữ liệu khoa Cơ khí

## 📊 Lược đồ cơ sở dữ liệu

### Bảng Lop
- MaLop (PK)
- TenLop
- Khoa

### Bảng SinhVien
- MaSV (PK)
- HoTen
- Phai
- NgaySinh
- MaLop (FK → Lop.MaLop)
- HocBong

### Bảng DangKy
- MaSV (PK, FK → SinhVien.MaSV)
- MaMon (PK)
- Diem1
- Diem2
- Diem3

## 🚀 Cài đặt

### 1. Yêu cầu

- .NET 8.0 SDK
- SQL Server 2019 trở lên
- Visual Studio 2022 hoặc VS Code

### 2. Setup Database

Chạy file `DatabaseSetup_Student.sql` trong SQL Server Management Studio để:

- Tạo 4 database (StudentManagementGlobal, SiteA, SiteB, SiteC)
- Tạo các bảng thật tại các site
- Tạo các view toàn cục (UNION ALL)
- Tạo các trigger INSTEAD OF để định tuyến dữ liệu
- Thêm dữ liệu mẫu

### 3. Cấu hình Connection String

Mở file `appsettings.json` và cập nhật connection string:

```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=YOUR_SERVER_NAME;Database=StudentManagementGlobal;Trusted_Connection=True;TrustServerCertificate=True;"
  }
}
```

Thay `YOUR_SERVER_NAME` bằng tên SQL Server của bạn.

### 4. Restore packages và chạy ứng dụng

```bash
cd ClubManagement
dotnet restore
dotnet run
```

Truy cập: `https://localhost:5001` hoặc `http://localhost:5000`

## ✨ Chức năng

### Quản lý dữ liệu (CRUD)

1. **Lớp học**: Thêm, sửa, xóa, xem danh sách lớp học
2. **Sinh viên**: Thêm, sửa, xóa, xem danh sách sinh viên
3. **Đăng ký học**: Thêm, sửa, xóa, xem điểm thi của sinh viên

### Truy vấn toàn cục

1. **Truy vấn 1 - Khoa của một sinh viên**
   - Input: Mã sinh viên (MaSV)
   - Output: Tên khoa mà sinh viên đang theo học

2. **Truy vấn 2 - Điểm của sinh viên trong tất cả các môn học**
   - Input: Mã sinh viên (MaSV)
   - Output: Danh sách các môn học cùng điểm thi (Diem1, Diem2, Diem3)

3. **Truy vấn 3 - Trung bình điểm cao nhất của mỗi khoa**
   - Mô tả: Tính điểm trung bình của từng sinh viên, sau đó xác định sinh viên có điểm trung bình cao nhất trong mỗi khoa
   - Output: Khoa, Mã sinh viên, Họ tên, Điểm trung bình cao nhất

## 🔍 Mức trong suốt

| Mức | Ý nghĩa | Biểu hiện trong đồ án |
|-----|---------|----------------------|
| **Trong suốt phân mảnh** | Người dùng thao tác như thể chỉ có một bảng duy nhất | Các view toàn cục (UNION ALL các bảng mảnh) |
| **Trong suốt vị trí** | Người dùng không cần biết dữ liệu ở site nào | View tham chiếu trực tiếp đến database site bằng tên đầy đủ (SiteA.dbo.TableName) |

## 🛠️ Công nghệ sử dụng

- ASP.NET Core 8.0 MVC
- SQL Server
- Dapper (Micro ORM)
- Bootstrap 5
- Font Awesome

## 📁 Cấu trúc thư mục

```
ClubManagement/
├── Controllers/        # Các controller xử lý logic
│   ├── LopController.cs
│   ├── SinhVienController.cs
│   ├── DangKyController.cs
│   └── TruyVanController.cs
├── Models/            # Các entity classes
│   ├── Lop.cs
│   ├── SinhVien.cs
│   └── DangKy.cs
├── Views/             # Các view Razor
│   ├── Lop/
│   ├── SinhVien/
│   ├── DangKy/
│   └── TruyVan/
├── Data/              # Database context
└── wwwroot/           # Static files
```

## 📝 Lưu ý

- Đảm bảo SQL Server đang chạy
- Kiểm tra quyền truy cập cross-database
- Connection string phải trỏ đến database `StudentManagementGlobal`
- Dữ liệu được phân mảnh theo khoa:
  - SiteA: Công nghệ thông tin
  - SiteB: Kinh tế
  - SiteC: Cơ khí

## 📖 Tài liệu tham khảo

- [ASP.NET Core MVC](https://docs.microsoft.com/en-us/aspnet/core/mvc/)
- [Dapper](https://github.com/DapperLib/Dapper)
- [SQL Server Distributed Databases](https://docs.microsoft.com/en-us/sql/relational-databases/distributed-queries/)
