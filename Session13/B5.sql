USE trigger_demo_db;

-- 1. TẠO TRIGGER KIỂM TRA HỢP LỆ (BEFORE INSERT)
DELIMITER //

DROP TRIGGER IF EXISTS trg_validate_user_insert //

CREATE TRIGGER trg_validate_user_insert
BEFORE INSERT ON users
FOR EACH ROW
BEGIN
    -- 1. Kiểm tra Email: Phải chứa '@' VÀ chứa '.'
    IF (NEW.email NOT LIKE '%@%') OR (NEW.email NOT LIKE '%.%') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'LỖI: Email không hợp lệ (phải chứa @ và dấu chấm).';
    END IF;

    -- 2. Kiểm tra Username: Chỉ chứa chữ cái (a-z), số (0-9) và gạch dưới (_)

    IF NEW.username NOT REGEXP '^[a-zA-Z0-9_]+$' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'LỖI: Username chứa ký tự đặc biệt (chỉ chấp nhận chữ, số, "_").';
    END IF;
END //

DELIMITER ;

-- 2. TẠO STORED PROCEDURE THÊM USER
DELIMITER //

DROP PROCEDURE IF EXISTS add_user //

CREATE PROCEDURE add_user(
    IN p_username VARCHAR(50),
    IN p_email VARCHAR(100),
    IN p_created_at DATE
)
BEGIN
    INSERT INTO users (username, email, created_at)
    VALUES (p_username, p_email, p_created_at);
END //

DELIMITER ;

-- 3. KIỂM THỬ (TEST CASES)
-- Trường hợp 1: Dữ liệu HỢP LỆ (Thành công)
-- CALL add_user('david_01', 'david@example.com', NOW());

-- Trường hợp 2: Email sai (Thiếu dấu chấm) -> BÁO LỖI, không thêm
-- CALL add_user('eva_test', 'eva@gmailcom', NOW());

-- Trường hợp 3: Username sai (Chứa dấu cách hoặc ký tự lạ) -> BÁO LỖI, không thêm
-- CALL add_user('frank #1', 'frank@example.com', NOW());

-- 4. XEM KẾT QUẢ
SELECT * FROM users;