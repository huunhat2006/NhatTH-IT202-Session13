DROP DATABASE IF EXISTS trigger_demo_db;
CREATE DATABASE trigger_demo_db;
USE trigger_demo_db;

-- 1. TẠO BẢNG (Users & Posts)
CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    created_at DATE,
    follower_count INT DEFAULT 0,
    post_count INT DEFAULT 0
);

CREATE TABLE posts (
    post_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    content TEXT,
    created_at DATETIME,
    like_count INT DEFAULT 0,
    -- Khóa ngoại: Xóa user thì xóa luôn bài viết của họ
    CONSTRAINT fk_posts_users FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- 2. THÊM DỮ LIỆU MẪU (Users)
INSERT INTO users (username, email, created_at) VALUES
('alice', 'alice@example.com', '2025-01-01'),
('bob', 'bob@example.com', '2025-01-02'),
('charlie', 'charlie@example.com', '2025-01-03');

-- 3. TẠO 2 TRIGGER (INSERT & DELETE)
DELIMITER //

-- Trigger 1: Khi thêm bài viết -> Tăng post_count
CREATE TRIGGER trg_after_insert_post
AFTER INSERT ON posts
FOR EACH ROW
BEGIN
    UPDATE users 
    SET post_count = post_count + 1
    WHERE user_id = NEW.user_id;
END //

-- Trigger 2: Khi xóa bài viết -> Giảm post_count
CREATE TRIGGER trg_after_delete_post
AFTER DELETE ON posts
FOR EACH ROW
BEGIN
    UPDATE users 
    SET post_count = post_count - 1
    WHERE user_id = OLD.user_id;
END //

DELIMITER ;

-- 4. KIỂM CHỨNG TRIGGER INSERT
INSERT INTO posts (user_id, content, created_at) VALUES
(1, 'Hello world from Alice!', '2025-01-10 10:00:00'),
(1, 'Second post by Alice', '2025-01-10 12:00:00'),
(2, 'Bob first post', '2025-01-11 09:00:00'),
(3, 'Charlie sharing thoughts', '2025-01-12 15:00:00');

-- Xem kết quả
SELECT * FROM users;

-- 5. KIỂM CHỨNG TRIGGER DELETE
-- Xóa bài viết số 2 
DELETE FROM posts WHERE post_id = 2;

-- Xem kết quả
SELECT * FROM users;