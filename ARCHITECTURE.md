# Kiến trúc CSDL phân tán - Quản lý sinh viên

## 1. Sơ đồ tổng quan

```
                        ┌─────────────────┐
                        │      USER       │
                        │   (Người dùng)  │
                        └────────┬────────┘
                                 │
                                 │ Truy vấn/Cập nhật
                                 ↓
┌────────────────────────────────────────────────────────────────┐
│        DATABASE TOÀN CỤC (StudentManagementGlobal)             │
│                         GLOBAL SCHEMA                          │
├────────────────────────────────────────────────────────────────┤
│                                                                │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐        │
│  │vw_Lop_Global │  │vw_SinhVien   │  │vw_DangKy     │        │
│  │+ Triggers    │  │_Global       │  │_Global       │        │
│  └──────┬───────┘  │+ Triggers    │  │+ Triggers    │        │
│         │          └──────┬───────┘  └──────┬───────┘        │
│         │                 │                  │                 │
└─────────┼─────────────────┼──────────────────┼─────────────────┘
          │                 │                  │
          │ Phân mảnh       │                  │
          │ theo Khoa       │                  │
    ┌─────┴──────┬──────────┴──────────┬───────┴──────┐
    │            │                     │              │
    ↓            ↓                     ↓              ↓
┌─────────────────────────┐  ┌─────────────────────────┐  ┌─────────────────────────┐
│      SITE A             │  │      SITE B             │  │      SITE C             │
│   (Database: SiteA)     │  │   (Database: SiteB)     │  │   (Database: SiteC)     │
├─────────────────────────┤  ├─────────────────────────┤  ├─────────────────────────┤
│  Khoa: Công nghệ TT     │  │  Khoa: Kinh tế          │  │  Khoa: Cơ khí           │
│                         │  │                         │  │                         │
│ ┌─────────────────────┐ │  │ ┌─────────────────────┐ │  │ ┌─────────────────────┐ │
│ │   Lop               │ │  │ │   Lop               │ │  │ │   Lop               │ │
│ ├─────────────────────┤ │  │ ├─────────────────────┤ │  │ ├─────────────────────┤ │
│ │ MaLop (PK)          │ │  │ │ MaLop (PK)          │ │  │ │ MaLop (PK)          │ │
│ │ TenLop              │ │  │ │ TenLop              │ │  │ │ TenLop              │ │
│ │ Khoa                │ │  │ │ Khoa                │ │  │ │ Khoa                │ │
│ └─────────────────────┘ │  │ └─────────────────────┘ │  │ └─────────────────────┘ │
│                         │  │                         │  │                         │
│ ┌─────────────────────┐ │  │ ┌─────────────────────┐ │  │ ┌─────────────────────┐ │
│ │   SinhVien          │ │  │ │   SinhVien          │ │  │ │   SinhVien          │ │
│ ├─────────────────────┤ │  │ ├─────────────────────┤ │  │ ├─────────────────────┤ │
│ │ MaSV (PK)           │ │  │ │ MaSV (PK)           │ │  │ │ MaSV (PK)           │ │
│ │ HoTen               │ │  │ │ HoTen               │ │  │ │ HoTen               │ │
│ │ Phai                │ │  │ │ Phai                │ │  │ │ Phai                │ │
│ │ NgaySinh            │ │  │ │ NgaySinh            │ │  │ │ NgaySinh            │ │
│ │ MaLop (FK)          │ │  │ │ MaLop (FK)          │ │  │ │ MaLop (FK)          │ │
│ │ HocBong             │ │  │ │ HocBong             │ │  │ │ HocBong             │ │
│ └─────────────────────┘ │  │ └─────────────────────┘ │  │ └─────────────────────┘ │
│                         │  │                         │  │                         │
│ ┌─────────────────────┐ │  │ ┌─────────────────────┐ │  │ ┌─────────────────────┐ │
│ │   DangKy            │ │  │ │   DangKy            │ │  │ │   DangKy            │ │
│ ├─────────────────────┤ │  │ ├─────────────────────┤ │  │ ├─────────────────────┤ │
│ │ MaSV (PK, FK)       │ │  │ │ MaSV (PK, FK)       │ │  │ │ MaSV (PK, FK)       │ │
│ │ MaMon (PK)          │ │  │ │ MaMon (PK)          │ │  │ │ MaMon (PK)          │ │
│ │ Diem1               │ │  │ │ Diem1               │ │  │ │ Diem1               │ │
│ │ Diem2               │ │  │ │ Diem2               │ │  │ │ Diem2               │ │
│ │ Diem3               │ │  │ │ Diem3               │ │  │ │ Diem3               │ │
│ └─────────────────────┘ │  │ └─────────────────────┘ │  │ └─────────────────────┘ │
└─────────────────────────┘  └─────────────────────────┘  └─────────────────────────┘
```

