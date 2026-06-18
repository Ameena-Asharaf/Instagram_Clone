USE db_instagram;
GO


CREATE TABLE tbl_posts (
                           post_id INT IDENTITY(1,1) PRIMARY KEY,
                           user_id INT NOT NULL,                   -- The column to link
                           caption VARCHAR(500) NULL,
                           hide_likes BIT DEFAULT 0 NOT NULL,
                           allow_comments BIT DEFAULT 0 NOT NULL ,
                           created_at DATETIME DEFAULT GETDATE(),
                           post_status VARCHAR(20) DEFAULT 'Active' NOT NULL,

    -- HERE IS THE FOREIGN KEY CONSTRAINT:
                           CONSTRAINT FK_posts_users FOREIGN KEY (user_id)
                               REFERENCES tbl_users(user_id)
                               ON DELETE CASCADE                   -- Crucial for Instagram!
);
GO

USE db_instagram;
GO

-- Safely modify the column type to BIT while keeping it NOT NULL
ALTER TABLE tbl_posts
    ALTER COLUMN hide_likes BIT NOT NULL;
   -- ALTER COLUMN allow_comments BIT NOT NULL;
GO



SELECT d.name AS ConstraintName
FROM sys.default_constraints d
JOIN sys.columns c ON d.parent_object_id = c.object_id AND d.parent_column_id = c.column_id
WHERE d.parent_object_id = OBJECT_ID('tbl_posts')
  AND c.name = 'post_status';
GO

USE db_instagram;
GO

-- 1. Safely switch the caption column to NVARCHAR so emojis work perfectly!
ALTER TABLE tbl_posts 
ALTER COLUMN caption NVARCHAR(500) NULL;
GO

-- 2. Drop the old default constraint using the exact system name you just found
ALTER TABLE tbl_posts 
DROP CONSTRAINT DF__tbl_posts__post___0C1BC9F9; 
GO

-- 3. Add your clean, custom-named lowercase default rule
ALTER TABLE tbl_posts 
ADD CONSTRAINT DF_tbl_posts_post_status DEFAULT 'active' FOR post_status;
GO

select * from tbl_posts;