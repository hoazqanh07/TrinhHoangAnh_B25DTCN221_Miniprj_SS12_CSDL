DROP DATABASE IF EXISTS social_network;
CREATE DATABASE social_network;
USE social_network;

--  TẠO BẢNG USERS

CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);


--  TẠO BẢNG POSTS

CREATE TABLE posts (
    post_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);


--  TẠO BẢNG COMMENTS

CREATE TABLE comments (
    comment_id INT PRIMARY KEY AUTO_INCREMENT,
    post_id INT,
    user_id INT,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (post_id) REFERENCES posts(post_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);


-- TẠO BẢNG FRIENDS

CREATE TABLE friends (
    user_id INT,
    friend_id INT,
    status VARCHAR(20),
    PRIMARY KEY (user_id, friend_id),
    CHECK (status IN ('pending', 'accepted')),
    CHECK (user_id != friend_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (friend_id) REFERENCES users(user_id) ON DELETE CASCADE
);


-- 5. TẠO BẢNG LIKES

CREATE TABLE likes (
    user_id INT,
    post_id INT,
    PRIMARY KEY (user_id, post_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,

    FOREIGN KEY (post_id) REFERENCES posts(post_id) ON DELETE CASCADE
);


-- VIEW 1: HIỂN THỊ THÔNG TIN USER
-- KHÔNG HIỂN THỊ PASSWORD
CREATE VIEW vw_userinfo AS
SELECT user_id, username, email, created_at
FROM users;


-- VIEW 2: THỐNG KÊ BÀI VIẾT
CREATE VIEW vw_poststatistics AS
SELECT
    p.post_id, p.content, u.username, COUNT(DISTINCT l.user_id) AS total_likes, COUNT(DISTINCT c.comment_id) AS total_comments
FROM posts p
JOIN users u ON p.user_id = u.user_id
LEFT JOIN likes l ON p.post_id = l.post_id
LEFT JOIN comments c ON p.post_id = c.post_id
GROUP BY p.post_id, p.content, u.username;

-- STORED PROCEDURE:
-- ĐĂNG KÝ USER MỚI
DELIMITER //
CREATE PROCEDURE RegisterUser (
    IN p_username VARCHAR(50),
    IN p_password VARCHAR(255),
    IN p_email VARCHAR(100)
)
BEGIN
    -- kiểm tra email đã tồn tại chưa
    IF EXISTS (
        SELECT *
        FROM users
        WHERE email = p_email
    ) THEN
        SELECT 'Email da duoc su dung' AS message;
    ELSE
        INSERT INTO users(username, password, email)
        VALUES (p_username, p_password, p_email);
        SELECT 'Dang ky thanh cong' AS message;
    END IF;
END //
DELIMITER ;

-- STORED PROCEDURE:
-- ĐĂNG BÀI VIẾT
DELIMITER //
CREATE PROCEDURE CreatePost (
    IN p_user_id INT,
    IN p_content TEXT
)
BEGIN
    INSERT INTO posts(user_id, content)
    VALUES (p_user_id, p_content);
    SELECT LAST_INSERT_ID() AS new_post_id;
END //
DELIMITER ;


-- LẤY DANH SÁCH BẠN BÈ CÓ PHÂN TRANG
DELIMITER //
CREATE PROCEDURE GetFriends (
    IN p_user_id INT,
    IN p_limit INT,
    IN p_offset INT
)
BEGIN
    SELECT u.username, u.email
    FROM friends f
    JOIN users u ON f.friend_id = u.user_id
    WHERE f.user_id = p_user_id AND f.status = 'accepted'
    LIMIT p_limit OFFSET p_offset;
END //
DELIMITER ;

-- TẠO INDEX TỐI ƯU TÌM KIẾM BÀI VIẾT
CREATE INDEX idx_post_created_at ON posts(created_at);


INSERT INTO users(username, password, email)
VALUES
('an', '123456', 'an@gmail.com'),
('binh', '123456', 'binh@gmail.com'),
('cuong', '123456', 'cuong@gmail.com');

INSERT INTO posts(user_id, content)
VALUES
(1, 'Xin chao moi nguoi'),
(2, 'Hom nay troi dep');

INSERT INTO comments(post_id, user_id, content)
VALUES
(1, 2, 'Bai viet hay'),
(1, 3, 'Toi dong y');

INSERT INTO likes(user_id, post_id)
VALUES
(2, 1),
(3, 1);

INSERT INTO friends(user_id, friend_id, status)
VALUES
(1, 2, 'accepted'),
(1, 3, 'pending');

-- TEST VIEW
SELECT * FROM vw_userinfo;
SELECT * FROM vw_poststatistics;

-- TEST PROCEDURE
-- đăng ký user
CALL RegisterUser('david','123456','david@gmail.com');
-- đăng bài
CALL CreatePost(1,'Bai viet moi');
-- lấy danh sách bạn bè
CALL GetFriends(1,10,0);