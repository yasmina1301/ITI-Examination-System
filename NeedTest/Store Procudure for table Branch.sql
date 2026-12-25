USE [ITISystem];
GO

-- BRANCH procedures
CREATE OR ALTER PROCEDURE dbo.usp_Branch_Select
    @branch_id int = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT branch_id, branch_name, city, [address], phone
    FROM dbo.Branch
    WHERE @branch_id IS NULL OR branch_id = @branch_id
    ORDER BY branch_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Branch_Insert
    @branch_name nvarchar(150),
    @city nvarchar(100) = NULL,
    @address nvarchar(300) = NULL,
    @phone nvarchar(40) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT dbo.Branch (branch_name, city, [address], phone)
    VALUES (@branch_name, @city, @address, @phone);
    SELECT CONVERT(int, SCOPE_IDENTITY()) AS branch_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Branch_Update
    @branch_id int,
    @branch_name nvarchar(150),
    @city nvarchar(100) = NULL,
    @address nvarchar(300) = NULL,
    @phone nvarchar(40) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Branch
    SET branch_name = @branch_name,
        city = @city,
        [address] = @address,
        phone = @phone
    WHERE branch_id = @branch_id;
    IF @@ROWCOUNT = 0
        THROW 51003, 'Branch ID was not found.', 1;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Branch_Delete
    @branch_id int
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM dbo.Branch WHERE branch_id = @branch_id;
    IF @@ROWCOUNT = 0
        THROW 51004, 'Branch ID was not found.', 1;
END;
GO
