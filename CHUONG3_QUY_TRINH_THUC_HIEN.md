# CHƯƠNG 3: QUY TRÌNH THỰC HIỆN

## 3.1. Các bước triển khai

### 3.1.1. Giai đoạn 1: Phân tích và thiết kế hệ thống

#### Bước 1: Phân tích yêu cầu
- **Mục tiêu**: Xây dựng hệ thống quản lý sinh viên với cơ sở dữ liệu phân tán
- **Yêu cầu chức năng**:
  - Quản lý thông tin lớp học (CRUD)
  - Quản lý thông tin sinh viên (CRUD)
  - Quản lý điểm thi của sinh viên (CRUD)
  - Thực hiện các truy vấn phân tán phức tạp
- **Yêu cầu phi chức năng**:
  - Tính trong suốt: Người dùng không cần biết dữ liệu được lưu ở site nào
  - Tính nhất quán: Dữ liệu phải đồng bộ giữa các site
  - Hiệu năng: Truy vấn nhanh trên dữ liệu phân tán

#### Bước 2: Thiết kế kiến trúc CSDL phân tán
- **Mô hình**: Toàn cục duy nhất (Global Schema)
- **Số lượng site**: 4 database
  - `StudentManagementGlobal`: Database toàn cục chứa các view và trigger
  - `SiteA`: Chứa dữ liệu khoa Công nghệ thông tin
  - `SiteB`: Chứa dữ liệu khoa Kinh tế
  - `SiteC`: Chứa dữ liệu khoa Cơ khí
- **Chiến lược phân mảnh**: Phân mảnh ngang (Horizontal Fragmentation) theo khoa

#### Bước 3: Thiết kế lược đồ dữ liệu
- **Bảng Lop**: Lưu thông tin lớp học
  - MaLop (PK), TenLop, Khoa
- **Bảng SinhVien**: Lưu thông tin sinh viên
  - MaSV (PK), HoTen, Phai, NgaySinh, MaLop (FK), HocBong
- **Bảng DangKy**: Lưu điểm thi của sinh viên
  - MaSV (PK, FK), MaMon (PK), Diem1, Diem2, Diem3

#### Bước 4: Thiết kế kiến trúc ứng dụng
- **Mô hình**: ASP.NET Core MVC
- **Công nghệ**:
  - Backend: ASP.NET Core 8.0
  - Database: SQL Server
  - ORM: Dapper (Micro ORM)
  - Frontend: Razor Views, Bootstrap 5

### 3.1.2. Giai đoạn 2: Triển khai cơ sở dữ liệu phân tán

#### Bước 1: Tạo các database site (SiteA, SiteB, SiteC)
```sql
CREATE DATABASE SiteA;
CREATE DATABASE SiteB;
CREATE DATABASE SiteC;
```

#### Bước 2: Tạo bảng thật tại mỗi site
- Tạo bảng `Lop`, `SinhVien`, `DangKy` tại SiteA
- Tạo bảng `Lop`, `SinhVien`, `DangKy` tại SiteB
- Tạo bảng `Lop`, `SinhVien`, `DangKy` tại SiteC
- Thiết lập các ràng buộc khóa ngoại (Foreign Key)

#### Bước 3: Tạo database toàn cục (StudentManagementGlobal)
```sql
CREATE DATABASE StudentManagementGlobal;
```

#### Bước 4: Tạo các view toàn cục sử dụng UNION ALL
```sql
-- View Lop toàn cục
CREATE VIEW vw_Lop_Global AS
SELECT * FROM SiteA.dbo.Lop
UNION ALL
SELECT * FROM SiteB.dbo.Lop
UNION ALL
SELECT * FROM SiteC.dbo.Lop;

-- View SinhVien toàn cục
CREATE VIEW vw_SinhVien_Global AS
SELECT * FROM SiteA.dbo.SinhVien
UNION ALL
SELECT * FROM SiteB.dbo.SinhVien
UNION ALL
SELECT * FROM SiteC.dbo.SinhVien;

-- View DangKy toàn cục
CREATE VIEW vw_DangKy_Global AS
SELECT * FROM SiteA.dbo.DangKy
UNION ALL
SELECT * FROM SiteB.dbo.DangKy
UNION ALL
SELECT * FROM SiteC.dbo.DangKy;
```

#### Bước 5: Tạo trigger INSTEAD OF để định tuyến dữ liệu
- **Trigger INSERT**: Định tuyến dữ liệu mới đến site phù hợp dựa trên khoa
- **Trigger UPDATE**: Cập nhật dữ liệu tại site chứa dữ liệu đó
- **Trigger DELETE**: Xóa dữ liệu từ site chứa dữ liệu đó

**Ví dụ trigger INSERT cho Lop**:
```sql
CREATE TRIGGER trg_Lop_Insert ON vw_Lop_Global
INSTEAD OF INSERT
AS
BEGIN
    -- Phân mảnh theo khoa
    INSERT INTO SiteA.dbo.Lop 
    SELECT * FROM inserted 
    WHERE Khoa = N'Công nghệ thông tin';
    
    INSERT INTO SiteB.dbo.Lop 
    SELECT * FROM inserted 
    WHERE Khoa = N'Kinh tế';
    
    INSERT INTO SiteC.dbo.Lop 
    SELECT * FROM inserted 
    WHERE Khoa = N'Cơ khí';
END;
```

