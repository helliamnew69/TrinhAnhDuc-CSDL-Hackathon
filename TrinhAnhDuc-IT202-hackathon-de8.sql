-- ============================================================
--  KIỂM TRA HACKATHON - NHẬP MÔN CSDL MYSQL - Đề 008
--  Thời gian: 120 phút
--  Công nghệ: MySQL
-- ============================================================

-- ============================================================
-- PHẦN 1: TẠO CSDL VÀ CÁC BẢNG
-- ============================================================

-- Tạo và chọn CSDL làm việc
CREATE DATABASE IF NOT EXISTS hackathon_008
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE hackathon_008;

-- ------------------------------------------------------------
-- 1.1 Tạo bảng Guests (Khách hàng)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS Guests (
    guest_id   VARCHAR(5)   NOT NULL,
    full_name  VARCHAR(100) NOT NULL,
    email      VARCHAR(100) NOT NULL,
    phone      VARCHAR(15)  NOT NULL,
    CONSTRAINT pk_guests      PRIMARY KEY (guest_id),
    CONSTRAINT uq_guests_email UNIQUE (email),
    CONSTRAINT uq_guests_phone UNIQUE (phone)
);

-- ------------------------------------------------------------
-- 1.2 Tạo bảng RoomTypes (Loại phòng)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS RoomTypes (
    type_id   VARCHAR(5)   NOT NULL,
    type_name VARCHAR(100) NOT NULL,
    CONSTRAINT pk_roomtypes           PRIMARY KEY (type_id),
    CONSTRAINT uq_roomtypes_type_name UNIQUE (type_name)
);

