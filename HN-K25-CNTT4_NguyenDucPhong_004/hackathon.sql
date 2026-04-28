DROP DATABASE hackathon2;
CREATE DATABASE hackathon2;
USE hackathon2;

CREATE TABLE Passengers (
	passenger_id varchar(5) primary key,
    full_name varchar(100) not null,
    phone varchar(15) unique not null,
    card_type varchar(50) not null,
    balance decimal(10,2) not null,
    join_date date not null
);

CREATE TABLE Routes (
	route_id varchar(5) primary key,
    route_name varchar(100) not null,
    start_point varchar(100) not null,
    end_point varchar(100) not null,
    distance decimal(5,2) not null,
    base_fare decimal(10,2) not null
);

CREATE TABLE Buses (
	bus_id varchar(5) primary key,
    plate_number varchar(15) unique not null,
    route_id varchar(5),
    capacity int not null,
    battery_level int check (battery_level between 0 and 100),
	foreign key (route_id) references Routes (route_id)
);

CREATE TABLE Tickets (
	ticket_id int primary key auto_increment,
    passenger_id varchar(5),
    bus_id varchar(5),
    tap_time datetime,
    `status` varchar(20) not null default 'Success',
    foreign key (passenger_id) references Passengers (passenger_id),
	foreign key (bus_id) references Buses (bus_id),
	unique (passenger_id, bus_id)
);

INSERT INTO Passengers(passenger_id, full_name, phone, card_type, balance, join_date) VALUES
('P01', 'Nguyễn Văn Hùng', '0911222333', 'Student', 50000, '2025-01-01'),
('P02', 'Lê Thị Mai', '0988777666', 'Elder', 100000, '2025-02-10'),
('P03', 'Trần Hoàng Long', '0905444333', 'Normal', 20000, '2025-03-05'),
('P04', 'Phạm Thu Thảo', '0977111222', 'Student', 30000, '2025-04-15');

INSERT INTO Routes(route_id, route_name, start_point, end_point, distance, base_fare) VALUES 
('R01', 'Tuyến E01', 'Bến xe Mỹ Đình', 'Công viên Thống Nhất', 15.5, 7000),
('R02', 'Tuyến E02', 'Hào Nam', 'Khu đô thị Ocean Park', 22.0, 9000),
('R03', 'Tuyến E03', 'Sân bay Nội Bài', 'Cầu Giấy', 30.0, 15000);

INSERT INTO Buses(bus_id, plate_number, route_id, capacity, battery_level) VALUES
('B01', '29E-001.01', 'R01', 45, 85),
('B02', '29E-002.15', 'R02', 50, 40),
('B03', '29E-003.09', 'R01', 45, 15);

INSERT INTO Tickets(ticket_id, passenger_id, bus_id, tap_time, status) VALUES
(1, 'P01', 'B01', '2025-11-10 07:15:00', 'Success'),
(2, 'P02', 'B02', '2025-11-10 08:30:00', 'Success'),
(3, 'P03', 'B01', '2025-11-11 17:45:00', 'Failed'),
(4, 'P01', 'B03', '2025-11-12 06:00:00', 'Success');

-- Tuyến 'R02' điều chỉnh giá vé cơ bản (base_fare) tăng thêm 10%.
UPDATE Routes
SET base_fare = base_fare * 1.1
WHERE route_id = 'R02';

SELECT * FROM Routes;

-- Cập nhật card_type của hành khách 'P03' từ 'Normal' lên 'Premium' (giả sử hệ thống mới bổ sung loại này).
UPDATE passengers
SET card_type = 'Premium'
WHERE passenger_id = 'P03';

SELECT * FROM passengers;

-- Xóa tất cả các giao dịch vé có trạng thái 'Failed'.
DELETE FROM Tickets
WHERE status = 'Failed';

SELECT * FROM Tickets;

-- Thêm ràng buộc cho cột battery_level: mức pin phải nằm trong khoảng từ 0 đến 100.
-- Thiết lập giá trị mặc định cho cột status trong bảng Tickets là 'Success'.
-- Thêm cột gender (VARCHAR(10)) vào bảng Passengers sau khi tạo bảng.
ALTER TABLE Passengers
ADD COLUMN gender varchar(10);

-- Liệt kê tất cả các tuyến xe có khoảng cách (distance) lớn hơn 20km.
SELECT * FROM Routes
WHERE distance > '20.0';

