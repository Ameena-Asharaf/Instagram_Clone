USE db_instagram;
GO

CREATE TABLE tbl_stories (
    -- 1. Primary Key: Unique ID number for every single story slide
    story_id INT IDENTITY(1,1) PRIMARY KEY,
    
    -- 2. Foreign Key: Links directly back to the user registry table
    user_id INT NOT NULL,
    
    -- 3. Media Attributes
    media_url VARCHAR(255) NOT NULL,          -- The storage link for the image or video file
    media_type VARCHAR(20) DEFAULT 'image',   -- e.g., 'image' or 'video'
    
    -- 4. Timestamp Tracking Attributes
    created_at DATETIME DEFAULT GETDATE(),
    
    -- Automatically calculates 24 hours from the exact moment of creation!
    expires_at DATETIME DEFAULT DATEADD(hour, 24, GETDATE()),

    -- Relational connection rule linking your story back to the parent profile account
    CONSTRAINT FK_stories_users FOREIGN KEY (user_id) REFERENCES tbl_users(user_id)
);
GO