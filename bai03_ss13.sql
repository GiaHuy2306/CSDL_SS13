USE bai01_ss13;
SHOW TABLES;

SELECT 
    u.user_id,
    u.username,
    COUNT(DISTINCT p.post_id) AS post_count,
    COUNT(l.like_id) AS total_likes
FROM users u
LEFT JOIN posts p ON u.user_id = p.user_id
LEFT JOIN likes l ON p.post_id = l.post_id
GROUP BY u.user_id, u.username;

DROP TRIGGER IF EXISTS after_insert_post;
DROP TRIGGER IF EXISTS after_delete_post;
DROP TRIGGER IF EXISTS before_like;
DROP TRIGGER IF EXISTS after_insert_like;
DROP TRIGGER IF EXISTS after_delete_like;
DROP TRIGGER IF EXISTS after_update_like;

UPDATE posts p
SET like_count = (
    SELECT COUNT(*) 
    FROM likes l 
    WHERE l.post_id = p.post_id
);

DELIMITER $$
CREATE TRIGGER before_like
BEFORE INSERT ON likes
FOR EACH ROW
BEGIN
	DECLARE post_owner INT;
    
    SELECT user_id
    INTO post_owner
    FROM posts
    WHERE post_id = NEW.post_id;
    
    IF NEW.user_id = post_owner THEN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Không được like bài viết của chính mình';
    END IF;
END$$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER after_insert_like
AFTER INSERT ON likes
FOR EACH ROW
BEGIN
	UPDATE posts
    SET like_count = like_count + 1
    WHERE post_id = NEW.post_id;
END$$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER after_delete_like
AFTER DELETE ON likes
FOR EACH ROW
BEGIN
	UPDATE posts
    SET like_count = like_count - 1
    WHERE post_id = OLD.post_id;
END$$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER after_update_like
AFTER UPDATE ON likes
FOR EACH ROW
BEGIN
	UPDATE posts
    SET like_count = like_count - 1
    WHERE post_id = OLD.post_id;
    
    UPDATE posts
    SET like_count = like_count + 1
    WHERE post_id = NEW.post_id;
END$$
DELIMITER ;

SELECT post_id, content, like_count
FROM posts;

SELECT * FROM user_statistics;

INSERT INTO likes (user_id, post_id)
VALUES (2, 3);

SELECT post_id, like_count
FROM posts
WHERE post_id = 3;

SELECT * FROM user_statistics;

UPDATE likes
SET post_id = 1
WHERE user_id = 2 AND post_id = 3;

SELECT post_id, like_count
FROM posts
WHERE post_id = 3;

SELECT post_id, like_count
FROM posts
WHERE post_id = 1;

SELECT * FROM user_statistics;

DELETE FROM likes
WHERE user_id = 2 AND post_id = 1;

SELECT post_id, like_count
FROM posts
WHERE post_id = 1;

SELECT * FROM user_statistics;

INSERT INTO likes (user_id, post_id)
VALUES (1, 1);

