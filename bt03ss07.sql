-- Vì sao NOT EXISTS thắng? (Short-circuit)
--  Cơ chế

-- Với mỗi học viên s, DB chạy subquery tương quan:

-- Tìm trong payments có tồn tại bản ghi của s trong năm 2024 không.
-- Vừa thấy 1 dòng khớp là dừng ngay (short-circuit).
-- Nếu tìm thấy → EXISTS = TRUE → NOT EXISTS = FALSE → loại s.
-- Nếu không tìm thấy dòng nào → EXISTS = FALSE → NOT EXISTS = TRUE → giữ s.
--  Lợi ích hiệu năng
-- Dừng sớm (short-circuit):
-- Với user đã mua trong 2024, DB chỉ cần thấy 1 dòng đầu tiên là dừng → giảm scan.
-- Ít tài nguyên hơn:
-- Không cần materialize/so sánh với cả tập lớn như NOT IN.
-- NULL-safe:
-- Không bị “toang” vì NULL như NOT IN.
-- Tận dụng index tốt:
-- Khi có index (student_id, payment_date), việc tìm “có tồn tại hay không” rất nhanh.
--  Vì sao NOT IN thua
-- Thường phải xử lý toàn bộ tập kết quả của subquery trước khi so sánh.
-- Không có dừng sớm.
-- Dễ sai khi subquery có NULL.
SELECT s.email
FROM students s
WHERE NOT EXISTS (
    SELECT 1
    FROM payments p
    WHERE p.student_id = s.id
      AND p.payment_date >= '2024-01-01'
      AND p.payment_date <  '2025-01-01'
);