
create database socialNetwork;
use socialNetwork;

create table Users(
	user_id int primary key auto_increment,
    username varchar(50) unique not null,
    password varchar(250) not null,
    email varchar(100) unique not null,
    created_at datetime default current_timestamp
);

create table Posts(
	post_id int primary key auto_increment,
    user_id int,
    content text not null,
    created_at datetime default current_timestamp,
    foreign key (user_id) references Users(user_id) ON DELETE CASCADE
);

create table Comments(
	comment_id int PRIMARY KEY AUTO_INCREMENT,
    post_id int,
    foreign key (post_id) references Posts(post_id) ON DELETE CASCADE,
    user_id int,
    foreign key (user_id) references Users(user_id) ON DELETE CASCADE,
    content text not null,
    created_at datetime default current_timestamp
);

create table Friends(
	user_id int,
    foreign key (user_id) references Users(user_id) ON DELETE CASCADE,
    friend_id int,
    foreign key (friend_id) references Users(user_id) ON DELETE CASCADE,
    status varchar(20) CHECK (status IN ('pending','accepted')),
    PRIMARY KEY (user_id, friend_id),
    CONSTRAINT check_user_order CHECK (user_id != friend_id)
);

create table Likes(
	user_id int,
    foreign key (user_id) references Users(user_id) ON DELETE CASCADE,
    post_id int,
    foreign key (post_id) references Posts(post_id) ON DELETE CASCADE,
    PRIMARY KEY (user_id, post_id)
);

INSERT INTO Users (username, password, email) VALUES 
('nguyenvana', 'hash_123', 'ana@gmail.com'),
('lethib', 'hash_456', 'lethib@gmail.com'),
('tranvanc', 'hash_789', 'vanc@gmail.com');

INSERT INTO Posts (user_id, content) VALUES 
(1, 'Hôm nay trời đẹp quá!'),
(2, 'Đang học SQL cơ bản.'),
(1, 'Có ai rảnh đi cafe không?');

INSERT INTO Comments (post_id, user_id, content) VALUES 
(1, 2, 'Đúng vậy, nắng rất đẹp.'),
(2, 1, 'Cố lên bạn ơi!');

INSERT INTO Friends (user_id, friend_id, status) VALUES 
(1, 2, 'accepted'),
(2, 3, 'pending');

INSERT INTO Likes (user_id, post_id) VALUES 
(1, 2),
(2, 1),
(3, 1);
-- 1
create view vw_UserInfo as
select 
	user_id,
    username, 
    email, 
    created_at
from Users;
-- 2
create view vw_PostStatistics as
select 
	p.post_id,
    p.content,
    u.username,
    COUNT(l.user_id) AS total_likes,
    COUNT(c.comment_id) AS total_comments
from Users u
join Posts p on p.user_id=u.user_id
join Comments c on c.post_id = p.post_id
join Likes l on l.post_id = p.post_id
group by p.post_id, p.content, u.username;

select * from vw_PostStatistics;

-- 3
DELIMITER \\

create procedure Register_new_user(
	in new_user_name varchar(50),
    in new_password varchar(250),
    in new_email varchar(100),
    OUT p_message VARCHAR(255)
)
begin
    if new_email in (
		select  email from Users
    )
		then set p_message = 'Lỗi';
	else 
		insert into Users(username,password,email) value
		(new_user_name,new_password,new_email);
        SET p_message = 'Đăng ký thành công';
	end if;
end \\
DELIMITER ;

CALL Register_new_user('Nguyễn Như Quỳnh','123456789','quynh@gmail.com',@msg);
SELECT @msg;
-- 4
DELIMITER //

CREATE PROCEDURE create_post(
    IN p_user_id INT,
    IN p_content TEXT,
    OUT p_post_id INT
)
BEGIN
    INSERT INTO Posts(user_id, content)
    VALUES (p_user_id, p_content);
    SET p_post_id = LAST_INSERT_ID();
END //

DELIMITER ;
-- 5
DELIMITER \\
create procedure list_friends(
	in user_id_search int,
	in total_limit int,
    in offset_idx int
)
begin
	select u.username,u.email
    from Friends f
    join Users u on f.user_id = u.user_id
    where f.status = 'accepted' and f.user_id = user_id_search
    limit total_limit
    offset offset_idx;

end \\

DELIMITER ;

call list_friends(1,3,0);

-- 6
create index idx_post_created_at on Posts(created_at);

-- 7:Xóa dữ liệu phân tầng (Cascade Delete)
-- Sử dụng ON DELETE CASCADE trên toàn bộ các Khóa ngoại (Foreign Keys).