#### Bước 6: Thêm dữ liệu mẫu
- Thêm dữ liệu lớp học cho 3 khoa
- Thêm dữ liệu sinh viên (3 sinh viên/khoa)
- Thêm dữ liệu điểm thi cho các sinh viên

### 3.1.3. Giai đoạn 3: Phát triển ứng dụng web

#### Bước 1: Khởi tạo project ASP.NET Core MVC
```bash
dotnet new mvc -n ClubManagement
cd ClubManagement
```

#### Bước 2: Cài đặt các package cần thiết
```bash
dotnet add package Dapper
dotnet add package Microsoft.Data.SqlClient
```

#### Bước 3: Tạo lớp DbContext để kết nối database
```csharp
public class DbContext
{
    private readonly string _connectionString;
    
    public DbContext(IConfiguration configuration)
    {
        _connectionString = configuration.GetConnectionString("DefaultConnection");
    }
    
    public SqlConnection GetConnection()
    {
        return new SqlConnection(_connectionString);
    }
}
```

#### Bước 4: Tạo các Model classes
- `Lop.cs`: Model cho bảng Lop
- `SinhVien.cs`: Model cho bảng SinhVien
- `DangKy.cs`: Model cho bảng DangKy

#### Bước 5: Phát triển các Controller
- **LopController**: Xử lý CRUD cho lớp học
  - Index: Hiển thị danh sách lớp
  - Create: Thêm lớp mới
  - Edit: Sửa thông tin lớp
  - Delete: Xóa lớp
  
- **SinhVienController**: Xử lý CRUD cho sinh viên
  - Index: Hiển thị danh sách sinh viên
  - Create: Thêm sinh viên mới (kiểm tra tuổi >= 17)
  - Edit: Sửa thông tin sinh viên
  - Delete: Xóa sinh viên
  
- **DangKyController**: Xử lý CRUD cho đăng ký học
  - Index: Hiển thị danh sách đăng ký
  - Create: Thêm điểm thi
  - Edit: Sửa điểm thi
  - Delete: Xóa đăng ký
  
- **TruyVanController**: Xử lý các truy vấn phân tán
  - Query1: Tìm khoa của sinh viên
  - Query2: Xem điểm thi của sinh viên
  - Query3: Tìm sinh viên có điểm TB cao nhất mỗi khoa

#### Bước 6: Phát triển các View (Razor)
- Tạo view cho mỗi action trong controller
- Sử dụng Bootstrap 5 để tạo giao diện đẹp
- Tạo layout chung (_Layout.cshtml)
- Tạo navigation menu

#### Bước 7: Cấu hình Connection String
```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=YOUR_SERVER;Database=StudentManagementGlobal;Trusted_Connection=True;TrustServerCertificate=True;"
  }
}
```

### 3.1.4. Giai đoạn 4: Kiểm thử và tối ưu

#### Bước 1: Kiểm thử chức năng CRUD
- Test thêm lớp học cho từng khoa → Kiểm tra dữ liệu vào đúng site
- Test thêm sinh viên → Kiểm tra phân mảnh theo lớp
- Test cập nhật thông tin → Kiểm tra trigger UPDATE
- Test xóa dữ liệu → Kiểm tra cascade delete

#### Bước 2: Kiểm thử tính trong suốt
- Thực hiện truy vấn trên view toàn cục
- Kiểm tra người dùng không cần biết dữ liệu ở site nào
- Kiểm tra kết quả trả về đầy đủ từ tất cả các site

#### Bước 3: Kiểm thử các truy vấn phân tán
- **Truy vấn 1**: Nhập mã sinh viên → Hiển thị khoa
- **Truy vấn 2**: Nhập mã sinh viên → Hiển thị tất cả điểm thi
- **Truy vấn 3**: Hiển thị sinh viên có điểm TB cao nhất mỗi khoa

#### Bước 4: Kiểm thử validation
- Kiểm tra không cho phép trùng mã lớp
- Kiểm tra không cho phép trùng mã sinh viên
- Kiểm tra tuổi sinh viên >= 17
- Kiểm tra điểm thi trong khoảng 0-10

#### Bước 5: Tối ưu hiệu năng
- Thêm index cho các cột thường xuyên truy vấn
- Tối ưu câu truy vấn JOIN
- Sử dụng async/await cho các thao tác database



## 3.2. Sơ đồ/Mô hình quy trình

### 3.2.1. Sơ đồ tổng quan kiến trúc hệ thống

