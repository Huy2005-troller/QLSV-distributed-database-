-- =====================================================
-- ĐỒ ÁN MÔN HỌC 04: CƠ SỞ DỮ LIỆU PHÂN TÁN
-- Hệ thống quản lý lớp học, sinh viên và điểm thi
-- Mô hình: Toàn cục duy nhất với phân mảnh ngang
-- =====================================================

USE master;
GO

-- Xóa các database cũ nếu tồn tại
IF EXISTS (SELECT * FROM sys.databases WHERE name = 'StudentManagementGlobal')
    DROP DATABASE StudentManagementGlobal;
IF EXISTS (SELECT * FROM sys.databases WHERE name = 'SiteA')
    DROP DATABASE SiteA;
IF EXISTS (SELECT * FROM sys.databases WHERE name = 'SiteB')
    DROP DATABASE SiteB;
IF EXISTS (SELECT * FROM sys.databases WHERE name = 'SiteC')
    DROP DATABASE SiteC;
GO

-- =====================================================
-- TẠO CÁC DATABASE (MÔ PHỎNG CÁC SITE PHÂN TÁN)
-- =====================================================

CREATE DATABASE SiteA;
GO
CREATE DATABASE SiteB;
GO
CREATE DATABASE SiteC;
GO
CREATE DATABASE StudentManagementGlobal;
GO

-- =====================================================
-- SITE A: Chứa dữ liệu lớp học và sinh viên nhóm 1
-- =====================================================
USE SiteA;
GO

CREATE TABLE Lop (
    MaLop VARCHAR(10) PRIMARY KEY,
    TenLop NVARCHAR(50) NOT NULL,
    Khoa NVARCHAR(50) NOT NULL
);

CREATE TABLE SinhVien (
    MaSV VARCHAR(10) PRIMARY KEY,
    HoTen NVARCHAR(50) NOT NULL,
    Phai NVARCHAR(10),
    NgaySinh DATE,
    MaLop VARCHAR(10),
    HocBong DECIMAL(18,2),
    FOREIGN KEY (MaLop) REFERENCES Lop(MaLop)
);

CREATE TABLE DangKy (
    MaSV VARCHAR(10),
    MaMon VARCHAR(10),
    Diem1 DECIMAL(4,2),
    Diem2 DECIMAL(4,2),
    Diem3 DECIMAL(4,2),
    PRIMARY KEY (MaSV, MaMon),
    FOREIGN KEY (MaSV) REFERENCES SinhVien(MaSV)
);

-- Dữ liệu mẫu Site A
INSERT INTO Lop VALUES 
('CNTT01', N'Công nghệ thông tin 01', N'Công nghệ thông tin'),
('CNTT02', N'Công nghệ thông tin 02', N'Công nghệ thông tin');

INSERT INTO SinhVien VALUES 
('SV001', N'Nguyễn Văn A', N'Nam', '2003-01-15', 'CNTT01', 4000000),
('SV002', N'Trần Thị B', N'Nữ', '2003-03-20', 'CNTT01', 3500000),
('SV003', N'Lê Văn C', N'Nam', '2003-05-10', 'CNTT02', 4000000);

INSERT INTO DangKy VALUES 
('SV001', 'MON01', 8.5, 9.0, 8.0),
('SV001', 'MON02', 7.5, 8.0, 8.5),
('SV002', 'MON01', 9.0, 9.5, 9.0),
('SV002', 'MON02', 8.0, 8.5, 8.0),
('SV003', 'MON01', 7.0, 7.5, 7.0),
('SV003', 'MON03', 8.5, 8.0, 8.5);

-- =====================================================
-- SITE B: Chứa dữ liệu lớp học và sinh viên nhóm 2
-- =====================================================
USE SiteB;
GO

CREATE TABLE Lop (
    MaLop VARCHAR(10) PRIMARY KEY,
    TenLop NVARCHAR(50) NOT NULL,
    Khoa NVARCHAR(50) NOT NULL
);

CREATE TABLE SinhVien (
    MaSV VARCHAR(10) PRIMARY KEY,
    HoTen NVARCHAR(50) NOT NULL,
    Phai NVARCHAR(10),
    NgaySinh DATE,
    MaLop VARCHAR(10),
    HocBong DECIMAL(18,2),
    FOREIGN KEY (MaLop) REFERENCES Lop(MaLop)
);

