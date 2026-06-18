USE db_instagram;
GO

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'proc_post_like_action') AND type in (N'P', N'PC'))
    DROP PROCEDURE proc_post_like_action;
GO

CREATE PROCEDURE proc_post_like_action
    @p_post_id INT,          -- The ID of the post being liked/unliked
    @p_user_id INT,          -- The ID of the user performing the action
    @p_action_type VARCHAR(10) -- Pass 'LIKE' to turn on, 'UNLIKE' to turn off
AS
BEGIN
    SET NOCOUNT ON;

    -- 1. VALIDATION CHECK: Verify if the target post actually exists
    IF NOT EXISTS (SELECT 1 FROM tbl_posts WHERE post_id = @p_post_id)
        BEGIN
            SELECT 'ERROR' AS [Status_Code], 'Post not found!' AS [Message];
            RETURN;
        END

    -- 2. PROCESS "LIKE ON" ACTION
    IF @p_action_type = 'LIKE'
        BEGIN
            -- Check if the user has already liked this post to prevent duplicate rows
            IF EXISTS (SELECT 1 FROM tbl_likes WHERE post_id = @p_post_id AND user_id = @p_user_id)
                BEGIN
                    SELECT 'WARNING' AS [Status_Code], 'User has already liked this post.' AS [Message];
                    RETURN;
                END

            -- Insert a new row into your likes table
            INSERT INTO tbl_likes (post_id, user_id)
            VALUES (@p_post_id, @p_user_id);

            SELECT 'SUCCESS' AS [Status_Code], 'Post liked successfully (Like On).' AS [Message];
            RETURN;
        END

        -- 3. PROCESS "LIKE OFF" (UNLIKE) ACTION
    ELSE IF @p_action_type = 'UNLIKE'
        BEGIN
            -- Check if the like record actually exists before trying to delete it
            IF NOT EXISTS (SELECT 1 FROM tbl_likes WHERE post_id = @p_post_id AND user_id = @p_user_id)
                BEGIN
                    SELECT 'WARNING' AS [Status_Code], 'Like record not found. Cannot unlike.' AS [Message];
                    RETURN;
                END

            -- Delete the row from your likes table
            DELETE FROM tbl_likes
            WHERE post_id = @p_post_id AND user_id = @p_user_id;

            SELECT 'SUCCESS' AS [Status_Code], 'Post unliked successfully (Like Off).' AS [Message];
            RETURN;
        END

        -- 4. CATCH INVALID ACTION TYPES
    ELSE
        BEGIN
            SELECT 'ERROR' AS [Status_Code], 'Invalid action type! Use standard values: ''LIKE'' or ''UNLIKE''.' AS [Message];
        END
END;
GO