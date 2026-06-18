USE db_instagram;
GO

-- Drop if it already exists
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'proc_profile_request_action') AND type in (N'P', N'PC'))
DROP PROCEDURE proc_profile_request_action;
GO

CREATE PROCEDURE proc_profile_request_action
    @p_actor_id INT,           -- The ID of the user clicking the button
    @p_target_id INT,          -- The ID of the other user involved
    @p_action_type VARCHAR(20) -- 'SEND', 'ACCEPT', 'REJECT', 'CANCEL'
AS
BEGIN
    SET NOCOUNT ON ;

    -- 1. BASELINE VALIDATION
    IF @p_actor_id = @p_target_id
BEGIN
SELECT 'ERROR' AS [Status_Code], 'You cannot follow yourself!' AS [Message];
RETURN;
END

    IF NOT EXISTS (SELECT 1 FROM tbl_users WHERE user_id = @p_actor_id) OR 
       NOT EXISTS (SELECT 1 FROM tbl_users WHERE user_id = @p_target_id)
BEGIN
SELECT 'ERROR' AS [Status_Code], 'One or both users do not exist.' AS [Message];
RETURN;
END

    -- ==========================================
    -- ACTION 1: SEND FOLLOW REQUEST
    -- ==========================================
    IF @p_action_type = 'SEND'
BEGIN
        -- Check if a request or follow already exists
        IF EXISTS (SELECT 1 FROM tbl_follows WHERE follower_id = @p_actor_id AND following_id = @p_target_id)
BEGIN
SELECT 'WARNING' AS [Status_Code], 'You have already requested or followed this user.' AS [Message];
RETURN;
END

        -- Check if the target user is private or public
        DECLARE @is_private BIT;
SELECT @is_private = is_private FROM tbl_users WHERE user_id = @p_target_id;

IF @is_private = 1
BEGIN
            -- Target is Private: Status is 'pending'
INSERT INTO tbl_follows (follower_id, following_id, status)
VALUES (@p_actor_id, @p_target_id, 'pending');
SELECT 'SUCCESS' AS [Status_Code], 'Follow request sent to private account.' AS [Message];
END
ELSE
BEGIN
            -- Target is Public: Status bypasses pending and goes straight to 'accepted'
INSERT INTO tbl_follows (follower_id, following_id, status)
VALUES (@p_actor_id, @p_target_id, 'accepted');
SELECT 'SUCCESS' AS [Status_Code], 'You are now following this public account.' AS [Message];
END
        RETURN;
END

    -- ==========================================
    -- ACTION 2: ACCEPT FOLLOW REQUEST
    -- ==========================================
ELSE IF @p_action_type = 'ACCEPT'
BEGIN
        -- In this case, the Target sent it, and the Actor is receiving/accepting it
        IF NOT EXISTS (SELECT 1 FROM tbl_follows WHERE follower_id = @p_target_id AND following_id = @p_actor_id AND status = 'pending')
BEGIN
SELECT 'ERROR' AS [Status_Code], 'No pending request found to accept.' AS [Message];
RETURN;
END

UPDATE tbl_follows
SET status = 'accepted'
WHERE follower_id = @p_target_id AND following_id = @p_actor_id;

SELECT 'SUCCESS' AS [Status_Code], 'Follow request accepted.' AS [Message];
RETURN;
END

    -- ==========================================
    -- ACTION 3: REJECT FOLLOW REQUEST
    -- ==========================================
ELSE IF @p_action_type = 'REJECT'
BEGIN
        -- Target sent it, Actor is receiving/rejecting it
        IF NOT EXISTS (SELECT 1 FROM tbl_follows WHERE follower_id = @p_target_id AND following_id = @p_actor_id AND status = 'pending')
BEGIN
SELECT 'ERROR' AS [Status_Code], 'No pending request found to reject.' AS [Message];
RETURN;
END

DELETE FROM tbl_follows
WHERE follower_id = @p_target_id AND following_id = @p_actor_id AND status = 'pending';

SELECT 'SUCCESS' AS [Status_Code], 'Follow request rejected and deleted.' AS [Message];
RETURN;
END

    -- =========================================================================
    -- ACTION 4: CANCEL / UNFOLLOW / REMOVE FOLLOWER (UPGRADED)
    -- =========================================================================
ELSE IF @p_action_type = 'CANCEL'
    BEGIN
        -- Safety Validation: Check if ANY relationship exists between these two users
        IF NOT EXISTS (
            SELECT 1 FROM tbl_follows
            WHERE (follower_id = @p_actor_id AND following_id = @p_target_id) -- Actor is unfollowing Target
               OR (follower_id = @p_target_id AND following_id = @p_actor_id) -- Actor is removing Target as a follower
        )
            BEGIN
                SELECT 'ERROR' AS [Status_Code], 'No active follow relationship or request found.' AS [Message];
                RETURN;
            END

        -- Delete the connection row regardless of who initiated the button click
        DELETE FROM tbl_follows
        WHERE (follower_id = @p_actor_id AND following_id = @p_target_id)
           OR (follower_id = @p_target_id AND following_id = @p_actor_id);

        SELECT 'SUCCESS' AS [Status_Code], 'Relationship record successfully removed from the platform.' AS [Message];
        RETURN;
    END
    -- ==========================================
    -- CATCH INVALID ACTIONS
    -- ==========================================
ELSE
BEGIN
SELECT 'ERROR' AS [Status_Code], 'Invalid action type. Use: SEND, ACCEPT, REJECT, or CANCEL.' AS [Message];
END
END;
GO