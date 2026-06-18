USE db_instagram;
GO

-- 1. Clean out any old version if it happens to exist
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'proc_auth_login') AND type in (N'P', N'PC'))
    DROP PROCEDURE proc_auth_login;
GO

-- 2. Create your official, secure login procedure
CREATE PROCEDURE proc_auth_login
    @p_login_credential VARCHAR(100), -- Accepts username OR email
    @p_password_hash VARCHAR(255)     -- Validates their password
AS
BEGIN
    SET NOCOUNT ON;
    IF LTRIM(RTRIM(@p_login_credential)) = '' OR LTRIM(RTRIM(@p_password_hash)) = ''
        BEGIN
            SELECT 'ERROR' AS [Status_Code], 'Username and Password cannot be left blank!' AS [Message];
            RETURN;
        END

    -- Check if user exists
    IF NOT EXISTS (SELECT 1 FROM tbl_users WHERE username = @p_login_credential OR Email_id = @p_login_credential)
        BEGIN
            SELECT 'ERROR' AS [Status_Code], 'Account not found! Please check your credentials.' AS [Message];
            RETURN;
        END

    -- Check if password matches
    IF NOT EXISTS (
        SELECT 1
        FROM tbl_users
        WHERE (username = @p_login_credential OR Email_id = @p_login_credential)
          AND password_hash = @p_password_hash
    )
        BEGIN
            SELECT 'ERROR' AS [Status_Code], 'Incorrect password! Please try again.' AS [Message];
            RETURN;
        END

    -- Return success payload if everything is perfect
    SELECT
        'SUCCESS' AS [Status_Code],
        'Login successful! Welcome back.' AS [Message],
        user_id,
        username,
        Email_id,
        account_status
    FROM tbl_users
    WHERE (username = @p_login_credential OR Email_id = @p_login_credential)
      AND password_hash = @p_password_hash;
END;
GO