```sql
USE [ITISystem];
GO

-- USER SELECT
CREATE OR ALTER PROCEDURE dbo.usp_User_Select
    @user_id INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        user_id,
        user_name,
        [role]
    FROM dbo.[User]
    WHERE @user_id IS NULL OR user_id = @user_id
    ORDER BY user_id;
END;
GO


-- USER INSERT
CREATE OR ALTER PROCEDURE dbo.usp_User_Insert
    @user_name NVARCHAR(100),
    @password_hash NVARCHAR(512) = NULL,
    @role VARCHAR(12)
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.[User]
        (user_name, password_hash, [role])
    VALUES
        (@user_name, @password_hash, @role);

    SELECT CONVERT(INT, SCOPE_IDENTITY()) AS user_id;
END;
GO


-- USER UPDATE
CREATE OR ALTER PROCEDURE dbo.usp_User_Update
    @user_id INT,
    @user_name NVARCHAR(100),
    @password_hash NVARCHAR(512) = NULL,
    @role VARCHAR(12)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo.[User]
    SET
        user_name = @user_name,
        password_hash = COALESCE(@password_hash, password_hash),
        [role] = @role
    WHERE user_id = @user_id;

    IF @@ROWCOUNT = 0
        THROW 51001, 'User ID was not found.', 1;
END;
GO


-- USER DELETE
CREATE OR ALTER PROCEDURE dbo.usp_User_Delete
    @user_id INT
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM dbo.[User]
    WHERE user_id = @user_id;

    IF @@ROWCOUNT = 0
        THROW 51002, 'User ID was not found.', 1;
END;
GO
```
