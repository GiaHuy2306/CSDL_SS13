USE bai01_ss13;

CREATE TABLE post_history (
    history_id INT AUTO_INCREMENT PRIMARY KEY,
    post_id INT,
    old_content TEXT,
    new_content TEXT,
    changed_at DATETIME,
    changed_by_user_id INT,
    FOREIGN KEY (post_id) REFERENCES posts(post_id) ON DELETE CASCADE
);

DROP TRIGGER IF EXISTS before_update_post_content;

DELIMITER $$

CREATE TRIGGER before_update_post_content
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
END$$

DELIMITER ;

UPDATE posts
SET content = 'Nội dung đã được chỉnh sửa lần 1'
WHERE post_id = 1;

UPDATE posts
SET content = 'Nội dung đã được chỉnh sửa lần 2'
WHERE post_id = 1;

SELECT * FROM post_history
WHERE post_id = 1;

INSERT INTO likes (user_id, post_id)
VALUES (2, 1);

SELECT post_id, like_count
FROM posts
WHERE post_id = 1;
