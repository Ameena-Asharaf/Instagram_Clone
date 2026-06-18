USE db_instagram;
GO

-- If this procedure already exists, drop it so we can start fresh
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'proc_post_comment_control_action') AND type in (N'P', N'PC'))
DROP PROCEDURE proc_post_comment_control_action;
GO

CREATE PROCEDURE proc_post_comment_control_action
    @p_post_id INT,               -- The ID of the post being commented on
    @p_user_id INT,               -- The ID of the user writing/deleting the comment
    @p_comment_id INT = NULL,     -- Only needed for 'COMMENT_OFF' to know which comment to delete
    @p_comment_text VARCHAR(1000) = NULL, -- Only needed for 'COMMENT_ON'
    @p_action_type VARCHAR(15)    -- Pass 'COMMENT_ON' or 'COMMENT_OFF'
AS
BEGIN
    SET NOCOUNT ON ;

    -- 1. VALIDATION CHECK: Verify if the target post actually exists first
    IF NOT EXISTS (SELECT 1 FROM tbl_posts WHERE post_id = @p_post_id)
BEGIN
SELECT 'ERROR' AS [Status_Code], 'Post not found! Cannot process comment action.' AS [Message];
RETURN;
END

    -- 2. PROCESS "COMMENT ON" (Adding a brand new comment)
    IF @p_action_type = 'COMMENT_ON'
BEGIN
        -- Safety check: Make sure they didn't send an empty comment
        IF @p_comment_text IS NULL OR TRIM(@p_comment_text) = ''
BEGIN
SELECT 'ERROR' AS [Status_Code], 'Comment text cannot be empty!' AS [Message];
RETURN;
END

        -- Insert the comment into your comments table
INSERT INTO tbl_comments (post_id, user_id, comment_text, created_at)
VALUES (@p_post_id, @p_user_id, @p_comment_text, GETDATE());

SELECT 'SUCCESS' AS [Status_Code], 'Comment posted successfully (Comment On).' AS [Message];
RETURN;
END

    -- 3. PROCESS "COMMENT OFF" (Deleting an existing comment)
ELSE IF @p_action_type = 'COMMENT_OFF'
BEGIN
        -- Safety check: Make sure a comment ID was actually provided to delete
        IF @p_comment_id IS NULL
BEGIN
SELECT 'ERROR' AS [Status_Code], 'Comment ID is required to delete a comment!' AS [Message];
RETURN;
END

        -- Check if the comment actually exists and belongs to this post/user
        -- Note: This also stops users from maliciously deleting someone else's comment!
        IF NOT EXISTS (SELECT 1 FROM tbl_comments WHERE comment_id = @p_comment_id AND post_id = @p_post_id AND user_id = @p_user_id)
BEGIN
SELECT 'WARNING' AS [Status_Code], 'Comment not found or you do not have permission to delete it.' AS [Message];
RETURN;
END

        -- Delete the row from your comments table
DELETE FROM tbl_comments
WHERE comment_id = @p_comment_id;

SELECT 'SUCCESS' AS [Status_Code], 'Comment deleted successfully (Comment Off).' AS [Message];
RETURN;
END

    -- 4. CATCH INVALID ACTION TYPES
ELSE
BEGIN
SELECT 'ERROR' AS [Status_Code], 'Invalid action type! Use: ''COMMENT_ON'' or ''COMMENT_OFF''.' AS [Message];
END
END;
GO