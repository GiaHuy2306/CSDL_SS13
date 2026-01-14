USE bai01_ss13;

CREATE Table likes (
	like_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    post_id INT,
    liked_at DATETIME DEFAULT(NOW()),
	FOREIGN KEY (user_id) REFERENCES users(user_id),
	FOREIGN KEY (post_id) REFERENCES posts(post_id)
);

DROP TRIGGER IF EXISTS before_like;
DROP TRIGGER IF EXISTS after_update_like;

UPDATE posts SET like_count = 0;

INSERT INTO likes (user_id, post_id, liked_at) 
VALUES
(2, 1, '2025-01-10 11:00:00'),
(3, 1, '2025-01-10 13:00:00'),
(1, 3, '2025-01-11 10:00:00'),
(3, 4, '2025-01-12 16:00:00');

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

CREATE OR REPLACE VIEW user_stastistics AS
SELECT u.user_id, u.username, u.post_count, IFNULL(SUM(p.like_count), 0) AS total_likes
from users u
left join posts p on u.user_id = p.user_id
group by u.user_id, u.username, u.post_count;

SELECT *FROM user_stastistics;

INSERT INTO likes (user_id, post_id, liked_at) VALUES (2, 4, NOW());

SELECT * FROM posts WHERE post_id = 4;

SELECT * FROM user_statistics;