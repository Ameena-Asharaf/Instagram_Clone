USE db_instagram;
GO

CREATE TABLE tbl_comments (
    comment_id INT IDENTITY(1,1) PRIMARY KEY,
    post_id INT NOT NULL,
    user_id INT NOT NULL,
    
    -- New Attribute: Holds the ID number of the comment being replied to
    parent_comment_id INT NULL, -- Must be NULL because top-level comments don't have a parent!
    
    comment_text VARCHAR(500) NOT NULL,
    created_at DATETIME DEFAULT GETDATE(),
    updated_at DATETIME DEFAULT GETDATE(),

    -- Relationships to other tables
    CONSTRAINT FK_comments_posts FOREIGN KEY (post_id) REFERENCES tbl_posts(post_id),
    CONSTRAINT FK_comments_users FOREIGN KEY (user_id) REFERENCES tbl_users(user_id),

    -- Relationship to ITSELF (Self-Referencing Rule for threaded replies)
    CONSTRAINT FK_comments_parent FOREIGN KEY (parent_comment_id) REFERENCES tbl_comments(comment_id)
);
GO