CREATE TABLE DangKy (
    MaSV VARCHAR(10),
    MaMon VARCHAR(10),
    Diem1 DECIMAL(4,2),
    Diem2 DECIMAL(4,2),
    Diem3 DECIMAL(4,2),
    PRIMARY KEY (MaSV, MaMon),
    FOREIGN KEY (MaSV) REFERENCES SinhVien(MaSV)
);

-- Dữ liệu mẫu Site B
INSERT INTO Lop VALUES 
('KT01', N'Kinh tế 01', N'Kinh tế'),
('KT02', N'Kinh tế 02', N'Kinh tế');

INSERT INTO SinhVien VALUES 
('SV004', N'Phạm Văn D', N'Nam', '2003-02-25', 'KT01', 3000000),
('SV005', N'Hoàng Thị E', N'Nữ', '2003-04-18', 'KT01', 4500000),
('SV006', N'Vũ Văn F', N'Nam', '2003-06-30', 'KT02', 3500000);

INSERT INTO DangKy VALUES 
('SV004', 'MON03', 6.5, 7.0, 7.5),
('SV005', 'MON03', 9.5, 9.0, 9.5),
('SV005', 'MON04', 8.5, 9.0, 8.5),
('SV006', 'MON04', 7.5, 7.0, 7.5),
('SV006', 'MON05', 8.0, 8.5, 8.0);

-- =====================================================
-- SITE C: Chứa dữ liệu lớp học và sinh viên nhóm 3
-- =====================================================
USE SiteC;
GO

CREATE TABLE Lop (
    MaLop VARCHAR(10) PRIMARY KEY,
    TenLop NVARCHAR(50) NOT NULL,
    Khoa NVARCHAR(50) NOT NULL
);

CREATE TABLE SinhVien (
    MaSV VARCHAR(10) PRIMARY KEY,
    HoTen NVARCHAR(50) NOT NULL,
    Phai NVARCHAR(10),
    NgaySinh DATE,
    MaLop VARCHAR(10),
    HocBong DECIMAL(18,2),
    FOREIGN KEY (MaLop) REFERENCES Lop(MaLop)
);

CREATE TABLE DangKy (
    MaSV VARCHAR(10),
    MaMon VARCHAR(10),
    Diem1 DECIMAL(4,2),
    Diem2 DECIMAL(4,2),
    Diem3 DECIMAL(4,2),
    PRIMARY KEY (MaSV, MaMon),
    FOREIGN KEY (MaSV) REFERENCES SinhVien(MaSV)
);

-- Dữ liệu mẫu Site C
INSERT INTO Lop VALUES 
('CK01', N'Cơ khí 01', N'Cơ khí'),
('CK02', N'Cơ khí 02', N'Cơ khí');

INSERT INTO SinhVien VALUES 
('SV007', N'Đặng Văn G', N'Nam', '2003-07-12', 'CK01', 2500000),
('SV008', N'Bùi Thị H', N'Nữ', '2003-08-22', 'CK01', 3000000),
('SV009', N'Mai Văn I', N'Nam', '2003-09-05', 'CK02', 2500000);

INSERT INTO DangKy VALUES 
('SV007', 'MON05', 8.0, 8.5, 8.0),
('SV007', 'MON06', 7.5, 8.0, 7.5),
('SV008', 'MON05', 9.0, 9.5, 9.0),
('SV008', 'MON06', 8.5, 9.0, 8.5),
('SV009', 'MON06', 6.5, 7.0, 6.5);

-- =====================================================
-- DATABASE TOÀN CỤC: Tạo các VIEW và TRIGGER
-- =====================================================
USE StudentManagementGlobal;
GO

-- View Lop toàn cục
CREATE VIEW vw_Lop_Global AS
SELECT * FROM SiteA.dbo.Lop
UNION ALL
SELECT * FROM SiteB.dbo.Lop
UNION ALL
SELECT * FROM SiteC.dbo.Lop;
GO

-- View SinhVien toàn cục
CREATE VIEW vw_SinhVien_Global AS
SELECT * FROM SiteA.dbo.SinhVien
UNION ALL
SELECT * FROM SiteB.dbo.SinhVien
UNION ALL
SELECT * FROM SiteC.dbo.SinhVien;
GO

-- View DangKy toàn cục
CREATE VIEW vw_DangKy_Global AS
SELECT * FROM SiteA.dbo.DangKy
UNION ALL
SELECT * FROM SiteB.dbo.DangKy
UNION ALL
SELECT * FROM SiteC.dbo.DangKy;
GO

