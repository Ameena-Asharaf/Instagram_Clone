USE db_instagram;
GO

CREATE TABLE attachments_table (
    attachment_id INT IDENTITY(1,1) PRIMARY KEY,
    post_id INT NOT NULL,
    file_url VARCHAR(255) NOT NULL,          -- The link to the image/video file storage
    file_type VARCHAR(20) DEFAULT 'image',   -- e.g., 'image', 'video', 'audio'
    created_at DATETIME DEFAULT GETDATE(),

    -- Link constraint back to the post blueprint
    CONSTRAINT FK_attachments_posts FOREIGN KEY (post_id) REFERENCES tbl_posts(post_id)
);
GO
select * from attachments_table;