USE db_instagram;
GO

CREATE TABLE tbl_follows (
    -- Both columns are integers that point back to tbl_users
    follower_id INT NOT NULL,  -- The person who is hitting the "Follow" button
    following_id INT NOT NULL, -- The person who is being followed
    
    status VARCHAR(20) DEFAULT 'requested', -- e.g., 'requested', 'accepted', 'blocked'
    is_close_friend BIT DEFAULT 0,          -- 0 = False, 1 = True (for Close Friends stories)
    notification_pref BIT DEFAULT 0,        -- 0 = Off, 1 = On (Get notified when they post)
    
    CreatedAt DATETIME DEFAULT GETDATE(),
    UpdatedAt DATETIME DEFAULT GETDATE(),

    -- Rule 1: A Composite Primary Key prevents duplicate follows! 
    -- Ameena cannot follow Beema twice.
    PRIMARY KEY (follower_id, following_id),

    -- Rule 2: Link both columns back to the user registry table
    CONSTRAINT FK_follows_follower FOREIGN KEY (follower_id) REFERENCES tbl_users(user_id),
    CONSTRAINT FK_follows_following FOREIGN KEY (following_id) REFERENCES tbl_users(user_id),

    -- Rule 3: Prevent a user from following themselves!
    CONSTRAINT CK_cannot_follow_self CHECK (follower_id <> following_id
    -- Safety constraint to prevent junk status values from entering the grid
    CONSTRAINT CHK_Follow_Status CHECK (follow_status IN ('PENDING', 'ACCEPTED'))

);
GO