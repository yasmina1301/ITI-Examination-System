USE [ITISystem]

-- USER procedures
CREATE OR ALTER PROCEDURE dbo.usp_User_Select
    @user_id int = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT user_id, user_name, password_hash, [role]
    FROM dbo.[User]
    WHERE @user_id IS NULL OR user_id = @user_id
    ORDER BY user_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_User_Insert
    @user_name nvarchar(100),
    @password_hash nvarchar(512) = NULL,
    @role varchar(12)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT dbo.[User] (user_name, password_hash, [role])
    VALUES (@user_name, @password_hash, @role);
    SELECT CONVERT(int, SCOPE_IDENTITY()) AS user_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_User_Update
    @user_id int,
    @user_name nvarchar(100),
    @password_hash nvarchar(512) = NULL,
    @role varchar(12)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.[User]
    SET user_name = @user_name,
        password_hash = @password_hash,
        [role] = @role
    WHERE user_id = @user_id;
    IF @@ROWCOUNT = 0
        THROW 51001, 'User ID was not found.', 1;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_User_Delete
    @user_id int
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM dbo.[User] WHERE user_id = @user_id;
    IF @@ROWCOUNT = 0
        THROW 51002, 'User ID was not found.', 1;
END;
GO

