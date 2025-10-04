
-----------------------------------------------------------
-- 1️⃣ TẠO CƠ SỞ DỮ LIỆU
-----------------------------------------------------------
IF DB_ID('HeThongThueXeDien') IS NOT NULL
    DROP DATABASE HeThongThueXeDien;
GO

CREATE DATABASE HeThongThueXeDien;
GO

USE HeThongThueXeDien;
GO

-----------------------------------------------------------
-- 2️⃣ TẠO CÁC BẢNG
-----------------------------------------------------------

-- Bảng Khách Hàng
CREATE TABLE KhachHang (
    KhachHangID INT IDENTITY(1,1) PRIMARY KEY,
    HoTen NVARCHAR(100) NOT NULL,
    SoDienThoai VARCHAR(15) UNIQUE NOT NULL,
    Email VARCHAR(100),
    NgayDangKy DATE DEFAULT GETDATE()
);

-- Bảng Điểm thuê xe
CREATE TABLE DiemThue (
    DiemThueID INT IDENTITY(1,1) PRIMARY KEY,
    TenDiem NVARCHAR(100) NOT NULL,
    DiaChi NVARCHAR(255) NOT NULL
);

-- Bảng Xe điện
CREATE TABLE XeDien (
    XeID INT IDENTITY(1,1) PRIMARY KEY,
    BienSo VARCHAR(20) UNIQUE NOT NULL,
    HieuXe NVARCHAR(100),
    TrangThai NVARCHAR(50) CHECK (TrangThai IN ('San sang', 'Dang thue', 'Bao tri')),
    DiemThueID INT,
    FOREIGN KEY (DiemThueID) REFERENCES DiemThue(DiemThueID)
);

-- Bảng Đơn thuê xe
CREATE TABLE DonThue (
    DonThueID INT IDENTITY(1,1) PRIMARY KEY,
    KhachHangID INT,
    XeID INT,
    DiemNhanID INT,
    DiemTraID INT,
    NgayNhan DATETIME,
    NgayTra DATETIME,
    TongTien DECIMAL(18,2),
    FOREIGN KEY (KhachHangID) REFERENCES KhachHang(KhachHangID),
    FOREIGN KEY (XeID) REFERENCES XeDien(XeID),
    FOREIGN KEY (DiemNhanID) REFERENCES DiemThue(DiemThueID),
    FOREIGN KEY (DiemTraID) REFERENCES DiemThue(DiemThueID)
);

-- Bảng Thanh toán
CREATE TABLE ThanhToan (
    ThanhToanID INT IDENTITY(1,1) PRIMARY KEY,
    DonThueID INT,
    NgayThanhToan DATETIME DEFAULT GETDATE(),
    SoTien DECIMAL(18,2),
    PhuongThuc NVARCHAR(50) CHECK (PhuongThuc IN ('Tien mat', 'The', 'Vi dien tu')),
    FOREIGN KEY (DonThueID) REFERENCES DonThue(DonThueID)
);

-----------------------------------------------------------
-- 3️⃣ THÊM DỮ LIỆU MẪU
-----------------------------------------------------------

-- Thêm khách hàng
INSERT INTO KhachHang (HoTen, SoDienThoai, Email)
VALUES 
(N'Nguyễn Văn A', '0905123456', 'a@gmail.com'),
(N'Trần Thị B', '0905345678', 'b@gmail.com'),
(N'Lê Văn C', '0905456789', 'c@gmail.com');

-- Thêm điểm thuê xe
INSERT INTO DiemThue (TenDiem, DiaChi)
VALUES
(N'Trung tâm Ba Đình', N'123 Phan Đình Phùng, Ba Đình'),
(N'Cầu Giấy Station', N'45 Trần Đăng Ninh, Cầu Giấy'),
(N'Hoàn Kiếm Hub', N'89 Lý Thường Kiệt, Hoàn Kiếm');

-- Thêm xe điện
INSERT INTO XeDien (BienSo, HieuXe, TrangThai, DiemThueID)
VALUES
('HN-001', N'VinFast Evo200', 'San sang', 1),
('HN-002', N'Yadea G5', 'San sang', 1),
('HN-003', N'VinFast Klara', 'San sang', 2),
('HN-004', N'YADEA Xmen', 'Bao tri', 3);

-- Thêm đơn thuê xe
INSERT INTO DonThue (KhachHangID, XeID, DiemNhanID, DiemTraID, NgayNhan, NgayTra, TongTien)
VALUES
(1, 1, 1, 2, '2025-10-01 08:00', '2025-10-01 10:00', 150000),
(2, 2, 1, 3, '2025-10-02 09:00', '2025-10-02 12:00', 200000),
(3, 3, 2, 3, '2025-10-03 07:30', '2025-10-03 09:00', 120000);

-- Thêm thanh toán
INSERT INTO ThanhToan (DonThueID, SoTien, PhuongThuc)
VALUES
(1, 150000, N'Vi dien tu'),
(2, 200000, N'The'),
(3, 120000, N'Tien mat');

-----------------------------------------------------------
-- 4️⃣ CÁC CÂU LỆNH SELECT CHỨC NĂNG HỆ THỐNG
-----------------------------------------------------------

-- 4.1: Xem danh sách xe và vị trí hiện tại
PRINT '📍 Danh sách xe và vị trí hiện tại';
SELECT XeID, BienSo, HieuXe, TrangThai, TenDiem AS ViTriHienTai
FROM XeDien X
JOIN DiemThue D ON X.DiemThueID = D.DiemThueID;

-- 4.2: Kiểm tra số lượng xe còn ở từng điểm
PRINT '📊 Số lượng xe sẵn sàng ở mỗi điểm';
SELECT D.TenDiem, COUNT(X.XeID) AS SoLuongXeSanSang
FROM DiemThue D
LEFT JOIN XeDien X ON D.DiemThueID = X.DiemThueID AND X.TrangThai = 'San sang'
GROUP BY D.TenDiem;

-- 4.3: Lịch sử thuê xe của một khách hàng cụ thể (VD: Nguyễn Văn A)
PRINT '📖 Lịch sử thuê xe của khách hàng Nguyễn Văn A';
SELECT KH.HoTen, DT.DonThueID, XE.BienSo, DT.NgayNhan, DT.NgayTra, DT.TongTien
FROM DonThue DT
JOIN KhachHang KH ON DT.KhachHangID = KH.KhachHangID
JOIN XeDien XE ON DT.XeID = XE.XeID
WHERE KH.SoDienThoai = '0905123456';

-- 4.4: Danh sách thanh toán gần đây
PRINT '💳 Danh sách thanh toán';
SELECT TT.ThanhToanID, KH.HoTen, TT.SoTien, TT.PhuongThuc, TT.NgayThanhToan
FROM ThanhToan TT
JOIN DonThue DT ON TT.DonThueID = DT.DonThueID
JOIN KhachHang KH ON DT.KhachHangID = KH.KhachHangID
ORDER BY TT.NgayThanhToan DESC;

-- 4.5: Danh sách xe đang được thuê
PRINT '🚗 Các xe đang được thuê';
SELECT XE.BienSo, KH.HoTen, DT.NgayNhan, DT.NgayTra
FROM DonThue DT
JOIN XeDien XE ON DT.XeID = XE.XeID
JOIN KhachHang KH ON DT.KhachHangID = KH.KhachHangID
WHERE XE.TrangThai = 'Dang thue';
