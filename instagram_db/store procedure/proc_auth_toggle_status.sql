USE db_instagram;
GO

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'proc_auth_toggle_status') AND type in (N'P', N'PC'))
DROP PROCEDURE proc_auth_toggle_status;
GO

CREATE PROCEDURE proc_auth_toggle_status
    @p_user_id INT,
    @p_action VARCHAR(20) -- Accepts either 'activate' or 'deactivate'
AS
BEGIN
    SET NOCOUNT ON;

    -- 1. GLOBAL VALIDATION: Verify if the user profile actually exists first
    IF NOT EXISTS (SELECT 1 FROM tbl_users WHERE user_id = @p_user_id)
BEGIN
SELECT 'ERROR' AS [Status_Code], 'Target user profile identifier was not found.' AS [Message];
RETURN;
END

    -- 2. DEACTIVATE ACTION BRANCH
    IF @p_action = 'deactivate'
BEGIN
        -- Safety check: block if already frozen
        IF EXISTS (SELECT 1 FROM tbl_users WHERE user_id = @p_user_id AND account_status = 'deactivated')
BEGIN
SELECT 'ERROR' AS [Status_Code], 'This account is already deactivated.' AS [Message];
RETURN;
END

        -- Perform update
UPDATE tbl_users SET account_status = 'deactivated' WHERE user_id = @p_user_id;

SELECT 'SUCCESS' AS [Status_Code], 'Account has been successfully deactivated.' AS [Message], @p_user_id AS [user_id];
RETURN;
END

    -- 3. ACTIVATE ACTION BRANCH
    IF @p_action = 'activate'
BEGIN
        -- Safety check: block if already active
        IF EXISTS (SELECT 1 FROM tbl_users WHERE user_id = @p_user_id AND account_status = 'active')
BEGIN
SELECT 'ERROR' AS [Status_Code], 'This account is already active.' AS [Message];
RETURN;
END

        -- Perform update
UPDATE tbl_users SET account_status = 'active' WHERE user_id = @p_user_id;

SELECT 'SUCCESS' AS [Status_Code], 'Welcome back! Account has been successfully reactivated.' AS [Message], @p_user_id AS [user_id];
RETURN;
END

    -- 4. INVALID ACTION CATCH-ALL
SELECT 'ERROR' AS [Status_Code], 'Invalid action parameter. Use ''activate'' or ''deactivate''.' AS [Message];
END;
GO