```
┌─────────────────────────────────────────────────────────────────┐
│                         NGƯỜI DÙNG                              │
│                    (Truy cập qua Web Browser)                   │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             │ HTTP Request/Response
                             ↓
┌─────────────────────────────────────────────────────────────────┐
│                    ỨNG DỤNG WEB ASP.NET CORE MVC                │
├─────────────────────────────────────────────────────────────────┤
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐          │
│  │   Lop        │  │  SinhVien    │  │   DangKy     │          │
│  │  Controller  │  │  Controller  │  │  Controller  │          │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘          │
│         │                 │                  │                   │
│         └─────────────────┴──────────────────┘                   │
│                           │                                      │
│                  ┌────────▼────────┐                            │
│                  │   DbContext     │                            │
│                  │  (Dapper ORM)   │                            │
│                  └────────┬────────┘                            │
└───────────────────────────┼─────────────────────────────────────┘
                            │
                            │ SQL Query
                            ↓
┌─────────────────────────────────────────────────────────────────┐
│           DATABASE TOÀN CỤC (StudentManagementGlobal)           │
│                         GLOBAL SCHEMA                           │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  ┌──────────────────┐  ┌──────────────────┐  ┌──────────────┐ │
│  │ vw_Lop_Global    │  │vw_SinhVien_Global│  │vw_DangKy     │ │
│  │                  │  │                  │  │_Global       │ │
│  │ + trg_Insert     │  │ + trg_Insert     │  │+ trg_Insert  │ │
│  │ + trg_Update     │  │ + trg_Update     │  │+ trg_Update  │ │
│  │ + trg_Delete     │  │ + trg_Delete     │  │+ trg_Delete  │ │
│  └────────┬─────────┘  └────────┬─────────┘  └──────┬───────┘ │
│           │                     │                    │          │
└───────────┼─────────────────────┼────────────────────┼──────────┘
            │                     │                    │
            │ UNION ALL           │ UNION ALL          │ UNION ALL
            │ + Trigger Routing   │ + Trigger Routing  │ + Trigger
            │                     │                    │
    ┌───────┴────────┬────────────┴────────┬───────────┴──────┐
    │                │                     │                  │
    ↓                ↓                     ↓                  ↓
┌─────────────┐  ┌─────────────┐  ┌─────────────┐
│   SITE A    │  │   SITE B    │  │   SITE C    │
│  (SiteA)    │  │  (SiteB)    │  │  (SiteC)    │
├─────────────┤  ├─────────────┤  ├─────────────┤
│ Khoa: CNTT  │  │ Khoa: KT    │  │ Khoa: CK    │
│             │  │             │  │             │
│ ┌─────────┐ │  │ ┌─────────┐ │  │ ┌─────────┐ │
│ │   Lop   │ │  │ │   Lop   │ │  │ │   Lop   │ │
│ └─────────┘ │  │ └─────────┘ │  │ └─────────┘ │
│ ┌─────────┐ │  │ ┌─────────┐ │  │ ┌─────────┐ │
│ │SinhVien │ │  │ │SinhVien │ │  │ │SinhVien │ │
│ └─────────┘ │  │ └─────────┘ │  │ └─────────┘ │
│ ┌─────────┐ │  │ ┌─────────┐ │  │ ┌─────────┐ │
│ │ DangKy  │ │  │ │ DangKy  │ │  │ │ DangKy  │ │
│ └─────────┘ │  │ └─────────┘ │  │ └─────────┘ │
└─────────────┘  └─────────────┘  └─────────────┘
```

### 3.2.2. Quy trình xử lý thêm dữ liệu (INSERT)

```
┌──────────────────────────────────────────────────────────────┐
│ BƯỚC 1: User nhập thông tin lớp mới qua giao diện web       │
│ Ví dụ: MaLop='CNTT03', TenLop='CNTT 03', Khoa='CNTT'        │
└────────────────────────┬─────────────────────────────────────┘
                         │
                         ↓
┌──────────────────────────────────────────────────────────────┐
│ BƯỚC 2: LopController.Create() nhận dữ liệu                  │
│ - Validate dữ liệu (ModelState)                              │
│ - Kiểm tra trùng mã lớp                                      │
└────────────────────────┬─────────────────────────────────────┘
                         │
                         ↓
┌──────────────────────────────────────────────────────────────┐
│ BƯỚC 3: Thực thi câu lệnh SQL                                │
│ INSERT INTO vw_Lop_Global VALUES ('CNTT03', 'CNTT 03', ...)  │
└────────────────────────┬─────────────────────────────────────┘
                         │
                         ↓
┌──────────────────────────────────────────────────────────────┐
│ BƯỚC 4: Trigger trg_Lop_Insert được kích hoạt               │
│ - Kiểm tra giá trị cột Khoa                                  │
│ - Định tuyến đến site phù hợp                                │
└────────────────────────┬─────────────────────────────────────┘
                         │
                         ↓
┌──────────────────────────────────────────────────────────────┐
│ BƯỚC 5: Dữ liệu được insert vào site tương ứng              │
│ IF Khoa = 'Công nghệ thông tin' → INSERT vào SiteA.dbo.Lop  │
│ IF Khoa = 'Kinh tế' → INSERT vào SiteB.dbo.Lop              │
│ IF Khoa = 'Cơ khí' → INSERT vào SiteC.dbo.Lop               │
└────────────────────────┬─────────────────────────────────────┘
                         │
                         ↓
┌──────────────────────────────────────────────────────────────┐
│ BƯỚC 6: Trả kết quả về cho người dùng                        │
│ - Redirect về trang Index                                    │
│ - Hiển thị danh sách lớp đã cập nhật                         │
└──────────────────────────────────────────────────────────────┘
```

### 3.2.3. Quy trình xử lý cập nhật dữ liệu (UPDATE)

