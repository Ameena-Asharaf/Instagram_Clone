USE db_instagram;
GO

CREATE TABLE tbl_likes (
    PkLike_id INT IDENTITY(1,1) PRIMARY KEY,
    
    -- Cleaned up names without the "FK" prefixes:
    post_id INT NOT NULL,
    user_id INT NOT NULL,
    
    CreatedAt DATETIME DEFAULT GETDATE(),

    -- The database maps the relationship using these lines, regardless of column names:
    CONSTRAINT FK_likes_posts FOREIGN KEY (post_id) REFERENCES tbl_posts(post_id),
    CONSTRAINT FK_likes_users FOREIGN KEY (user_id) REFERENCES tbl_users(user_id),
    CONSTRAINT UQ_user_post_like UNIQUE (user_id, post_id)
);
GO
select *
from tbl_likes;