## 2. Luồng xử lý dữ liệu

```
┌──────────────────────────────────────────────────────────────┐
│ STEP 1: User gửi truy vấn đến Global Schema                  │
│ INSERT INTO vw_Lop_Global VALUES ('CNTT03', 'CNTT 03', 'CNTT')│
└────────────────────────┬─────────────────────────────────────┘
                         │
                         ↓
┌──────────────────────────────────────────────────────────────┐
│ STEP 2: Trigger INSTEAD OF bắt lệnh                          │
│ trg_Lop_Insert được kích hoạt tại Global Schema              │
└────────────────────────┬─────────────────────────────────────┘
                         │
                         ↓
┌──────────────────────────────────────────────────────────────┐
│ STEP 3: Trigger định tuyến đến Site chứa dữ liệu            │
│ Kiểm tra Khoa = 'Công nghệ thông tin' → INSERT vào SiteA    │
└────────────────────────┬─────────────────────────────────────┘
                         │
                         ↓
┌──────────────────────────────────────────────────────────────┐
│ STEP 4: Dữ liệu được thêm vào Site A                         │
│ ✓ Hoàn thành - User nhận kết quả                             │
└──────────────────────────────────────────────────────────────┘
```

## 3. Phân mảnh dữ liệu theo Khoa

```
┌─────────────────────────────────────────────────────────────┐
│                    PHÂN MẢNH THEO CHIỀU NGANG               │
│                   (Horizontal Fragmentation)                │
│                      Sử dụng UNION ALL                      │
└─────────────────────────────────────────────────────────────┘

        ┌──────────────────┴──────────────────┬──────────────────┐
        │                                     │                  │
        ↓                                     ↓                  ↓
┌──────────────────┐                ┌──────────────────┐  ┌──────────────────┐
│    SITE A        │                │     SITE B       │  │     SITE C       │
│                  │                │                  │  │                  │
│  Khoa: CNTT      │                │  Khoa: Kinh tế   │  │  Khoa: Cơ khí    │
│                  │                │                  │  │                  │
│  • Lop CNTT01-02 │                │  • Lop KT01-02   │  │  • Lop CK01-02   │
│  • SV SV001-003  │                │  • SV SV004-006  │  │  • SV SV007-009  │
│  • DangKy của SV │                │  • DangKy của SV │  │  • DangKy của SV │
│    thuộc CNTT    │                │    thuộc KT      │  │    thuộc CK      │
└──────────────────┘                └──────────────────┘  └──────────────────┘

        │                                     │                  │
        └──────────────────┬──────────────────┴──────────────────┘
                           ↓
                    ┌─────────────┐
                    │ UNION ALL   │
                    │ Kết hợp dữ  │
                    │ liệu 3 site │
                    └─────────────┘
```

## 4. Cơ chế Trigger INSTEAD OF với định tuyến

```
┌─────────────────────────────────────────────────────────────┐
│         MỖI VIEW CÓ 3 TRIGGER VỚI LOGIC ĐỊNH TUYẾN          │
└─────────────────────────────────────────────────────────────┘

    VIEW: vw_Lop_Global (UNION ALL từ Site A + B + C)
         │
         ├─→ trg_Lop_Insert
         │   ├─→ IF Khoa = 'Công nghệ thông tin' → INSERT vào SiteA.dbo.Lop
         │   ├─→ IF Khoa = 'Kinh tế' → INSERT vào SiteB.dbo.Lop
         │   └─→ IF Khoa = 'Cơ khí' → INSERT vào SiteC.dbo.Lop
         │
         ├─→ trg_Lop_Update
         │   ├─→ UPDATE SiteA.dbo.Lop (nếu có)
         │   ├─→ UPDATE SiteB.dbo.Lop (nếu có)
         │   └─→ UPDATE SiteC.dbo.Lop (nếu có)
         │
         └─→ trg_Lop_Delete
             ├─→ DELETE từ SiteA.dbo.Lop
             ├─→ DELETE từ SiteB.dbo.Lop
             └─→ DELETE từ SiteC.dbo.Lop


    VIEW: vw_SinhVien_Global (UNION ALL từ Site A + B + C)
         │
         ├─→ trg_SinhVien_Insert
         │   ├─→ Kiểm tra MaLop thuộc site nào
         │   └─→ INSERT vào site tương ứng
         │
         ├─→ trg_SinhVien_Update
         │   ├─→ UPDATE SiteA.dbo.SinhVien (nếu có)
         │   ├─→ UPDATE SiteB.dbo.SinhVien (nếu có)
         │   └─→ UPDATE SiteC.dbo.SinhVien (nếu có)
         │
         └─→ trg_SinhVien_Delete
             ├─→ DELETE từ SiteA.dbo.SinhVien
             ├─→ DELETE từ SiteB.dbo.SinhVien
             └─→ DELETE từ SiteC.dbo.SinhVien
```

