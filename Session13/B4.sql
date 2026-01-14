USE trigger_demo_db;

-- 1. TẠO BẢNG POST_HISTORY
DROP TABLE IF EXISTS post_history;

CREATE TABLE post_history (
    history_id INT AUTO_INCREMENT PRIMARY KEY,
    post_id INT,
    old_content TEXT,
    new_content TEXT,
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    changed_by_user_id INT,
    CONSTRAINT fk_history_posts FOREIGN KEY (post_id) REFERENCES posts(post_id) ON DELETE CASCADE
);

-- 2. TẠO TRIGGER (BEFORE UPDATE)
DELIMITER //

DROP TRIGGER IF EXISTS trg_before_update_post_content //

CREATE TRIGGER trg_before_update_post_content
BEFORE UPDATE ON posts
FOR EACH ROW
BEGIN
    IF OLD.content <> NEW.content THEN
        INSERT INTO post_history (
            post_id, 
            old_content, 
            new_content, 
            changed_at, 
            changed_by_user_id
        )
        VALUES (
            OLD.post_id, 
            OLD.content,  
            NEW.content,   
            NOW(), 
            OLD.user_id    
        );
    END IF;
END //

DELIMITER ;

-- 3. KIỂM THỬ (TESTING)

-- Bước A: Xem dữ liệu hiện tại
SELECT * FROM posts;

-- Bước B: Thực hiện UPDATE nội dung bài viết (Ví dụ Post ID = 1)
UPDATE posts 
SET content = 'Nội dung này đã được chỉnh sửa lần 1!'
WHERE post_id = 1;

-- Bước C: Cập nhật lần nữa để thấy nhiều dòng lịch sử
UPDATE posts 
SET content = 'Nội dung này đã được chỉnh sửa lần 2 (Final)!'
WHERE post_id = 1;

-- Bước D: Kiểm tra bảng lịch sử (post_history)
SELECT * FROM post_history;

-- 4. KIỂM TRA TƯƠNG TÁC VỚI TRIGGER LIKE (BÀI TRƯỚC)

-- Thêm một like mới vào bài viết vừa sửa (Post 1)
INSERT INTO likes (user_id, post_id, liked_at) VALUES (3, 1, NOW());

-- Kiểm tra lại bảng posts:
SELECT * FROM posts WHERE post_id = 1;