```
┌──────────────────────────────────────────────────────────────┐
│ BƯỚC 1: User chọn "Sửa" một lớp học                          │
│ Ví dụ: Thay đổi Khoa từ 'CNTT' sang 'Kinh tế'               │
└────────────────────────┬─────────────────────────────────────┘
                         │
                         ↓
┌──────────────────────────────────────────────────────────────┐
│ BƯỚC 2: LopController.Edit() nhận dữ liệu                    │
│ - Validate dữ liệu                                           │
└────────────────────────┬─────────────────────────────────────┘
                         │
                         ↓
┌──────────────────────────────────────────────────────────────┐
│ BƯỚC 3: Thực thi câu lệnh UPDATE                             │
│ UPDATE vw_Lop_Global SET Khoa='Kinh tế' WHERE MaLop='...'   │
└────────────────────────┬─────────────────────────────────────┘
                         │
                         ↓
┌──────────────────────────────────────────────────────────────┐
│ BƯỚC 4: Trigger trg_Lop_Update được kích hoạt               │
│ - So sánh Khoa cũ và Khoa mới                                │
│ - Nếu Khoa thay đổi → Chuyển dữ liệu sang site mới          │
└────────────────────────┬─────────────────────────────────────┘
                         │
                         ↓
┌──────────────────────────────────────────────────────────────┐
│ BƯỚC 5: Xử lý chuyển dữ liệu (nếu Khoa thay đổi)            │
│ 5.1. Lưu tạm SinhVien và DangKy liên quan                    │
│ 5.2. Xóa DangKy → SinhVien → Lop từ site cũ                 │
│ 5.3. Thêm Lop → SinhVien → DangKy vào site mới              │
└────────────────────────┬─────────────────────────────────────┘
                         │
                         ↓
┌──────────────────────────────────────────────────────────────┐
│ BƯỚC 6: Trả kết quả về cho người dùng                        │
└──────────────────────────────────────────────────────────────┘
```

### 3.2.4. Quy trình xử lý truy vấn phân tán

#### Truy vấn 1: Tìm khoa của sinh viên

```
┌──────────────────────────────────────────────────────────────┐
│ BƯỚC 1: User nhập mã sinh viên (VD: SV001)                   │
└────────────────────────┬─────────────────────────────────────┘
                         │
                         ↓
┌──────────────────────────────────────────────────────────────┐
│ BƯỚC 2: TruyVanController.Query1() thực thi SQL              │
│ SELECT l.Khoa FROM vw_SinhVien_Global s                      │
│ JOIN vw_Lop_Global l ON s.MaLop = l.MaLop                    │
│ WHERE s.MaSV = 'SV001'                                       │
└────────────────────────┬─────────────────────────────────────┘
                         │
                         ↓
┌──────────────────────────────────────────────────────────────┐
│ BƯỚC 3: SQL Server thực hiện truy vấn phân tán               │
│ 3.1. Tìm SV001 trong vw_SinhVien_Global (UNION ALL 3 site)  │
│ 3.2. JOIN với vw_Lop_Global để lấy thông tin Khoa           │
└────────────────────────┬─────────────────────────────────────┘
                         │
                         ↓
┌──────────────────────────────────────────────────────────────┐
│ BƯỚC 4: Kết quả được trả về                                  │
│ Khoa: "Công nghệ thông tin"                                  │
└────────────────────────┬─────────────────────────────────────┘
                         │
                         ↓
┌──────────────────────────────────────────────────────────────┐
│ BƯỚC 5: Hiển thị kết quả trên giao diện web                  │
└──────────────────────────────────────────────────────────────┘
```

#### Truy vấn 3: Sinh viên có điểm TB cao nhất mỗi khoa

```
┌──────────────────────────────────────────────────────────────┐
│ BƯỚC 1: User truy cập trang Query3                           │
└────────────────────────┬─────────────────────────────────────┘
                         │
                         ↓
┌──────────────────────────────────────────────────────────────┐
│ BƯỚC 2: TruyVanController.Query3() thực thi SQL phức tạp     │
│ WITH DiemTB AS (                                             │
│   SELECT s.MaSV, s.HoTen, l.Khoa,                            │
│          AVG((Diem1+Diem2+Diem3)/3.0) AS DiemTrungBinh       │
│   FROM vw_SinhVien_Global s                                  │
│   JOIN vw_Lop_Global l ON s.MaLop = l.MaLop                  │
│   JOIN vw_DangKy_Global d ON s.MaSV = d.MaSV                 │
│   GROUP BY s.MaSV, s.HoTen, l.Khoa                           │
│ )                                                            │
│ SELECT * FROM DiemTB t                                       │
│ WHERE DiemTrungBinh = (SELECT MAX(DiemTrungBinh)             │
│                        FROM DiemTB WHERE Khoa = t.Khoa)      │
└────────────────────────┬─────────────────────────────────────┘
                         │
                         ↓
┌──────────────────────────────────────────────────────────────┐
│ BƯỚC 3: SQL Server xử lý truy vấn trên 3 site               │
│ 3.1. Lấy dữ liệu từ SiteA (CNTT)                             │
│      - JOIN SinhVien + Lop + DangKy                          │
│      - Tính điểm TB của từng sinh viên                       │
│ 3.2. Lấy dữ liệu từ SiteB (Kinh tế)                          │
│      - JOIN SinhVien + Lop + DangKy                          │
│      - Tính điểm TB của từng sinh viên                       │
│ 3.3. Lấy dữ liệu từ SiteC (Cơ khí)                           │
│      - JOIN SinhVien + Lop + DangKy                          │
│      - Tính điểm TB của từng sinh viên                       │
│ 3.4. UNION ALL kết quả từ 3 site                             │
│ 3.5. Tìm MAX điểm TB của mỗi khoa                            │
└────────────────────────┬─────────────────────────────────────┘
                         │
                         ↓
┌──────────────────────────────────────────────────────────────┐
│ BƯỚC 4: Kết quả được trả về                                  │
│ - Khoa CNTT: SV002 - Trần Thị B - Điểm TB: 8.67             │
│ - Khoa Kinh tế: SV005 - Hoàng Thị E - Điểm TB: 9.17         │
│ - Khoa Cơ khí: SV008 - Bùi Thị H - Điểm TB: 8.83            │
└────────────────────────┬─────────────────────────────────────┘
                         │
                         ↓
┌──────────────────────────────────────────────────────────────┐
│ BƯỚC 5: Hiển thị kết quả dạng bảng trên giao diện            │
└──────────────────────────────────────────────────────────────┘
```