-- ------------------------------------------------------------
-- 1.3 Tạo bảng Rooms (Phòng)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS Rooms (
    room_id         VARCHAR(5)     NOT NULL,
    room_name       VARCHAR(100)   NOT NULL,
    type_id         VARCHAR(5)     NOT NULL,
    price_per_night DECIMAL(10, 2) NOT NULL COMMENT 'Giá mỗi đêm (VNĐ)',
    capacity        INT            NOT NULL COMMENT 'Sức chứa (số người)',
    CONSTRAINT pk_rooms           PRIMARY KEY (room_id),
    CONSTRAINT uq_rooms_room_name UNIQUE (room_name),
    CONSTRAINT fk_rooms_type_id   FOREIGN KEY (type_id)
        REFERENCES RoomTypes (type_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- ------------------------------------------------------------
-- 1.4 Tạo bảng Reservations (Đặt phòng)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS Reservations (
    reservation_id INT          NOT NULL AUTO_INCREMENT,
    guest_id       VARCHAR(5)   NOT NULL,
    room_id        VARCHAR(5)   NOT NULL,
    status         VARCHAR(20)  NOT NULL COMMENT 'Booked | Checked-in | Cancelled',
    check_in_date  DATE         NOT NULL,
    CONSTRAINT pk_reservations       PRIMARY KEY (reservation_id),
    CONSTRAINT fk_reservations_guest FOREIGN KEY (guest_id)
        REFERENCES Guests (guest_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_reservations_room  FOREIGN KEY (room_id)
        REFERENCES Rooms (room_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_status CHECK (status IN ('Booked', 'Checked-in', 'Cancelled'))
);

-- ============================================================
-- PHẦN 1 (tiếp): THÊM DỮ LIỆU VÀO 4 BẢNG
-- ============================================================

-- ------------------------------------------------------------
-- 1.5 Chèn dữ liệu bảng Guests
-- ------------------------------------------------------------
INSERT INTO Guests (guest_id, full_name, email, phone) VALUES
    ('G01', 'Lê Văn Tám',    'tam.lv@gmail.com',   '0901111111'),
    ('G02', 'Bùi Thị Lan',   'lan.bt@gmail.com',   '0902222222'),
    ('G03', 'Đỗ Hữu Trọng',  'trong.dh@gmail.com', '0903333333'),
    ('G04', 'Lý Thanh Hà',   'ha.lt@gmail.com',    '0904444444'),
    ('G05', 'Trương Vĩnh Ký','ky.tv@gmail.com',    '0905555555');

-- ------------------------------------------------------------
-- 1.6 Chèn dữ liệu bảng RoomTypes
-- ------------------------------------------------------------
INSERT INTO RoomTypes (type_id, type_name) VALUES
    ('T01', 'Standard'),
    ('T02', 'Superior'),
    ('T03', 'Deluxe'),
    ('T04', 'Suite');

-- ------------------------------------------------------------
-- 1.7 Chèn dữ liệu bảng Rooms
-- ------------------------------------------------------------
INSERT INTO Rooms (room_id, room_name, type_id, price_per_night, capacity) VALUES
    ('R01', 'Phòng 101', 'T01',  500000.00, 2),
    ('R02', 'Phòng 102', 'T01',  500000.00, 2),
    ('R03', 'Phòng 201', 'T02',  800000.00, 2),
    ('R04', 'Phòng 301', 'T03', 1200000.00, 3),
    ('R05', 'Phòng 401', 'T04', 2500000.00, 4);

-- ------------------------------------------------------------
-- 1.8 Chèn dữ liệu bảng Reservations
-- ------------------------------------------------------------
INSERT INTO Reservations (guest_id, room_id, status, check_in_date) VALUES
    ('G01', 'R01', 'Booked',     '2025-10-01'),
    ('G02', 'R03', 'Checked-in', '2025-10-02'),
    ('G01', 'R02', 'Checked-in', '2025-10-03'),
    ('G04', 'R05', 'Cancelled',  '2025-10-04'),
    ('G05', 'R01', 'Booked',     '2025-10-05');

-- ============================================================
-- PHẦN 1 (tiếp): CẬP NHẬT VÀ XÓA DỮ LIỆU
-- ============================================================

-- ------------------------------------------------------------
-- 1.9 Nâng cấp 'Phòng 401': tăng capacity thêm 2,
--     tăng price_per_night lên 5%
-- ------------------------------------------------------------
UPDATE Rooms
SET
    capacity        = capacity + 2,
    price_per_night = price_per_night * 1.05
WHERE room_name = 'Phòng 401';

-- ------------------------------------------------------------
-- 1.10 Cập nhật số điện thoại khách hàng G03
-- ------------------------------------------------------------
UPDATE Guests
SET phone = '0999999999'
WHERE guest_id = 'G03';

-- ------------------------------------------------------------
-- 1.11 Xóa đặt phòng bị 'Cancelled' có check_in_date
--      trước ngày 2025-10-03
-- ------------------------------------------------------------
DELETE FROM Reservations
WHERE status = 'Cancelled'
  AND check_in_date < '2025-10-03';

-- ============================================================
-- PHẦN 2: TRUY VẤN DỮ LIỆU CƠ BẢN
-- ============================================================

-- ------------------------------------------------------------
-- Câu 2.1: Liệt kê phòng có giá từ 800,000 đến 2,000,000
--          và capacity > 2
-- ------------------------------------------------------------
SELECT
    room_id,
    room_name,
    price_per_night
FROM Rooms
WHERE price_per_night BETWEEN 800000 AND 2000000
  AND capacity > 2;

-- ------------------------------------------------------------
-- Câu 2.2: Lấy full_name, email của khách hàng có họ là 'Lê'
-- ------------------------------------------------------------
SELECT
    full_name,
    email
FROM Guests
WHERE full_name LIKE 'Lê %';

-- ------------------------------------------------------------
-- Câu 2.3: Danh sách đặt phòng (reservation_id, guest_id,
--          check_in_date) sắp xếp check_in_date giảm dần
-- ------------------------------------------------------------
SELECT
    reservation_id,
    guest_id,
    check_in_date
FROM Reservations
ORDER BY check_in_date DESC;

-- ------------------------------------------------------------
-- Câu 2.4: 3 phòng có giá đắt nhất
-- ------------------------------------------------------------
SELECT
    room_id,
    room_name,
    price_per_night
FROM Rooms
ORDER BY price_per_night DESC
LIMIT 3;

-- ------------------------------------------------------------
-- Câu 2.5: Phân trang – bỏ qua 2 phòng đầu, lấy 2 phòng tiếp
--          (room_name, capacity)
-- ------------------------------------------------------------
SELECT
    room_name,
    capacity
FROM Rooms
LIMIT 2 OFFSET 2;

-- ============================================================
-- PHẦN 3: TRUY VẤN DỮ LIỆU NÂNG CAO
-- ============================================================

-- ------------------------------------------------------------
-- Câu 3.1: reservation_id, full_name, room_name, check_in_date
--          cho các đơn có status = 'Booked'
-- ------------------------------------------------------------
SELECT
    r.reservation_id,
    g.full_name,
    rm.room_name,
    r.check_in_date
FROM Reservations  r
JOIN Guests        g  ON r.guest_id = g.guest_id
JOIN Rooms         rm ON r.room_id  = rm.room_id
WHERE r.status = 'Booked';

-- ------------------------------------------------------------
-- Câu 3.2: Tất cả loại phòng và tên phòng thuộc loại đó
--          (kể cả loại chưa có phòng – dùng LEFT JOIN)
-- ------------------------------------------------------------
SELECT
    rt.type_id,
    rt.type_name,
    rm.room_name
FROM RoomTypes rt
LEFT JOIN Rooms rm ON rt.type_id = rm.type_id
ORDER BY rt.type_id, rm.room_name;

-- ------------------------------------------------------------
-- Câu 3.3: Tổng số lượt đặt phòng theo từng trạng thái
-- ------------------------------------------------------------
SELECT
    status,
    COUNT(*) AS Total_Reservations
FROM Reservations
GROUP BY status;

-- ------------------------------------------------------------
-- Câu 3.4: Khách hàng đã đặt từ 2 phòng trở lên
-- ------------------------------------------------------------
SELECT
    g.full_name,
    COUNT(r.reservation_id) AS so_luot_dat
FROM Guests       g
JOIN Reservations r ON g.guest_id = r.guest_id
GROUP BY g.guest_id, g.full_name
HAVING COUNT(r.reservation_id) >= 2;

-- ------------------------------------------------------------
-- Câu 3.5: Phòng có giá nhỏ hơn giá trung bình
--          (room_id, room_name, price_per_night)
-- ------------------------------------------------------------
SELECT
    room_id,
    room_name,
    price_per_night
FROM Rooms
WHERE price_per_night < (
    SELECT AVG(price_per_night)
    FROM Rooms
);

-- ------------------------------------------------------------
-- Câu 3.6: full_name và phone của khách đã từng đặt 'Phòng 101'
-- ------------------------------------------------------------
SELECT
    g.full_name,
    g.phone
FROM Guests       g
JOIN Reservations r  ON g.guest_id  = r.guest_id
JOIN Rooms        rm ON r.room_id   = rm.room_id
WHERE rm.room_name = 'Phòng 101';

-- ============================================================
-- END OF FILE
-- ============================================================