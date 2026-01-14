USE bai01_ss13;

SELECT * FROM users;

DROP TRIGGER IF EXISTS before_insert_user;

DELIMITER $$

CREATE TRIGGER before_insert_user
BEFORE INSERT ON users
FOR EACH ROW
BEGIN
    IF NEW.email NOT LIKE '%@%.%' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Email không hợp lệ';
    END IF;

    IF NEW.username REGEXP '[^a-zA-Z0-9_]' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Username chứa ký tự không hợp lệ';
    END IF;
END$$

DELIMITER ;

DROP PROCEDURE IF EXISTS add_user;

DELIMITER $$

CREATE PROCEDURE add_user(
    IN p_username VARCHAR(50),
    IN p_email VARCHAR(100),
    IN p_created_at DATE
)
BEGIN
    INSERT INTO users (username, email, created_at)
    VALUES (p_username, p_email, p_created_at);
END$$

DELIMITER ;

CALL add_user('john_doe', 'john@example.com', '2025-01-20');

CALL add_user('mary', 'maryexample.com', '2025-01-20');

CALL add_user('tom@123', 'tom@example.com', '2025-01-20');

SELECT user_id, username, email, created_at
FROM users;