### 3.2.5. Sơ đồ phân mảnh dữ liệu

```
                    ┌─────────────────────────┐
                    │   BẢNG LOP TOÀN CỤC     │
                    │  (vw_Lop_Global)        │
                    └────────────┬────────────┘
                                 │
                    Phân mảnh theo cột "Khoa"
                                 │
        ┌────────────────────────┼────────────────────────┐
        │                        │                        │
        ↓                        ↓                        ↓
┌───────────────┐        ┌───────────────┐      ┌───────────────┐
│    SITE A     │        │    SITE B     │      │    SITE C     │
│               │        │               │      │               │
│ Khoa = 'CNTT' │        │ Khoa = 'KT'   │      │ Khoa = 'CK'   │
│               │        │               │      │               │
│ Lop:          │        │ Lop:          │      │ Lop:          │
│ - CNTT01      │        │ - KT01        │      │ - CK01        │
│ - CNTT02      │        │ - KT02        │      │ - CK02        │
│               │        │               │      │               │
│ SinhVien:     │        │ SinhVien:     │      │ SinhVien:     │
│ - SV001       │        │ - SV004       │      │ - SV007       │
│ - SV002       │        │ - SV005       │      │ - SV008       │
│ - SV003       │        │ - SV006       │      │ - SV009       │
│               │        │               │      │               │
│ DangKy:       │        │ DangKy:       │      │ DangKy:       │
│ - SV001+MON01 │        │ - SV004+MON03 │      │ - SV007+MON05 │
│ - SV001+MON02 │        │ - SV005+MON03 │      │ - SV007+MON06 │
│ - SV002+MON01 │        │ - SV005+MON04 │      │ - SV008+MON05 │
│ - ...         │        │ - ...         │      │ - ...         │
└───────────────┘        └───────────────┘      └───────────────┘
```

### 3.2.6. Sơ đồ luồng dữ liệu (Data Flow Diagram)

```
                    ┌─────────────────┐
                    │   NGƯỜI DÙNG    │
                    └────────┬────────┘
                             │
                    ┌────────▼────────┐
                    │  Giao diện Web  │
                    │  (Razor Views)  │
                    └────────┬────────┘
                             │
                    ┌────────▼────────┐
                    │   Controllers   │
                    │  - LopCtrl      │
                    │  - SinhVienCtrl │
                    │  - DangKyCtrl   │
                    │  - TruyVanCtrl  │
                    └────────┬────────┘
                             │
                    ┌────────▼────────┐
                    │   DbContext     │
                    │   (Dapper)      │
                    └────────┬────────┘
                             │
                    ┌────────▼────────┐
                    │  Global Views   │
                    │  + Triggers     │
                    └────────┬────────┘
                             │
              ┌──────────────┼──────────────┐
              │              │              │
         ┌────▼────┐    ┌────▼────┐   ┌────▼────┐
         │ Site A  │    │ Site B  │   │ Site C  │
         │ Tables  │    │ Tables  │   │ Tables  │
         └─────────┘    └─────────┘   └─────────┘
```



## 3.3. Phân công công việc trong nhóm

### 3.3.1. Cấu trúc nhóm và vai trò

#### Nhóm trưởng (Team Leader)
**Vai trò**: Điều phối, quản lý tiến độ, tổng hợp báo cáo

**Nhiệm vụ chính**:
- Lập kế hoạch triển khai dự án
- Phân công công việc cho các thành viên
- Theo dõi tiến độ và giải quyết vấn đề
- Tổng hợp và hoàn thiện báo cáo
- Review code và kiểm tra chất lượng
- Chuẩn bị slide thuyết trình

**Thời gian**: Xuyên suốt dự án

---

#### Thành viên 1: Database Developer
**Vai trò**: Thiết kế và triển khai cơ sở dữ liệu phân tán

