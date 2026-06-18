USE db_instagram;
GO

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'proc_auth_signup') AND type in (N'P', N'PC'))
    DROP PROCEDURE proc_auth_signup;
GO

CREATE PROCEDURE proc_auth_signup
    @p_username VARCHAR(50),
    @p_mobile_or_email VARCHAR(100), -- 🌟 Combined input parameter
    @p_password_hash VARCHAR(255),
    @p_full_name VARCHAR(100),
    @p_dob DATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Check if the incoming strings are empty or just blank spaces
    IF LTRIM(RTRIM(@p_username)) = '' OR LTRIM(RTRIM(@p_password_hash)) = ''
        BEGIN
            SELECT 'ERROR' AS [Status_Code], 'Username and Password cannot be left blank!' AS [Message];
            RETURN;
        END

    -- 1. DYNAMIC INPUT PARSING
    -- Create temporary storage variables to sort the single input text line
    DECLARE @v_email VARCHAR(100) = NULL;
    DECLARE @v_phone VARCHAR(15) = NULL;

    -- If the string contains an '@' sign, treat it as an email address
    IF @p_mobile_or_email LIKE '%@%.%'
        BEGIN
            SET @v_email = @p_mobile_or_email;
        END
    ELSE
        BEGIN
            SET @v_phone = @p_mobile_or_email;
        END

    -- 2. SECURITY CHECKS: Check uniqueness across the active user matrix
    IF EXISTS (SELECT 1 FROM tbl_users WHERE username = @p_username)
        BEGIN
            SELECT 'ERROR' AS [Status_Code], 'Username is already taken!' AS [Message];
            RETURN;
        END

    -- If it's an email, verify it doesn't already exist in the Email_id column
    IF @v_email IS NOT NULL AND EXISTS (SELECT 1 FROM tbl_users WHERE Email_id = @v_email)
        BEGIN
            SELECT 'ERROR' AS [Status_Code], 'Email address is already registered!' AS [Message];
            RETURN;
        END

    -- If it's a phone number, verify it doesn't already exist in the phone_number column
    IF @v_phone IS NOT NULL AND EXISTS (SELECT 1 FROM tbl_users WHERE phone_number = @v_phone)
        BEGIN
            SELECT 'ERROR' AS [Status_Code], 'Mobile number is already registered!' AS [Message];
            RETURN;
        END

    -- 3. ENTERPRISE INSERTION TRANSACTION (Handles optional columns gracefully)
    INSERT INTO tbl_users (
        username,
        Email_id,
        phone_number,    -- 🌟 Added target database column
        password_hash,
        full_name,
        dob,
        account_status,
        created_at
    )
    VALUES (
               @p_username,
               @v_email,        -- Will insert the email string or NULL automatically
               @v_phone,        -- Will insert the phone string or NULL automatically
               @p_password_hash,
               @p_full_name,
               @p_dob,
               'ACTIVE',
               GETDATE()
           );

    -- 4. CONFIRMATION payload return for the React Frontend State Engine
    SELECT
        'SUCCESS' AS [Status_Code],
        'Account created successfully!' AS [Message],
        user_id,
        username,
        Email_id,
        phone_number,    -- 🌟 Returned to frontend state tracking cache
        full_name,
        account_status,
        dob,
        created_at
    FROM tbl_users
    WHERE user_id = SCOPE_IDENTITY();
END;
GO