-- Lấy thông tin full_name, phone của những hành khách có loại thẻ là 'Student'.
SELECT full_name, phone
FROM Passengers
WHERE card_type = 'Student';

-- Hiển thị danh sách các xe buýt gồm bus_id, plate_number, battery_level, sắp xếp theo mức pin giảm dần.
SELECT bus_id, plate_number, battery_level
FROM Buses
ORDER BY battery_level DESC;

-- Lấy ra 3 giao dịch vé (Tickets) mới nhất (dựa trên tap_time).
SELECT * FROM Tickets
ORDER BY tap_time DESC
LIMIT 3;

-- Hiển thị route_name, base_fare từ bảng Routes, bỏ qua tuyến đầu tiên và lấy 2 tuyến tiếp theo.
SELECT route_name, base_fare
FROM Routes
ORDER BY route_id
LIMIT 2 OFFSET 1;

-- Giảm 50% giá vé cơ bản (base_fare) cho tất cả các tuyến có điểm bắt đầu là 'Hào Nam'.
UPDATE Routes
SET base_fare = base_fare * 0.5
WHERE start_point = 'Hào Nam';

SELECT * FROM Routes;

-- Chuyển đổi toàn bộ start_point và end_point trong bảng Routes thành chữ in hoa.
UPDATE Routes
SET start_point = UPPER(start_point),
    end_point = UPPER(end_point);
    
SELECT * FROM Routes;

-- Xóa các xe buýt có mức pin bằng 0 (nếu có) và xử lý ràng buộc khóa ngoại.
DELETE FROM Buses
WHERE battery_level = 0;

SELECT * FROM Buses;

-- Hiển thị ticket_id, full_name (hành khách), plate_number (xe buýt), route_name của các giao dịch vé thành công.
SELECT t.ticket_id,
       p.full_name,
       b.plate_number,
       r.route_name
FROM Tickets t
JOIN Passengers p ON t.passenger_id = p.passenger_id
JOIN Buses b ON t.bus_id = b.bus_id
JOIN Routes r ON b.route_id = r.route_id
WHERE t.`status` = 'Success';

-- Liệt kê tất cả các tuyến đường (route_name) và số lượng xe buýt hiện đang chạy trên tuyến đó. Hiển thị cả những tuyến chưa có xe nào.
SELECT r.route_name,
	COUNT(b.bus_id) bus_count
FROM Routes r
LEFT JOIN Buses b ON r.route_id = b.route_id
GROUP BY r.route_name;

-- Tính tổng số tiền mà mỗi hành khách đã chi tiêu cho việc đi xe buýt (dựa trên base_fare của tuyến mà xe đó chạy).
SELECT p.full_name,
	SUM(r.base_fare) total_spent
FROM Tickets t
JOIN Passengers p ON t.passenger_id = p.passenger_id
JOIN Buses b ON t.bus_id = b.bus_id
JOIN Routes r ON b.route_id = r.route_id
WHERE t.`status` = 'Success'
GROUP BY p.full_name;

-- Thống kê số lượt đi xe của mỗi hành khách. Chỉ hiển thị những hành khách đã đi từ 2 lượt trở lên.
SELECT p.full_name,
       COUNT(t.ticket_id) AS trip_count
FROM Tickets t
JOIN Passengers p ON t.passenger_id = p.passenger_id
WHERE t.status = 'Success'
GROUP BY p.full_name
HAVING COUNT(t.ticket_id) >= 2;

-- Lấy thông tin các tuyến xe có giá vé cơ bản cao hơn mức giá vé trung bình của tất cả các tuyến.
SELECT route_name, base_fare
FROM Routes
WHERE base_fare > (SELECT AVG(base_fare) FROM Routes);

-- Hiển thị danh sách hành khách (full_name) đã từng đi trên xe có biển số '29E-001.01'.

-- Liệt kê các xe buýt có mức pin dưới 20% và tên tuyến tương ứng để yêu cầu sạc điện.
SELECT b.bus_id, b.plate_number, b.battery_level, r.route_name
FROM Buses b
JOIN Routes r ON b.route_id = r.route_id
WHERE b.battery_level < 20;

-- Tìm tuyến xe có lượt hành khách quẹt thẻ nhiều nhất.