**Nhiệm vụ chính**:
1. **Thiết kế CSDL** (Tuần 1-2)
   - Thiết kế lược đồ quan hệ (ERD)
   - Xác định chiến lược phân mảnh
   - Thiết kế quy tắc phân mảnh theo khoa

2. **Triển khai Database** (Tuần 2-3)
   - Tạo 4 database (Global + 3 Sites)
   - Tạo bảng thật tại mỗi site
   - Thiết lập ràng buộc khóa ngoại
   - Tạo dữ liệu mẫu

3. **Tạo View và Trigger** (Tuần 3-4)
   - Tạo 3 view toàn cục (UNION ALL)
   - Viết 9 trigger INSTEAD OF (3 view × 3 trigger)
   - Kiểm thử trigger với các trường hợp đặc biệt
   - Tối ưu hiệu năng truy vấn

4. **Viết báo cáo** (Tuần 5)
   - Phần thiết kế CSDL
   - Phần phân mảnh dữ liệu
   - Phần trigger và view

**Deliverables**:
- File `DatabaseSetup_Student.sql`
- Tài liệu thiết kế CSDL
- Sơ đồ ERD

---

#### Thành viên 2: Backend Developer
**Vai trò**: Phát triển logic nghiệp vụ và xử lý dữ liệu

**Nhiệm vụ chính**:
1. **Setup Project** (Tuần 2)
   - Khởi tạo project ASP.NET Core MVC
   - Cài đặt các package (Dapper, SqlClient)
   - Cấu hình connection string
   - Tạo DbContext

2. **Phát triển Models** (Tuần 2-3)
   - Tạo class `Lop.cs`
   - Tạo class `SinhVien.cs`
   - Tạo class `DangKy.cs`
   - Tạo class `TruyVanViewModel.cs`

3. **Phát triển Controllers** (Tuần 3-4)
   - `LopController`: CRUD cho lớp học
   - `SinhVienController`: CRUD cho sinh viên
   - `DangKyController`: CRUD cho đăng ký học
   - `TruyVanController`: 3 truy vấn phân tán
   - Implement validation logic
   - Xử lý exception

4. **Kiểm thử Backend** (Tuần 4-5)
   - Test CRUD operations
   - Test validation rules
   - Test distributed queries
   - Debug và fix bugs

5. **Viết báo cáo** (Tuần 5)
   - Phần kiến trúc ứng dụng
   - Phần xử lý nghiệp vụ
   - Phần API và Controllers

**Deliverables**:
- Các file Controller
- Các file Model
- DbContext
- Tài liệu API

---

#### Thành viên 3: Frontend Developer
**Vai trò**: Phát triển giao diện người dùng

**Nhiệm vụ chính**:
1. **Thiết kế giao diện** (Tuần 2-3)
   - Thiết kế wireframe/mockup
   - Chọn theme Bootstrap
   - Thiết kế layout chung
   - Thiết kế navigation menu

2. **Phát triển Views** (Tuần 3-4)
   - `_Layout.cshtml`: Layout chung
   - Views cho Lop (Index, Create, Edit, Delete)
   - Views cho SinhVien (Index, Create, Edit, Delete)
   - Views cho DangKy (Index, Create, Edit, Delete)
   - Views cho TruyVan (Query1, Query2, Query3)
   - Trang Home/Index

3. **Tích hợp Frontend-Backend** (Tuần 4)
   - Kết nối views với controllers
   - Implement form validation
   - Xử lý hiển thị lỗi
   - Implement AJAX (nếu cần)

4. **Tối ưu UX/UI** (Tuần 4-5)
   - Responsive design
   - Thêm icon (Font Awesome)
   - Thêm animation/transition
   - Kiểm tra cross-browser

5. **Viết báo cáo** (Tuần 5)
   - Phần giao diện người dùng
   - Phần hướng dẫn sử dụng
   - Chụp screenshot các màn hình

**Deliverables**:
- Các file View (.cshtml)
- File CSS/JS tùy chỉnh
- Tài liệu giao diện
- Screenshot các màn hình

---

#### Thành viên 4: Tester & Documentation
**Vai trò**: Kiểm thử và viết tài liệu

**Nhiệm vụ chính**:
1. **Lập kế hoạch kiểm thử** (Tuần 3)
   - Viết test cases
   - Xác định test scenarios
   - Chuẩn bị test data

2. **Thực hiện kiểm thử** (Tuần 4)
   - **Kiểm thử chức năng**:
     - Test CRUD cho Lop
     - Test CRUD cho SinhVien
     - Test CRUD cho DangKy
     - Test 3 truy vấn phân tán
   
   - **Kiểm thử tính trong suốt**:
     - Kiểm tra phân mảnh tự động
     - Kiểm tra trigger routing
     - Kiểm tra UNION ALL
   
   - **Kiểm thử validation**:
     - Test ràng buộc dữ liệu
     - Test business rules
     - Test error handling
   
   - **Kiểm thử hiệu năng**:
     - Test thời gian truy vấn
     - Test với dữ liệu lớn

3. **Báo cáo lỗi và theo dõi** (Tuần 4)
   - Ghi nhận bugs
   - Phân loại mức độ nghiêm trọng
   - Theo dõi việc fix bugs
   - Retest sau khi fix

