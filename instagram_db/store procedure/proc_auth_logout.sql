USE db_instagram;
GO

-- 1. If this procedure already exists under this name, drop it so we can start fresh
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'proc_auth_logout') AND type in (N'P', N'PC'))
DROP PROCEDURE proc_auth_logout;
GO

-- 2. Create your official, clean logout procedure
CREATE PROCEDURE proc_auth_logout
    @p_user_id INT -- It accepts the user's ID to know who is signing out
AS
BEGIN
    SET NOCOUNT ON;

    -- VALIDATION CHECK: Verify if the user profile identifier actually exists in our table
    IF NOT EXISTS (SELECT 1 FROM tbl_users WHERE user_id = @p_user_id)
BEGIN
SELECT
    'ERROR' AS [Status_Code], 
            'Target user profile identifier was not found.' AS [Message];
RETURN;
END

    -- SUCCESS RESPONSE: Since token clearing happens on your React frontend, 
    -- we return a clean success confirmation row back to your C# API controller.
SELECT
    'SUCCESS' AS [Status_Code], 
        'successfully logout. Goodbye!' AS [Message],
        @p_user_id AS [user_id];
END;
GO