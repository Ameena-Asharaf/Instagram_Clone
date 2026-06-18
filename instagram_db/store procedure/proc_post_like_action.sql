USE db_instagram;
GO

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'proc_post_like_action') AND type in (N'P', N'PC'))
    DROP PROCEDURE proc_post_like_action;
GO

CREATE PROCEDURE proc_post_like_action
    @p_post_id INT,
    @p_user_id INT,
    @p_action_type VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;

    -- 1. VALIDATION CHECK: Verify if the target post actually exists
    IF NOT EXISTS (SELECT 1 FROM tbl_posts WHERE post_id = @p_post_id)
        BEGIN
            SELECT 'ERROR' AS [Status_Code], 'Post not found!' AS [Message], '' AS [Current_Status];
            RETURN;
        END

    -- 2. PROCESS "LIKE ON" ACTION
    IF @p_action_type = 'LIKE'
        BEGIN
            IF EXISTS (SELECT 1 FROM tbl_likes WHERE post_id = @p_post_id AND user_id = @p_user_id)
                BEGIN
                    SELECT 'WARNING' AS [Status_Code], 'User has already liked this post.' AS [Message], 'LIKED' AS [Current_Status];
                    RETURN;
                END

            INSERT INTO tbl_likes (post_id, user_id)
            VALUES (@p_post_id, @p_user_id);

            -- 🌟 ENHANCEMENT: Added 'LIKED' status output for React
            SELECT 'SUCCESS' AS [Status_Code], 'Post liked successfully (Like On).' AS [Message], 'LIKED' AS [Current_Status];
            RETURN;
        END

        -- 3. PROCESS "LIKE OFF" (UNLIKE) ACTION
    ELSE IF @p_action_type = 'UNLIKE'
        BEGIN
            IF NOT EXISTS (SELECT 1 FROM tbl_likes WHERE post_id = @p_post_id AND user_id = @p_user_id)
                BEGIN
                    SELECT 'WARNING' AS [Status_Code], 'Like record not found. Cannot unlike.' AS [Message], 'UNLIKED' AS [Current_Status];
                    RETURN;
                END

            DELETE FROM tbl_likes
            WHERE post_id = @p_post_id AND user_id = @p_user_id;

            -- 🌟 ENHANCEMENT: Added 'UNLIKED' status output for React
            SELECT 'SUCCESS' AS [Status_Code], 'Post unliked successfully (Like Off).' AS [Message], 'UNLIKED' AS [Current_Status];
            RETURN;
        END

        -- 4. CATCH INVALID ACTION TYPES
    ELSE
        BEGIN
            SELECT 'ERROR' AS [Status_Code], 'Invalid action type! Use standard values: ''LIKE'' or ''UNLIKE''.' AS [Message], '' AS [Current_Status];
        END
END;
GO