4. **Viết tài liệu** (Tuần 4-5)
   - README.md
   - ARCHITECTURE.md
   - Hướng dẫn cài đặt
   - Hướng dẫn sử dụng
   - Tài liệu kiểm thử

5. **Viết báo cáo** (Tuần 5)
   - Phần kiểm thử
   - Phần kết quả đạt được
   - Phần hạn chế và hướng phát triển

**Deliverables**:
- Test cases document
- Bug report
- README.md
- ARCHITECTURE.md
- Tài liệu hướng dẫn

---

### 3.3.2. Bảng phân công chi tiết

| STT | Công việc | Người thực hiện | Thời gian | Kết quả mong đợi |
|-----|-----------|----------------|-----------|------------------|
| **GIAI ĐOẠN 1: PHÂN TÍCH VÀ THIẾT KẾ (Tuần 1-2)** |
| 1.1 | Phân tích yêu cầu đồ án | Cả nhóm | Tuần 1 | Tài liệu yêu cầu |
| 1.2 | Thiết kế kiến trúc CSDL phân tán | Thành viên 1 | Tuần 1 | Sơ đồ kiến trúc |
| 1.3 | Thiết kế lược đồ quan hệ (ERD) | Thành viên 1 | Tuần 1 | Sơ đồ ERD |
| 1.4 | Thiết kế chiến lược phân mảnh | Thành viên 1 | Tuần 1-2 | Tài liệu phân mảnh |
| 1.5 | Thiết kế kiến trúc ứng dụng | Thành viên 2 | Tuần 1-2 | Sơ đồ kiến trúc app |
| 1.6 | Thiết kế giao diện (Wireframe) | Thành viên 3 | Tuần 2 | Wireframe/Mockup |
| 1.7 | Lập kế hoạch kiểm thử | Thành viên 4 | Tuần 2 | Test plan |
| **GIAI ĐOẠN 2: TRIỂN KHAI DATABASE (Tuần 2-4)** |
| 2.1 | Tạo 4 database (Global + 3 Sites) | Thành viên 1 | Tuần 2 | 4 databases |
| 2.2 | Tạo bảng thật tại mỗi site | Thành viên 1 | Tuần 2 | 9 bảng (3×3) |
| 2.3 | Thiết lập ràng buộc và khóa ngoại | Thành viên 1 | Tuần 2 | Constraints |
| 2.4 | Tạo 3 view toàn cục (UNION ALL) | Thành viên 1 | Tuần 3 | 3 views |
| 2.5 | Viết 9 trigger INSTEAD OF | Thành viên 1 | Tuần 3 | 9 triggers |
| 2.6 | Thêm dữ liệu mẫu | Thành viên 1 | Tuần 3 | Sample data |
| 2.7 | Kiểm thử trigger và view | Thành viên 1, 4 | Tuần 3-4 | Test results |
| **GIAI ĐOẠN 3: PHÁT TRIỂN ỨNG DỤNG (Tuần 2-4)** |
| 3.1 | Setup project ASP.NET Core MVC | Thành viên 2 | Tuần 2 | Project structure |
| 3.2 | Cài đặt packages và config | Thành viên 2 | Tuần 2 | Dependencies |
| 3.3 | Tạo DbContext | Thành viên 2 | Tuần 2 | DbContext.cs |
| 3.4 | Tạo các Model classes | Thành viên 2 | Tuần 2-3 | 4 models |
| 3.5 | Phát triển LopController | Thành viên 2 | Tuần 3 | CRUD Lop |
| 3.6 | Phát triển SinhVienController | Thành viên 2 | Tuần 3 | CRUD SinhVien |
| 3.7 | Phát triển DangKyController | Thành viên 2 | Tuần 3 | CRUD DangKy |
| 3.8 | Phát triển TruyVanController | Thành viên 2 | Tuần 3-4 | 3 queries |
| 3.9 | Tạo Layout chung | Thành viên 3 | Tuần 3 | _Layout.cshtml |
| 3.10 | Tạo Views cho Lop | Thành viên 3 | Tuần 3 | 4 views |
| 3.11 | Tạo Views cho SinhVien | Thành viên 3 | Tuần 3 | 4 views |
| 3.12 | Tạo Views cho DangKy | Thành viên 3 | Tuần 3-4 | 4 views |
| 3.13 | Tạo Views cho TruyVan | Thành viên 3 | Tuần 4 | 3 views |
| 3.14 | Tạo trang Home | Thành viên 3 | Tuần 4 | Home page |
| 3.15 | Tích hợp Frontend-Backend | Thành viên 2, 3 | Tuần 4 | Working app |
| **GIAI ĐOẠN 4: KIỂM THỬ (Tuần 4)** |
| 4.1 | Kiểm thử CRUD Lop | Thành viên 4 | Tuần 4 | Test report |
| 4.2 | Kiểm thử CRUD SinhVien | Thành viên 4 | Tuần 4 | Test report |
| 4.3 | Kiểm thử CRUD DangKy | Thành viên 4 | Tuần 4 | Test report |
| 4.4 | Kiểm thử 3 truy vấn phân tán | Thành viên 4 | Tuần 4 | Test report |
| 4.5 | Kiểm thử tính trong suốt | Thành viên 4 | Tuần 4 | Test report |
| 4.6 | Kiểm thử validation | Thành viên 4 | Tuần 4 | Test report |
| 4.7 | Báo cáo bugs và fix | Thành viên 2, 4 | Tuần 4 | Bug fixes |
| **GIAI ĐOẠN 5: TÀI LIỆU VÀ BÁO CÁO (Tuần 5)** |
| 5.1 | Viết README.md | Thành viên 4 | Tuần 5 | README.md |
| 5.2 | Viết ARCHITECTURE.md | Thành viên 4 | Tuần 5 | ARCHITECTURE.md |
| 5.3 | Viết báo cáo Chương 1 | Nhóm trưởng | Tuần 5 | Chương 1 |
| 5.4 | Viết báo cáo Chương 2 | Thành viên 1 | Tuần 5 | Chương 2 |
| 5.5 | Viết báo cáo Chương 3 | Thành viên 2, 3 | Tuần 5 | Chương 3 |
| 5.6 | Viết báo cáo Chương 4 | Thành viên 4 | Tuần 5 | Chương 4 |
| 5.7 | Tổng hợp và hoàn thiện báo cáo | Nhóm trưởng | Tuần 5 | Báo cáo hoàn chỉnh |
| 5.8 | Chuẩn bị slide thuyết trình | Cả nhóm | Tuần 5 | PowerPoint |
| 5.9 | Tập thuyết trình | Cả nhóm | Tuần 5 | Demo ready |

