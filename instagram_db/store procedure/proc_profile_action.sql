USE db_instagram;
GO

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'proc_profile_action') AND type in (N'P', N'PC'))
    DROP PROCEDURE proc_profile_action;
GO

CREATE PROCEDURE proc_profile_action
    @p_user_id INT,
    @p_username VARCHAR(50) = NULL,      -- All optional parameters default to NULL
    @p_full_name VARCHAR(100) = NULL,
    @p_bio VARCHAR(500) = NULL,
    @p_profile_pic_url VARCHAR(1000) = NULL,
    @p_password_hash  VARCHAR(1000) = NULL
AS
BEGIN
    SET NOCOUNT ON ;

    -- 1. INTEGRITY CHECK: Verify the targeted user account exists on disk
    IF NOT EXISTS (SELECT 1 FROM tbl_users WHERE user_id = @p_user_id)
    BEGIN
        SELECT 'ERROR' AS [Status_Code], 'User account does not exist.' AS [Message];
        RETURN;
    END

    -- 2. UNIQUE CONSTRAINT CHECK: If username is changing, ensure it isn't already taken by someone else
    IF (@p_username IS NOT NULL)
    BEGIN
        IF EXISTS (SELECT 1 FROM tbl_users WHERE username = @p_username AND user_id <> @p_user_id)
        BEGIN
            SELECT 'ERROR' AS [Status_Code], 'Username is already taken by another profile.' AS [Message];
            RETURN;
        END
    END

    -- 3. DEFENSIVE TRANSACTION UPDATE ENGINE
    -- ISNULL(Value, Alternative) acts as a protective shield for partial updates
    UPDATE tbl_users
    SET 
        username = ISNULL(@p_username, username),
        full_name = ISNULL(@p_full_name, full_name),
        bio = ISNULL(@p_bio, bio),
        profile_pic_url = ISNULL(@p_profile_pic_url, profile_pic_url),
        password_hash = ISNULL(@p_password_hash, password_hash),
        updated_at = GETDATE()
    WHERE user_id = @p_user_id;

    -- 4. RETURN REFRESHED ACCOUNT PROFILE DATA STATE
    SELECT 
        'SUCCESS' AS [Status_Code],
        'Profile updated successfully!' AS [Message],
        user_id,
        username,
        full_name,
        bio,
        profile_pic_url,
        updated_at
    FROM tbl_users
    WHERE user_id = @p_user_id;
END;
GO