## 5. Ví dụ truy vấn phân tán

### Truy vấn 1: Khoa của một sinh viên

```sql
SELECT l.Khoa
FROM vw_SinhVien_Global s
JOIN vw_Lop_Global l ON s.MaLop = l.MaLop
WHERE s.MaSV = 'SV001'
```

```
┌─────────────┐
│ Site A      │  ← Tìm SV001 trong SiteA
│ SinhVien    │
└──────┬──────┘
       │ JOIN với
       ↓
┌─────────────┐
│ Site A      │  ← Lấy thông tin Khoa từ Lop
│ Lop         │
└─────────────┘
```

### Truy vấn 2: Điểm của sinh viên

```sql
SELECT MaMon, Diem1, Diem2, Diem3
FROM vw_DangKy_Global
WHERE MaSV = 'SV001'
```

```
┌─────────────┐
│ Site A      │  ← Tìm tất cả DangKy của SV001
│ DangKy      │
└─────────────┘
```

### Truy vấn 3: Điểm trung bình cao nhất mỗi khoa

```sql
WITH DiemTB AS (
    SELECT s.MaSV, s.HoTen, l.Khoa,
           AVG((ISNULL(d.Diem1,0) + ISNULL(d.Diem2,0) + ISNULL(d.Diem3,0)) / 3.0) AS DiemTrungBinh
    FROM vw_SinhVien_Global s
    JOIN vw_Lop_Global l ON s.MaLop = l.MaLop
    JOIN vw_DangKy_Global d ON s.MaSV = d.MaSV
    GROUP BY s.MaSV, s.HoTen, l.Khoa
)
SELECT Khoa, MaSV, HoTen, DiemTrungBinh
FROM DiemTB t
WHERE DiemTrungBinh = (SELECT MAX(DiemTrungBinh) FROM DiemTB WHERE Khoa = t.Khoa)
```

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│ Site A      │     │ Site B      │     │ Site C      │
│ SinhVien +  │     │ SinhVien +  │     │ SinhVien +  │
│ Lop +       │     │ Lop +       │     │ Lop +       │
│ DangKy      │     │ DangKy      │     │ DangKy      │
└──────┬──────┘     └──────┬──────┘     └──────┬──────┘
       │                   │                   │
       └───────────────────┴───────────────────┘
                           │
                    UNION ALL & Tính toán
                           ↓
                    Kết quả cuối cùng
```

## 6. Tính trong suốt (Transparency)

```
┌─────────────────────────────────────────────────────────────┐
│              User không biết dữ liệu ở đâu                  │
└─────────────────────────────────────────────────────────────┘

    User thấy:                      Thực tế xảy ra:

    SELECT *                        SELECT *
    FROM vw_Lop_Global      →       FROM SiteA.dbo.Lop
                                    UNION ALL
                                    SELECT * FROM SiteB.dbo.Lop
                                    UNION ALL
                                    SELECT * FROM SiteC.dbo.Lop

    INSERT INTO                     Trigger kiểm tra Khoa
    vw_Lop_Global           →       → INSERT vào Site tương ứng
    VALUES (...)                    (SiteA/B/C)

    UPDATE vw_SinhVien              Trigger cập nhật
    SET ...                 →       tất cả các site
    WHERE MaSV = 'SV001'            (chỉ site có dữ liệu mới thực thi)
```

## 7. Lợi ích kiến trúc

```
┌──────────────────┐     ┌──────────────────┐     ┌──────────────────┐
│  Tính trong suốt │     │   Phân tải       │     │  Dễ bảo trì      │
│                  │     │                  │     │                  │
│  User không cần  │     │  Mỗi site xử lý  │     │  Thay đổi phân   │
│  biết vị trí     │     │  một khoa riêng  │     │  mảnh không ảnh  │
│  dữ liệu         │     │  biệt            │     │  hưởng user      │
└──────────────────┘     └──────────────────┘     └──────────────────┘
```

## 8. Quy tắc phân mảnh

| Bảng | Tiêu chí phân mảnh | Site A | Site B | Site C |
|------|-------------------|--------|--------|--------|
| **Lop** | Theo Khoa | Công nghệ thông tin | Kinh tế | Cơ khí |
| **SinhVien** | Theo Lop (dựa vào Khoa của Lop) | Sinh viên lớp CNTT | Sinh viên lớp KT | Sinh viên lớp CK |
| **DangKy** | Theo SinhVien (dựa vào site của SV) | Đăng ký của SV CNTT | Đăng ký của SV KT | Đăng ký của SV CK |