### 3.3.3. Lịch họp nhóm

| Lần họp | Thời gian | Nội dung | Người chủ trì |
|---------|-----------|----------|---------------|
| Họp 1 | Tuần 1 | Kick-off meeting, phân tích yêu cầu, phân công công việc | Nhóm trưởng |
| Họp 2 | Tuần 2 | Review thiết kế CSDL và kiến trúc ứng dụng | Thành viên 1, 2 |
| Họp 3 | Tuần 3 | Review tiến độ triển khai database và backend | Nhóm trưởng |
| Họp 4 | Tuần 4 | Review tích hợp và kiểm thử, xử lý bugs | Cả nhóm |
| Họp 5 | Tuần 5 | Review báo cáo và chuẩn bị thuyết trình | Nhóm trưởng |

### 3.3.4. Công cụ hỗ trợ làm việc nhóm

| Công cụ | Mục đích sử dụng |
|---------|------------------|
| **Git/GitHub** | Quản lý source code, version control |
| **Microsoft Teams/Zalo** | Giao tiếp, họp online |
| **Trello/Notion** | Quản lý task, theo dõi tiến độ |
| **Google Drive** | Chia sẻ tài liệu, báo cáo |
| **SQL Server Management Studio** | Quản lý database |
| **Visual Studio 2022** | IDE phát triển ứng dụng |
| **Figma/Draw.io** | Thiết kế wireframe, sơ đồ |

### 3.3.5. Quy tắc làm việc nhóm

1. **Commit code thường xuyên**: Mỗi ngày ít nhất 1 commit
2. **Code review**: Mọi pull request phải được review trước khi merge
3. **Naming convention**: Tuân thủ chuẩn C# và SQL Server
4. **Comment code**: Giải thích logic phức tạp
5. **Báo cáo tiến độ**: Cập nhật tiến độ hàng ngày trên Trello
6. **Họp định kỳ**: Mỗi tuần 1 lần, thời gian cố định
7. **Hỗ trợ lẫn nhau**: Sẵn sàng giúp đỡ khi thành viên gặp khó khăn

### 3.3.6. Đánh giá đóng góp của từng thành viên

| Thành viên | Công việc chính | Tỷ lệ đóng góp |
|------------|----------------|----------------|
| Nhóm trưởng | Quản lý dự án, tổng hợp báo cáo, review code | 25% |
| Thành viên 1 | Thiết kế và triển khai CSDL phân tán | 25% |
| Thành viên 2 | Phát triển backend (Controllers, Models) | 25% |
| Thành viên 3 | Phát triển frontend (Views, UI/UX) | 15% |
| Thành viên 4 | Kiểm thử và viết tài liệu | 10% |

**Lưu ý**: Tỷ lệ đóng góp có thể điều chỉnh tùy theo thực tế triển khai và khối lượng công việc thực tế của từng thành viên.

---

## KẾT LUẬN CHƯƠNG 3

Chương 3 đã trình bày chi tiết quy trình thực hiện đồ án từ khâu phân tích, thiết kế, triển khai đến kiểm thử. Quy trình được chia thành 4 giai đoạn chính với các bước cụ thể, rõ ràng. Các sơ đồ và mô hình quy trình giúp minh họa trực quan luồng xử lý dữ liệu trong hệ thống CSDL phân tán.

Phần phân công công việc thể hiện sự phối hợp chặt chẽ giữa các thành viên trong nhóm, đảm bảo mỗi người có vai trò và trách nhiệm rõ ràng. Việc sử dụng các công cụ hỗ trợ và tuân thủ quy tắc làm việc nhóm giúp dự án được triển khai hiệu quả và đạt chất lượng cao.