-- =====================================================
-- TRIGGERS INSTEAD OF cho Lop
-- =====================================================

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
GO

CREATE TRIGGER trg_Lop_Update ON vw_Lop_Global
INSTEAD OF UPDATE
AS
BEGIN
    -- Kiểm tra xem có thay đổi Khoa không
    -- Nếu có thay đổi Khoa, cần chuyển dữ liệu từ site cũ sang site mới
    
    DECLARE @NeedMove TABLE (MaLop VARCHAR(10), TenLop NVARCHAR(50), KhoaCu NVARCHAR(50), KhoaMoi NVARCHAR(50));
    
    INSERT INTO @NeedMove
    SELECT i.MaLop, i.TenLop, d.Khoa AS KhoaCu, i.Khoa AS KhoaMoi
    FROM inserted i
    INNER JOIN deleted d ON i.MaLop = d.MaLop
    WHERE i.Khoa <> d.Khoa;
    
    -- Nếu có thay đổi Khoa, cần chuyển cả Lop, SinhVien và DangKy
    IF EXISTS (SELECT 1 FROM @NeedMove)
    BEGIN
        -- Bước 1: Lưu tạm dữ liệu SinhVien và DangKy cần chuyển
        DECLARE @TempSinhVien TABLE (MaSV VARCHAR(10), HoTen NVARCHAR(50), Phai NVARCHAR(10), NgaySinh DATE, MaLop VARCHAR(10), HocBong DECIMAL(18,2));
        DECLARE @TempDangKy TABLE (MaSV VARCHAR(10), MaMon VARCHAR(10), Diem1 DECIMAL(4,2), Diem2 DECIMAL(4,2), Diem3 DECIMAL(4,2));
        
        -- Lấy SinhVien từ các site cũ
        INSERT INTO @TempSinhVien
        SELECT sv.* FROM SiteA.dbo.SinhVien sv WHERE sv.MaLop IN (SELECT MaLop FROM @NeedMove WHERE KhoaCu = N'Công nghệ thông tin')
        UNION ALL
        SELECT sv.* FROM SiteB.dbo.SinhVien sv WHERE sv.MaLop IN (SELECT MaLop FROM @NeedMove WHERE KhoaCu = N'Kinh tế')
        UNION ALL
        SELECT sv.* FROM SiteC.dbo.SinhVien sv WHERE sv.MaLop IN (SELECT MaLop FROM @NeedMove WHERE KhoaCu = N'Cơ khí');
        
        -- Lấy DangKy của các SinhVien đó
        INSERT INTO @TempDangKy
        SELECT dk.* FROM SiteA.dbo.DangKy dk WHERE dk.MaSV IN (SELECT MaSV FROM @TempSinhVien)
        UNION ALL
        SELECT dk.* FROM SiteB.dbo.DangKy dk WHERE dk.MaSV IN (SELECT MaSV FROM @TempSinhVien)
        UNION ALL
        SELECT dk.* FROM SiteC.dbo.DangKy dk WHERE dk.MaSV IN (SELECT MaSV FROM @TempSinhVien);
        
        -- Bước 2: Xóa dữ liệu cũ (DangKy -> SinhVien -> Lop)
        DELETE FROM SiteA.dbo.DangKy WHERE MaSV IN (SELECT MaSV FROM @TempSinhVien);
        DELETE FROM SiteB.dbo.DangKy WHERE MaSV IN (SELECT MaSV FROM @TempSinhVien);
        DELETE FROM SiteC.dbo.DangKy WHERE MaSV IN (SELECT MaSV FROM @TempSinhVien);
        
        DELETE FROM SiteA.dbo.SinhVien WHERE MaLop IN (SELECT MaLop FROM @NeedMove WHERE KhoaCu = N'Công nghệ thông tin');
        DELETE FROM SiteB.dbo.SinhVien WHERE MaLop IN (SELECT MaLop FROM @NeedMove WHERE KhoaCu = N'Kinh tế');
        DELETE FROM SiteC.dbo.SinhVien WHERE MaLop IN (SELECT MaLop FROM @NeedMove WHERE KhoaCu = N'Cơ khí');
        
        DELETE FROM SiteA.dbo.Lop WHERE MaLop IN (SELECT MaLop FROM @NeedMove WHERE KhoaCu = N'Công nghệ thông tin');
        DELETE FROM SiteB.dbo.Lop WHERE MaLop IN (SELECT MaLop FROM @NeedMove WHERE KhoaCu = N'Kinh tế');
        DELETE FROM SiteC.dbo.Lop WHERE MaLop IN (SELECT MaLop FROM @NeedMove WHERE KhoaCu = N'Cơ khí');
        
        -- Bước 3: Thêm vào site mới (Lop -> SinhVien -> DangKy)
        -- Thêm Lop
        INSERT INTO SiteA.dbo.Lop (MaLop, TenLop, Khoa)
        SELECT MaLop, TenLop, KhoaMoi FROM @NeedMove WHERE KhoaMoi = N'Công nghệ thông tin';
        
        INSERT INTO SiteB.dbo.Lop (MaLop, TenLop, Khoa)
        SELECT MaLop, TenLop, KhoaMoi FROM @NeedMove WHERE KhoaMoi = N'Kinh tế';
        
        INSERT INTO SiteC.dbo.Lop (MaLop, TenLop, Khoa)
        SELECT MaLop, TenLop, KhoaMoi FROM @NeedMove WHERE KhoaMoi = N'Cơ khí';
        
        -- Thêm SinhVien
        INSERT INTO SiteA.dbo.SinhVien SELECT * FROM @TempSinhVien WHERE MaLop IN (SELECT MaLop FROM @NeedMove WHERE KhoaMoi = N'Công nghệ thông tin');
        INSERT INTO SiteB.dbo.SinhVien SELECT * FROM @TempSinhVien WHERE MaLop IN (SELECT MaLop FROM @NeedMove WHERE KhoaMoi = N'Kinh tế');
        INSERT INTO SiteC.dbo.SinhVien SELECT * FROM @TempSinhVien WHERE MaLop IN (SELECT MaLop FROM @NeedMove WHERE KhoaMoi = N'Cơ khí');
        
        -- Thêm DangKy
        INSERT INTO SiteA.dbo.DangKy SELECT * FROM @TempDangKy WHERE MaSV IN (SELECT MaSV FROM @TempSinhVien WHERE MaLop IN (SELECT MaLop FROM @NeedMove WHERE KhoaMoi = N'Công nghệ thông tin'));
        INSERT INTO SiteB.dbo.DangKy SELECT * FROM @TempDangKy WHERE MaSV IN (SELECT MaSV FROM @TempSinhVien WHERE MaLop IN (SELECT MaLop FROM @NeedMove WHERE KhoaMoi = N'Kinh tế'));
        INSERT INTO SiteC.dbo.DangKy SELECT * FROM @TempDangKy WHERE MaSV IN (SELECT MaSV FROM @TempSinhVien WHERE MaLop IN (SELECT MaLop FROM @NeedMove WHERE KhoaMoi = N'Cơ khí'));
    END
    
    -- Xử lý các bản ghi KHÔNG thay đổi Khoa (chỉ update thông thường)
    UPDATE SiteA.dbo.Lop 
    SET TenLop = i.TenLop, Khoa = i.Khoa
    FROM inserted i 
    INNER JOIN deleted d ON i.MaLop = d.MaLop
    WHERE SiteA.dbo.Lop.MaLop = i.MaLop AND i.Khoa = d.Khoa;
    
    UPDATE SiteB.dbo.Lop 
    SET TenLop = i.TenLop, Khoa = i.Khoa
    FROM inserted i 
    INNER JOIN deleted d ON i.MaLop = d.MaLop
    WHERE SiteB.dbo.Lop.MaLop = i.MaLop AND i.Khoa = d.Khoa;
    
    UPDATE SiteC.dbo.Lop 
    SET TenLop = i.TenLop, Khoa = i.Khoa
    FROM inserted i 
    INNER JOIN deleted d ON i.MaLop = d.MaLop
    WHERE SiteC.dbo.Lop.MaLop = i.MaLop AND i.Khoa = d.Khoa;
