-- 1. ĐỀ XUẤT ĐA GIẢI PHÁP (LUỒNG TƯ DUY)

-- Hướng tiếp cận 1 (Lọc Trễ - Bad Practice): 
-- Gom nhóm tất cả dữ liệu rồi mới lọc bằng HAVING.
SELECT hotel_id
FROM Bookings
GROUP BY hotel_id
HAVING 
    SUM(CASE WHEN status = 'COMPLETED' THEN 1 ELSE 0 END) >= 50 
    AND AVG(CASE WHEN status = 'COMPLETED' THEN total_price ELSE NULL END) > 3000000;

-- Hướng tiếp cận 2 (Lọc Sớm - Clean Code): 
-- Loại bỏ các đơn không hợp lệ bằng WHERE trước khi tính toán.
SELECT hotel_id
FROM Bookings
WHERE status = 'COMPLETED'
GROUP BY hotel_id
HAVING COUNT(*) >= 50 AND AVG(total_price) > 3000000;


-- 2. BẢNG SO SÁNH & ĐÁNH GIÁ (TRADE-OFF)

-- | Tiêu chí            | Hướng tiếp cận 1 (Lọc Trễ)                     | Hướng tiếp cận 2 (Lọc Sớm)                       |
-- |---------------------|------------------------------------------------|--------------------------------------------------|
-- | Gánh nặng CPU       | Cao: Phải tính toán CASE WHEN cho từng dòng.   | Thấp: Chỉ tính toán trên các dòng đã đạt chuẩn.  |
-- | Gánh nặng RAM       | Cao: Phải giữ lại hàng triệu đơn Hủy/Lỗi để gom.| Thấp: Giải phóng bộ nhớ sớm nhờ loại bỏ đơn rác. |
-- | Tận dụng Index      | Kém: Khó tối ưu khi gom nhóm tập dữ liệu lớn.  | Tốt: Có thể dùng Index trên cột status/hotel_id. |

-- Trả lời câu hỏi Performance: 
-- Việc gom nhóm hàng triệu đơn hàng thất bại ở Cách 1 rồi mới vứt đi bằng HAVING sẽ gây lãng phí tài nguyên cực lớn. 
-- RAM phải lưu trữ toàn bộ các đơn hàng rác trong quá trình gom nhóm (Grouping), còn CPU phải tốn công xử lý các hàm 
-- logic (CASE WHEN) trên những dữ liệu mà lẽ ra không cần quan tâm. 
-- Cách 2 giúp "giảm tải" cho Database ngay từ bước đầu tiên, giúp truy vấn chạy nhanh hơn nhiều lần.


-- 3. THỰC THI (SQL TỐI ƯU THEO CÁCH 2)

-- Lấy danh sách hotel_id đạt chuẩn vinh danh
SELECT 
    hotel_id,
    -- Đếm số đơn (lúc này chỉ còn đơn COMPLETED nhờ WHERE)
    COUNT(order_id) AS total_completed,
    -- Tính doanh thu trung bình mỗi đơn
    AVG(total_price) AS average_revenue
FROM Bookings
-- BƯỚC 1: LỌC SỚM - Chỉ giữ lại các đơn thành công để xử lý
WHERE status = 'COMPLETED'
-- BƯỚC 2: GOM NHÓM - Tính toán theo từng khách sạn
GROUP BY hotel_id
-- BƯỚC 3: LỌC TRÊN NHÓM - Kiểm tra điều kiện số lượng và doanh thu trung bình
HAVING 
    COUNT(order_id) >= 50 
    AND AVG(total_price) > 3000000
-- Sắp xếp theo doanh thu trung bình để thấy khách sạn có giá trị đơn hàng cao nhất
ORDER BY average_revenue DESC;