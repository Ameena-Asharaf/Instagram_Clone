-- Tell the engine to execute this code inside your new instagram database container
USE db_instagram;
GO

-- Build the primary user profile registry table
CREATE TABLE tbl_users (
    user_id INT IDENTITY(1,1) PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    profile_pic_url VARCHAR(255),
    bio VARCHAR(255),
    Email_id VARCHAR(100) NOT NULL UNIQUE,
    Full_Name VARCHAR(100),
    gender VARCHAR(20),
    is_private INT DEFAULT 0 NOT NULL, -- 0 = Public, 1 = Private
    created_at DATETIME DEFAULT GETDATE(),
    updated_at DATETIME DEFAULT GETDATE()
);
GO