END;
GO

CREATE TRIGGER trg_Lop_Delete ON vw_Lop_Global
INSTEAD OF DELETE
AS
BEGIN
    -- Xóa cascade: DangKy -> SinhVien -> Lop
    -- Lấy danh sách MaSV cần xóa
    DECLARE @MaSVToDelete TABLE (MaSV VARCHAR(10));
    
    INSERT INTO @MaSVToDelete
    SELECT DISTINCT sv.MaSV 
    FROM deleted d
    LEFT JOIN SiteA.dbo.SinhVien sv ON d.MaLop = sv.MaLop
    UNION
    SELECT DISTINCT sv.MaSV 
    FROM deleted d
    LEFT JOIN SiteB.dbo.SinhVien sv ON d.MaLop = sv.MaLop
    UNION
    SELECT DISTINCT sv.MaSV 
    FROM deleted d
    LEFT JOIN SiteC.dbo.SinhVien sv ON d.MaLop = sv.MaLop;
    
    -- Xóa DangKy của các sinh viên thuộc lớp bị xóa
    DELETE FROM SiteA.dbo.DangKy WHERE MaSV IN (SELECT MaSV FROM @MaSVToDelete);
    DELETE FROM SiteB.dbo.DangKy WHERE MaSV IN (SELECT MaSV FROM @MaSVToDelete);
    DELETE FROM SiteC.dbo.DangKy WHERE MaSV IN (SELECT MaSV FROM @MaSVToDelete);
    
    -- Xóa SinhVien thuộc lớp bị xóa
    DELETE FROM SiteA.dbo.SinhVien 
    WHERE EXISTS (SELECT 1 FROM deleted d WHERE SiteA.dbo.SinhVien.MaLop = d.MaLop);
    
    DELETE FROM SiteB.dbo.SinhVien 
    WHERE EXISTS (SELECT 1 FROM deleted d WHERE SiteB.dbo.SinhVien.MaLop = d.MaLop);
    
    DELETE FROM SiteC.dbo.SinhVien 
    WHERE EXISTS (SELECT 1 FROM deleted d WHERE SiteC.dbo.SinhVien.MaLop = d.MaLop);
    
    -- Xóa Lop
    DELETE FROM SiteA.dbo.Lop 
    WHERE EXISTS (SELECT 1 FROM deleted d WHERE SiteA.dbo.Lop.MaLop = d.MaLop);
    
    DELETE FROM SiteB.dbo.Lop 
    WHERE EXISTS (SELECT 1 FROM deleted d WHERE SiteB.dbo.Lop.MaLop = d.MaLop);
    
    DELETE FROM SiteC.dbo.Lop 
    WHERE EXISTS (SELECT 1 FROM deleted d WHERE SiteC.dbo.Lop.MaLop = d.MaLop);
