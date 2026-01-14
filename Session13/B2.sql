USE trigger_demo_db;

-- 1. TẠO BẢNG LIKES
CREATE TABLE likes (
    like_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    post_id INT,
    liked_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    -- Ràng buộc khóa ngoại
    CONSTRAINT fk_likes_users FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    CONSTRAINT fk_likes_posts FOREIGN KEY (post_id) REFERENCES posts(post_id) ON DELETE CASCADE
);

-- 2. TẠO TRIGGER CẬP NHẬT SỐ LIKE (LIKE_COUNT)
DELIMITER //

-- Trigger 1: Khi có người Like -> Tăng like_count bảng posts
CREATE TRIGGER trg_after_insert_like
AFTER INSERT ON likes
FOR EACH ROW
BEGIN
    UPDATE posts 
    SET like_count = like_count + 1
    WHERE post_id = NEW.post_id;
END //

-- Trigger 2: Khi người dùng Un-like -> Giảm like_count bảng posts
CREATE TRIGGER trg_after_delete_like
AFTER DELETE ON likes
FOR EACH ROW
BEGIN
    UPDATE posts 
    SET like_count = like_count - 1
    WHERE post_id = OLD.post_id;
END //

DELIMITER ;

-- 3. THÊM DỮ LIỆU MẪU VÀO BẢNG LIKES
INSERT INTO likes (user_id, post_id, liked_at) VALUES
(2, 1, '2025-01-10 11:00:00'), -- User 2 like Post 1
(3, 1, '2025-01-10 13:00:00'), -- User 3 like Post 1
(1, 3, '2025-01-11 10:00:00'), -- User 1 like Post 3
(3, 4, '2025-01-12 16:00:00'); -- User 3 like Post 4

SELECT * FROM posts;

-- 4. TẠO VIEW THỐNG KÊ (USER_STATISTICS)
CREATE OR REPLACE VIEW user_statistics AS
SELECT 
    u.user_id,
    u.username,
    u.post_count, 
    COALESCE(SUM(p.like_count), 0) AS total_likes
FROM users u
LEFT JOIN posts p ON u.user_id = p.user_id
GROUP BY u.user_id, u.username, u.post_count;

-- Xem bảng thống kê ban đầu
SELECT * FROM user_statistics;

-- 5. THỰC HIỆN THÊM LƯỢT THÍCH VÀ KIỂM TRA
INSERT INTO likes (user_id, post_id, liked_at) VALUES (2, 4, NOW());

-- Kiểm tra 1: Bảng posts 
SELECT * FROM posts WHERE post_id = 4;

-- Kiểm tra 2: View thống kê 
SELECT * FROM user_statistics;

-- 6. THỰC HIỆN XÓA LƯỢT THÍCH VÀ KIỂM TRA
-- Xóa like vừa tạo
DELETE FROM likes WHERE user_id = 2 AND post_id = 4;

-- Kiểm tra lại View 
SELECT * FROM user_statistics;