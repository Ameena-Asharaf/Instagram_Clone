USE db_instagram;
GO

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'proc_post_comment_action') AND type in (N'P', N'PC'))
    DROP PROCEDURE proc_post_comment_action;
GO

CREATE PROCEDURE proc_post_comment_action
    @p_user_id           INT = NULL,
    @p_post_id           INT,
    @p_comment_text      VARCHAR(500) = NULL,
    @p_comment_id        INT = NULL,
    @p_parent_comment_id INT = NULL,
    @p_action            VARCHAR(20) = 'add'
AS
BEGIN
    SET NOCOUNT ON;

    -- =========================================================================
    -- ACTION 1: ADD A COMMENT OR REPLY
    -- =========================================================================
    IF @p_action = 'add'
        BEGIN
            IF NOT EXISTS (SELECT 1 FROM tbl_posts WHERE post_id = @p_post_id AND allow_comments = 1 AND post_status = 'active')
                BEGIN
                    SELECT 'ERROR' AS [Status_Code], 'Cannot add comment. Post not found or comments are disabled.' AS [Message], CAST(NULL AS INT) AS [Target_Comment_Id];
                    RETURN;
                END

            IF @p_parent_comment_id IS NOT NULL
                BEGIN
                    IF NOT EXISTS (SELECT 1 FROM tbl_comments WHERE comment_id = @p_parent_comment_id AND post_id = @p_post_id)
                        BEGIN
                            SELECT 'ERROR' AS [Status_Code], 'Cannot reply. Parent comment not found on this post.' AS [Message], CAST(NULL AS INT) AS [Target_Comment_Id];
                            RETURN;
                        END
                END

            INSERT INTO tbl_comments (post_id, user_id, parent_comment_id, comment_text, created_at, updated_at)
            VALUES (@p_post_id, @p_user_id, @p_parent_comment_id, @p_comment_text, GETDATE(), GETDATE());

            -- 🌟 FIX: Unified column name and applied explicit INT casting
            SELECT 'SUCCESS' AS [Status_Code], 'Comment published successfully!' AS [Message], CAST(SCOPE_IDENTITY() AS INT) AS [Target_Comment_Id];
            RETURN;
        END

    -- =========================================================================
    -- ACTION 2: UPDATE/EDIT A COMMENT
    -- =========================================================================
    IF @p_action = 'update'
        BEGIN
            IF NOT EXISTS (SELECT 1 FROM tbl_comments WHERE comment_id = @p_comment_id)
                BEGIN
                    SELECT 'ERROR' AS [Status_Code], 'Comment not found.' AS [Message], CAST(NULL AS INT) AS [Target_Comment_Id];
                    RETURN;
                END

            IF NOT EXISTS (SELECT 1 FROM tbl_comments WHERE comment_id = @p_comment_id AND user_id = @p_user_id)
                BEGIN
                    SELECT 'ERROR' AS [Status_Code], 'Access denied. You can only edit your own comments.' AS [Message], CAST(NULL AS INT) AS [Target_Comment_Id];
                    RETURN;
                END

            UPDATE tbl_comments
            SET comment_text = @p_comment_text, updated_at = GETDATE()
            WHERE comment_id = @p_comment_id;

            -- 🌟 FIX: Uses matching uniform column name
            SELECT 'SUCCESS' AS [Status_Code], 'Comment updated successfully!' AS [Message], CAST(@p_comment_id AS INT) AS [Target_Comment_Id];
            RETURN;
        END

    -- =========================================================================
    -- ACTION 3: DELETE A COMMENT
    -- =========================================================================
    IF @p_action = 'delete'
        BEGIN
            IF NOT EXISTS (SELECT 1 FROM tbl_comments WHERE comment_id = @p_comment_id)
                BEGIN
                    SELECT 'ERROR' AS [Status_Code], 'Comment not found.' AS [Message], CAST(NULL AS INT) AS [Target_Comment_Id];
                    RETURN;
                END

            IF NOT EXISTS (
                SELECT 1 FROM tbl_comments c
                                  INNER JOIN tbl_posts p ON c.post_id = p.post_id
                WHERE c.comment_id = @p_comment_id AND (c.user_id = @p_user_id OR p.user_id = @p_user_id)
            )
                BEGIN
                    SELECT 'ERROR' AS [Status_Code], 'Access denied. You cannot delete this comment.' AS [Message], CAST(NULL AS INT) AS [Target_Comment_Id];
                    RETURN;
                END

            DELETE FROM tbl_comments WHERE parent_comment_id = @p_comment_id;
            DELETE FROM tbl_comments WHERE comment_id = @p_comment_id;

            -- 🌟 FIX: Added placeholder target column to prevent C# mapping failures
            SELECT 'SUCCESS' AS [Status_Code], 'Comment deleted successfully!' AS [Message], CAST(@p_comment_id AS INT) AS [Target_Comment_Id];
            RETURN;
        END

    -- =========================================================================
    -- ACTION 4: VIEW COMMENTS
    -- =========================================================================
    IF @p_action = 'view'
        BEGIN
            SELECT
                c.comment_id        AS [CommentId],
                c.parent_comment_id AS [ParentCommentId],
                c.comment_text      AS [CommentText],
                c.created_at        AS [CreatedAt],
                c.updated_at        AS [UpdatedAt],
                u.user_id           AS [UserId],
                u.username          AS [Username]
            FROM tbl_comments c
                     INNER JOIN tbl_users u ON c.user_id = u.user_id
            WHERE c.post_id = @p_post_id
            ORDER BY ISNULL(c.parent_comment_id, c.comment_id) ASC, c.created_at ASC;
            RETURN;
        END
END;
GO