END;
GO

-- =====================================================
-- TRIGGERS INSTEAD OF cho SinhVien
-- =====================================================

CREATE TRIGGER trg_SinhVien_Insert ON vw_SinhVien_Global
INSTEAD OF INSERT
AS
BEGIN
    -- Phân mảnh dựa vào site của lớp
    INSERT INTO SiteA.dbo.SinhVien 
    SELECT i.* FROM inserted i
    WHERE EXISTS (SELECT 1 FROM SiteA.dbo.Lop WHERE MaLop = i.MaLop);
    
    INSERT INTO SiteB.dbo.SinhVien 
    SELECT i.* FROM inserted i
    WHERE EXISTS (SELECT 1 FROM SiteB.dbo.Lop WHERE MaLop = i.MaLop);
    
    INSERT INTO SiteC.dbo.SinhVien 
    SELECT i.* FROM inserted i
    WHERE EXISTS (SELECT 1 FROM SiteC.dbo.Lop WHERE MaLop = i.MaLop);
END;
GO

CREATE TRIGGER trg_SinhVien_Update ON vw_SinhVien_Global
INSTEAD OF UPDATE
AS
BEGIN
    UPDATE SiteA.dbo.SinhVien 
    SET HoTen = i.HoTen, Phai = i.Phai, NgaySinh = i.NgaySinh, 
        MaLop = i.MaLop, HocBong = i.HocBong
    FROM inserted i 
    WHERE SiteA.dbo.SinhVien.MaSV = i.MaSV;
    
    UPDATE SiteB.dbo.SinhVien 
    SET HoTen = i.HoTen, Phai = i.Phai, NgaySinh = i.NgaySinh, 
        MaLop = i.MaLop, HocBong = i.HocBong
    FROM inserted i 
    WHERE SiteB.dbo.SinhVien.MaSV = i.MaSV;
    
    UPDATE SiteC.dbo.SinhVien 
    SET HoTen = i.HoTen, Phai = i.Phai, NgaySinh = i.NgaySinh, 
        MaLop = i.MaLop, HocBong = i.HocBong
    FROM inserted i 
    WHERE SiteC.dbo.SinhVien.MaSV = i.MaSV;
