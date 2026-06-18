USE db_instagram;
GO

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'proc_get_follows') AND type in (N'P', N'PC'))
    DROP PROCEDURE proc_get_follows;
GO

CREATE PROCEDURE proc_get_follows
    @p_user_id INT,
    @p_list_type VARCHAR(20) -- 'followers' or 'following'
AS
BEGIN
    SET NOCOUNT ON;

    -- ==========================================
    -- GET FOLLOWERS (People following this user)
    -- ==========================================
    IF @p_list_type = 'followers'
        BEGIN
            SELECT
                u.user_id AS UserId,
                u.username AS Username,
                u.full_name AS FullName,
                u.profile_pic_url AS ProfilePicUrl
            FROM tbl_follows f
                     -- JOIN: We match the follower's ID to the user table to get their name/picture
                     INNER JOIN tbl_users u ON f.follower_id = u.user_id
            WHERE f.following_id = @p_user_id AND f.status = 'accepted';
        END

        -- ==========================================
        -- GET FOLLOWING (People this user follows)
        -- ==========================================
    ELSE IF @p_list_type = 'following'
        BEGIN
            SELECT
                u.user_id AS UserId,
                u.username AS Username,
                u.full_name AS FullName,
                u.profile_pic_url AS ProfilePicUrl
            FROM tbl_follows f
                     -- JOIN: We match the following ID to the user table to get their name/picture
                     INNER JOIN tbl_users u ON f.following_id = u.user_id
            WHERE f.follower_id = @p_user_id AND f.status = 'accepted';
        END
END;
GO