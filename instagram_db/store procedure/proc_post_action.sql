USE db_instagram;
GO

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'proc_post_action') AND type in (N'P', N'PC'))
    DROP PROCEDURE proc_post_action;
GO

CREATE PROCEDURE proc_post_action
    @p_user_id       INT,
    @p_caption       NVARCHAR(500) = NULL,
    @p_hide_likes    BIT = 0,
    @p_allow_comments BIT = 1,
    @p_post_id       INT = NULL,
    @p_action        VARCHAR(20) = 'create',

    -- 📸 NEW PARAMETERS FOR ATTACHMENTS
    @p_file_url      VARCHAR(255) = NULL,
    @p_file_type     VARCHAR(20) = 'image'
AS
BEGIN
    SET NOCOUNT ON;

    -- =========================================================================
    -- ACTION 1: CREATE A POST (Upgraded with Attachments & Transactions)
    -- =========================================================================
    IF @p_action = 'create'
        BEGIN
            IF NOT EXISTS (SELECT 1 FROM tbl_users WHERE user_id = @p_user_id)
                BEGIN
                    SELECT 'ERROR' AS [Status_Code], 'Cannot create post. User profile not found.' AS [Message];
                    RETURN;
                END

            -- 🛡️ Start a safety shield for multi-table inserts
            BEGIN TRANSACTION;
            BEGIN TRY
                -- 1. Insert the main blueprint (the Post text and settings)
                INSERT INTO tbl_posts (user_id, caption, hide_likes, allow_comments, created_at, post_status)
                VALUES (@p_user_id, @p_caption, @p_hide_likes, @p_allow_comments, GETDATE(), 'active');

                -- 2. Catch the brand new post_id that SQL just generated!
                DECLARE @new_post_id INT;
                SET @new_post_id = SCOPE_IDENTITY();

                -- 3. If an image URL was provided, link it to the new post
                IF @p_file_url IS NOT NULL
                    BEGIN
                        INSERT INTO attachments_table (post_id, file_url, file_type, created_at)
                        VALUES (@new_post_id, @p_file_url, @p_file_type, GETDATE());
                    END

                -- 🔓 Everything worked perfectly. Save it all permanently!
                COMMIT TRANSACTION;

                SELECT 'SUCCESS' AS [Status_Code], 'Post and attachment published successfully!' AS [Message], CAST(@new_post_id AS INT) AS [Target_Post_Id];
            END TRY
            BEGIN CATCH
                -- 🚨 Something crashed! Undo everything so data stays clean.
                ROLLBACK TRANSACTION;
                SELECT 'ERROR' AS [Status_Code], ERROR_MESSAGE() AS [Message];
            END CATCH

            RETURN;
        END

    -- =========================================================================
    -- ACTION 2: UPDATE A POST
    -- =========================================================================
    IF @p_action = 'update'
        BEGIN
            IF NOT EXISTS (SELECT 1 FROM tbl_posts WHERE post_id = @p_post_id)
                BEGIN
                    SELECT 'ERROR' AS [Status_Code], 'Post not found.' AS [Message];
                    RETURN;
                END

            IF NOT EXISTS (SELECT 1 FROM tbl_posts WHERE post_id = @p_post_id AND user_id = @p_user_id)
                BEGIN
                    SELECT 'ERROR' AS [Status_Code], 'Access denied. You can only edit your own posts.' AS [Message];
                    RETURN;
                END

            UPDATE tbl_posts
            SET caption = @p_caption, hide_likes = @p_hide_likes, allow_comments = @p_allow_comments
            WHERE post_id = @p_post_id;

            SELECT 'SUCCESS' AS [Status_Code], 'Post updated successfully!' AS [Message], CAST(@p_post_id AS INT) AS [Target_Post_Id];
            RETURN;
        END

    -- =========================================================================
    -- ACTION 3: ARCHIVE A POST
    -- =========================================================================
    IF @p_action = 'archive'
        BEGIN
            IF NOT EXISTS (SELECT 1 FROM tbl_posts WHERE post_id = @p_post_id AND user_id = @p_user_id)
                BEGIN
                    SELECT 'ERROR' AS [Status_Code], 'Access denied or post not found.' AS [Message];
                    RETURN;
                END

            UPDATE tbl_posts SET post_status = 'archived' WHERE post_id = @p_post_id;
            SELECT 'SUCCESS' AS [Status_Code], 'Post moved to archives!' AS [Message], @p_post_id AS [Target_Post_Id];
            RETURN;
        END

    -- =========================================================================
    -- ACTION 4: UNARCHIVE A POST 
    -- =========================================================================
    IF @p_action = 'unarchive'
        BEGIN
            IF NOT EXISTS (SELECT 1 FROM tbl_posts WHERE post_id = @p_post_id AND user_id = @p_user_id)
                BEGIN
                    SELECT 'ERROR' AS [Status_Code], 'Access denied or post not found.' AS [Message];
                    RETURN;
                END

            UPDATE tbl_posts SET post_status = 'active' WHERE post_id = @p_post_id;
            SELECT 'SUCCESS' AS [Status_Code], 'Post restored to feed!' AS [Message], @p_post_id AS [Target_Post_Id];
            RETURN;
        END

    -- =========================================================================
    -- ACTION 5: DELETE A POST (Upgraded with Attachment cascades)
    -- =========================================================================
    IF @p_action = 'delete'
        BEGIN
            IF NOT EXISTS (SELECT 1 FROM tbl_posts WHERE post_id = @p_post_id AND user_id = @p_user_id)
                BEGIN
                    SELECT 'ERROR' AS [Status_Code], 'Access denied or post not found.' AS [Message];
                    RETURN;
                END

            BEGIN TRANSACTION;
            BEGIN TRY
                -- Sweep away all child records to satisfy Foreign Key constraints!
                DELETE FROM attachments_table WHERE post_id = @p_post_id; -- 📸 DELETE ATTACHMENTS FIRST
                DELETE FROM tbl_comments WHERE post_id = @p_post_id;
                DELETE FROM tbl_likes WHERE post_id = @p_post_id;

                -- Safely drop the parent post row
                DELETE FROM tbl_posts WHERE post_id = @p_post_id;

                COMMIT TRANSACTION;
                SELECT 'SUCCESS' AS [Status_Code], 'Post and all media/comments permanently deleted.' AS [Message], @p_post_id AS [Target_Post_Id];
            END TRY
            BEGIN CATCH
                ROLLBACK TRANSACTION;
                SELECT 'ERROR' AS [Status_Code], ERROR_MESSAGE() AS [Message];
            END CATCH

            RETURN;
        END

    SELECT 'ERROR' AS [Status_Code], 'Invalid action parameter string provided.' AS [Message];
END;
GO