END;
GO

CREATE TRIGGER trg_SinhVien_Delete ON vw_SinhVien_Global
INSTEAD OF DELETE
AS
BEGIN
    DELETE FROM SiteA.dbo.SinhVien 
    WHERE EXISTS (SELECT 1 FROM deleted d WHERE SiteA.dbo.SinhVien.MaSV = d.MaSV);
    
    DELETE FROM SiteB.dbo.SinhVien 
    WHERE EXISTS (SELECT 1 FROM deleted d WHERE SiteB.dbo.SinhVien.MaSV = d.MaSV);
    
    DELETE FROM SiteC.dbo.SinhVien 
    WHERE EXISTS (SELECT 1 FROM deleted d WHERE SiteC.dbo.SinhVien.MaSV = d.MaSV);
END;
GO

-- =====================================================
-- TRIGGERS INSTEAD OF cho DangKy
-- =====================================================

CREATE TRIGGER trg_DangKy_Insert ON vw_DangKy_Global
INSTEAD OF INSERT
AS
BEGIN
    -- Phân mảnh dựa vào site của SinhVien
    INSERT INTO SiteA.dbo.DangKy 
    SELECT i.* FROM inserted i
    WHERE EXISTS (SELECT 1 FROM SiteA.dbo.SinhVien WHERE MaSV = i.MaSV);
    
    INSERT INTO SiteB.dbo.DangKy 
    SELECT i.* FROM inserted i
    WHERE EXISTS (SELECT 1 FROM SiteB.dbo.SinhVien WHERE MaSV = i.MaSV);
    
    INSERT INTO SiteC.dbo.DangKy 
    SELECT i.* FROM inserted i
    WHERE EXISTS (SELECT 1 FROM SiteC.dbo.SinhVien WHERE MaSV = i.MaSV);
END;
GO

CREATE TRIGGER trg_DangKy_Update ON vw_DangKy_Global
INSTEAD OF UPDATE
AS
BEGIN
    UPDATE SiteA.dbo.DangKy 
    SET Diem1 = i.Diem1, Diem2 = i.Diem2, Diem3 = i.Diem3
    FROM inserted i 
    WHERE SiteA.dbo.DangKy.MaSV = i.MaSV AND SiteA.dbo.DangKy.MaMon = i.MaMon;
    
    UPDATE SiteB.dbo.DangKy 
    SET Diem1 = i.Diem1, Diem2 = i.Diem2, Diem3 = i.Diem3
    FROM inserted i 
    WHERE SiteB.dbo.DangKy.MaSV = i.MaSV AND SiteB.dbo.DangKy.MaMon = i.MaMon;
    
    UPDATE SiteC.dbo.DangKy 
    SET Diem1 = i.Diem1, Diem2 = i.Diem3, Diem3 = i.Diem3
    FROM inserted i 
    WHERE SiteC.dbo.DangKy.MaSV = i.MaSV AND SiteC.dbo.DangKy.MaMon = i.MaMon;
END;
GO

CREATE TRIGGER trg_DangKy_Delete ON vw_DangKy_Global
INSTEAD OF DELETE
AS
BEGIN
    DELETE FROM SiteA.dbo.DangKy 
    WHERE EXISTS (SELECT 1 FROM deleted d WHERE SiteA.dbo.DangKy.MaSV = d.MaSV AND SiteA.dbo.DangKy.MaMon = d.MaMon);
    
    DELETE FROM SiteB.dbo.DangKy 
    WHERE EXISTS (SELECT 1 FROM deleted d WHERE SiteB.dbo.DangKy.MaSV = d.MaSV AND SiteB.dbo.DangKy.MaMon = d.MaMon);
    
    DELETE FROM SiteC.dbo.DangKy 
    WHERE EXISTS (SELECT 1 FROM deleted d WHERE SiteC.dbo.DangKy.MaSV = d.MaSV AND SiteC.dbo.DangKy.MaMon = d.MaMon);
END;
GO

PRINT N'✓ Hoàn thành tạo database phân tán cho hệ thống quản lý sinh viên';
PRINT N'✓ Database toàn cục: StudentManagementGlobal';
PRINT N'✓ Các site: SiteA, SiteB, SiteC';
PRINT N'✓ Đã tạo views và triggers INSTEAD OF';
