-- Giải pháp 1: Sử dụng liên tiếp toán tử = kết hợp logic OR
SELECT * 
FROM Orders 
WHERE cancel_reason = 'KHACH_HUY' 
   OR cancel_reason = 'QUAN_DONG_CUA' 
   OR cancel_reason = 'KHONG_CO_TAI_XE' 
   OR cancel_reason = 'BOM_HANG';
   
   
   -- Giải pháp 2: Sử dụng toán tử tập hợp IN (...)
   
   SELECT * 
    FROM Orders 
    WHERE cancel_reason IN ('KHACH_HUY', 'QUAN_DONG_CUA', 'KHONG_CO_TAI_XE', 'BOM_HANG');

--

### 2. Bảng so sánh 

-- Dưới đây là bảng đánh giá chi tiết để thấy rõ sự chênh lệch giữa hai cách viết:

-- | Tiêu chí Đánh giá | Giải pháp 1 (Dùng `OR`) | Giải pháp 2 (Dùng `IN`) |
-- | :--- | :--- | :--- |
-- | **Mức độ code sạch (Clean Code)** | Dài dòng, lặp lại tên cột (`cancel_reason`) liên tục. Dễ gây rối mắt và dễ mắc lỗi đánh máy/copy-paste. | Ngắn gọn, mạch lạc, rất sát với ngôn ngữ tự nhiên. Đọc vào hiểu ngay mục đích câu truy vấn. |
-- | **Khả năng mở rộng (20 nguyên nhân)** | Cực kỳ cồng kềnh. Phải viết thêm 16 cụm `OR cancel_reason = ...` làm câu lệnh phình to, khó kiểm soát và khó truyền tham số động từ Backend. | Rất dễ dàng. Cấu trúc SQL không thay đổi, chỉ cần nhét mảng 20 phần tử từ Backend vào bên trong dấu ngoặc `(...)` là xong. |
-- | **Hiệu năng SQL Engine (Parsing)** | Engine tốn nhiều thời gian hơn để đọc hiểu (parse) và đánh giá từng biểu thức logic độc lập từ trái qua phải. | Tối ưu hơn. Hầu hết các SQL Engine hiện đại tự động tối ưu hóa tập hợp `IN` (ví dụ: tự động sắp xếp các phần tử và dùng tìm kiếm nhị phân để quét nhanh hơn). |

---

### 3. Xử lý bẫy & Chốt code

-- **Xử lý bẫy rỗng (Empty Array Trap):**
-- *   **Vấn đề:** Nếu mạng chập chờn và Backend đẩy xuống một mảng rỗng `[]`, câu lệnh SQL sinh ra sẽ có dạng: `WHERE cancel_reason IN ()`. Đây là một cú pháp **sai nghiêm trọng (Syntax Error)** khiến Database báo lỗi và làm sập API.
-- *   **Logic Backend chặn lỗi:** Trước khi gọi Database, chúng ta phải có một bước kiểm tra (Validate) ngay tại tầng Backend.
--    *   Sử dụng lệnh `if` kiểm tra độ dài của mảng (ví dụ: `if (reasons.length == 0)`).
--     *   Nếu mảng rỗng, Backend sẽ **trả về ngay lập tức một danh sách rỗng (`[]`)** cho người dùng (hoặc frontend) mà **không cần thực thi bất kỳ câu lệnh SQL nào xuống Database**. Điều này vừa chống lỗi Syntax, vừa tiết kiệm tài nguyên kết nối mạng vô ích.

-- **Chốt code giải pháp tối ưu nhất:**
-- Dựa vào bảng so sánh và khả năng ứng dụng thực tế, **Giải pháp 2 (Dùng IN)** hoàn toàn áp đảo và là chuẩn mực khi đi làm.


SELECT *
FROM Orders
WHERE cancel_reason IN ('KHACH_HUY', 'QUAN_DONG_CUA', 'KHONG_CO_TAI_XE', 'BOM_HANG');