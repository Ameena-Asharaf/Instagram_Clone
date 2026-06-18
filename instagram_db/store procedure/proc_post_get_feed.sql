USE db_instagram;
GO

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'proc_get_post_feed') AND type in (N'P', N'PC'))
    DROP PROCEDURE proc_post_get_feed;
GO

CREATE PROCEDURE proc_post_get_feed
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        p.post_id AS PostId,
        p.user_id AS UserId,
        u.username AS Username,
        p.caption AS Caption,
        p.hide_likes AS HideLikes,
        p.allow_comments AS AllowComments,
        p.created_at AS CreatedAt,

        -- 📸 NEW COLUMNS: Fetching the media from the attachments table
        a.file_url AS FileUrl,
        a.file_type AS FileType

    FROM tbl_posts p
             INNER JOIN tbl_users u ON p.user_id = u.user_id
             LEFT JOIN tbl_attachments a ON p.post_id = a.post_id
    WHERE p.post_status = 'active'
    ORDER BY p.created_at DESC; -- Shows newest posts first!
END;
GO