USE trigger_demo_db;

-- 1. TẠO BẢNG FRIENDSHIPS
DROP TABLE IF EXISTS friendships;

CREATE TABLE friendships (
    follower_id INT, -- Người đi theo dõi
    followee_id INT, -- Người được theo dõi
    status ENUM('pending', 'accepted') DEFAULT 'accepted',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    
    -- Khóa chính tổ hợp (Một người chỉ follow người kia 1 lần)
    PRIMARY KEY (follower_id, followee_id),
    
    -- Ràng buộc khóa ngoại
    CONSTRAINT fk_follow_user1 FOREIGN KEY (follower_id) REFERENCES users(user_id) ON DELETE CASCADE,
    CONSTRAINT fk_follow_user2 FOREIGN KEY (followee_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- 2. TẠO TRIGGER CẬP NHẬT FOLLOWER_COUNT
DELIMITER //

-- A. Trigger khi có người Follow -> Tăng biến đếm cho người được follow
DROP TRIGGER IF EXISTS trg_after_insert_follow //
CREATE TRIGGER trg_after_insert_follow
AFTER INSERT ON friendships
FOR EACH ROW
BEGIN
    -- Chỉ tăng nếu trạng thái là 'accepted'
    IF NEW.status = 'accepted' THEN
        UPDATE users 
        SET follower_count = follower_count + 1
        WHERE user_id = NEW.followee_id;
    END IF;
END //

-- B. Trigger khi Unfollow -> Giảm biến đếm
DROP TRIGGER IF EXISTS trg_after_delete_follow //
CREATE TRIGGER trg_after_delete_follow
AFTER DELETE ON friendships
FOR EACH ROW
BEGIN
    IF OLD.status = 'accepted' THEN
        UPDATE users 
        SET follower_count = follower_count - 1
        WHERE user_id = OLD.followee_id;
    END IF;
END //

DELIMITER ;

-- 3. TẠO PROCEDURE XỬ LÝ FOLLOW AN TOÀN
DELIMITER //

DROP PROCEDURE IF EXISTS follow_user //

CREATE PROCEDURE follow_user(
    IN p_follower_id INT,
    IN p_followee_id INT,
    IN p_status ENUM('pending', 'accepted')
)
BEGIN
    -- 1. Kiểm tra: Không được tự follow chính mình
    IF p_follower_id = p_followee_id THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'LỖI: Không thể tự theo dõi chính mình.';
    
    -- 2. Kiểm tra: Đã follow chưa?
    ELSEIF EXISTS (SELECT 1 FROM friendships WHERE follower_id = p_follower_id AND followee_id = p_followee_id) THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'LỖI: Bạn đã theo dõi người dùng này rồi.';
        
    -- 3. Hợp lệ -> Thực hiện Insert
    ELSE
        INSERT INTO friendships (follower_id, followee_id, status)
        VALUES (p_follower_id, p_followee_id, p_status);
    END IF;
END //

DELIMITER ;

-- 4. TẠO VIEW USER_PROFILE CHI TIẾT
CREATE OR REPLACE VIEW user_profile AS
SELECT 
    u.user_id,
    u.username,
    u.follower_count,
    u.post_count,
    -- Tính tổng like (giống bài trước)
    COALESCE(SUM(p.like_count), 0) AS total_likes,
    GROUP_CONCAT(LEFT(p.content, 30) ORDER BY p.created_at DESC SEPARATOR ' || ') AS recent_posts_preview
FROM users u
LEFT JOIN posts p ON u.user_id = p.user_id
GROUP BY u.user_id, u.username, u.follower_count, u.post_count;

-- 5. THỰC HIỆN KIỂM CHỨNG (TESTING)

-- A. Kiểm tra Follower Count ban đầu
SELECT user_id, username, follower_count FROM users;

-- B. User 1 follow User 2 (Thông qua Procedure)
CALL follow_user(1, 2, 'accepted');

-- C. User 3 follow User 2
CALL follow_user(3, 2, 'accepted');

-- D. Thử User 1 tự follow mình (Sẽ báo lỗi)
-- CALL follow_user(1, 1, 'accepted'); 

-- E. Kiểm tra lại bảng Users (User 2 phải có follower_count = 2)
SELECT user_id, username, follower_count FROM users WHERE user_id = 2;

-- F. Kiểm tra View Profile đầy đủ
SELECT * FROM user_profile;

-- G. Thử Unfollow (Xóa trực tiếp) -> User 2 giảm follow
DELETE FROM friendships WHERE follower_id = 1 AND followee_id = 2;

-- Kiểm tra kết quả cuối cùng
SELECT user_id, username, follower_count FROM users WHERE user_id = 2;