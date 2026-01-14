USE trigger_demo_db;

-- 1. CHUẨN BỊ MÔI TRƯỜNG (Xóa Trigger cũ nếu có)
DROP TRIGGER IF EXISTS trg_check_self_like_insert;
DROP TRIGGER IF EXISTS trg_after_insert_like;
DROP TRIGGER IF EXISTS trg_after_delete_like;
DROP TRIGGER IF EXISTS trg_after_update_like;

-- 2. TẠO CÁC TRIGGER MỚI
DELIMITER //

-- A. BEFORE INSERT: Kiểm tra chặn Self-like
CREATE TRIGGER trg_check_self_like_insert
BEFORE INSERT ON likes
FOR EACH ROW
BEGIN
    DECLARE v_post_owner_id INT;
    
    -- Lấy ID người tạo bài viết
    SELECT user_id INTO v_post_owner_id 
    FROM posts 
    WHERE post_id = NEW.post_id;
    
    -- Nếu người like (NEW.user_id) trùng với chủ bài viết -> Báo lỗi
    IF v_post_owner_id = NEW.user_id THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'LỖI: Không thể tự like bài viết của chính mình!';
    END IF;
END //

-- B. AFTER INSERT: Tăng like_count
CREATE TRIGGER trg_after_insert_like
AFTER INSERT ON likes
FOR EACH ROW
BEGIN
    UPDATE posts 
    SET like_count = like_count + 1
    WHERE post_id = NEW.post_id;
END //

-- C. AFTER DELETE: Giảm like_count
CREATE TRIGGER trg_after_delete_like
AFTER DELETE ON likes
FOR EACH ROW
BEGIN
    UPDATE posts 
    SET like_count = like_count - 1
    WHERE post_id = OLD.post_id;
END //

-- D. AFTER UPDATE: Xử lý khi thay đổi post_id (Chuyển like từ bài này sang bài khác)
CREATE TRIGGER trg_after_update_like
AFTER UPDATE ON likes
FOR EACH ROW
BEGIN
    -- Chỉ thực hiện nếu post_id thay đổi
    IF OLD.post_id != NEW.post_id THEN
        -- Giảm like ở bài cũ
        UPDATE posts 
        SET like_count = like_count - 1
        WHERE post_id = OLD.post_id;
        
        -- Tăng like ở bài mới
        UPDATE posts 
        SET like_count = like_count + 1
        WHERE post_id = NEW.post_id;
    END IF;
END //

DELIMITER ;

-- 3. KIỂM THỬ (TESTING)
SELECT * FROM posts; 

INSERT INTO likes (user_id, post_id, liked_at) VALUES (2, 1, NOW());

-- Kiểm tra: post_id=1 phải tăng like_count
SELECT * FROM posts WHERE post_id = 1;

SET @last_like_id = (SELECT like_id FROM likes WHERE user_id = 2 ORDER BY like_id DESC LIMIT 1);

UPDATE likes 
SET post_id = 2 
WHERE like_id = @last_like_id;

-- Kiểm tra: post_id=1 giảm like, post_id=2 tăng like
SELECT * FROM posts WHERE post_id IN (1, 2);

DELETE FROM likes WHERE like_id = @last_like_id;

-- Kiểm tra: post_id=2 giảm like về như cũ
SELECT * FROM posts WHERE post_id = 2;

-- 4. KIỂM TRA LẠI VIEW THỐNG KÊ
SELECT * FROM user_statistics;