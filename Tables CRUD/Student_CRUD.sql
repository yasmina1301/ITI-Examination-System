
USE [ITI];
GO

/*
=====================================================
 Project Name : ITI Examination System
 Module       : Student Management
 Description  : CRUD Stored Procedures for Student
=====================================================
*/


/*=====================================================
  1. INSERT STUDENT
=====================================================*/

CREATE OR ALTER PROCEDURE dbo.usp_InsertStudent
    @user_id INT,
    @user_role VARCHAR(12),
    @first_name NVARCHAR(100),
    @last_name NVARCHAR(150),
    @gender NVARCHAR(30),
    @birth_date DATE,
    @track_id INT,
    @email NVARCHAR(254),
    @phone NVARCHAR(40),
    @date_of_enrollment DATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Validate User
    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.[User]
        WHERE user_id = @user_id
          AND [role] = @user_role
    )
    BEGIN
        RAISERROR('User does not exist or role does not match.', 16, 1);
        RETURN;
    END;

    -- Validate Track
    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.Track
        WHERE track_id = @track_id
    )
    BEGIN
        RAISERROR('Track does not exist.', 16, 1);
        RETURN;
    END;

    -- Validate Required Names
    IF @first_name IS NULL OR LTRIM(RTRIM(@first_name)) = ''
       OR @last_name IS NULL OR LTRIM(RTRIM(@last_name)) = ''
    BEGIN
        RAISERROR('First name and last name are required.', 16, 1);
        RETURN;
    END;

    INSERT INTO dbo.Student
    (
        user_id,
        user_role,
        first_name,
        last_name,
        gender,
        birth_date,
        track_id,
        email,
        phone,
        date_of_enrollment
    )
    VALUES
    (
        @user_id,
        @user_role,
        @first_name,
        @last_name,
        @gender,
        @birth_date,
        @track_id,
        @email,
        @phone,
        @date_of_enrollment
    );

    SELECT CAST(SCOPE_IDENTITY() AS INT) AS NewStudentID;

END;
GO


/*=====================================================
  2. SELECT STUDENT
=====================================================*/

CREATE OR ALTER PROCEDURE dbo.usp_SelectStudent
    @student_id INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        student_id,
        user_id,
        user_role,
        first_name,
        last_name,
        gender,
        birth_date,
        track_id,
        email,
        phone,
        date_of_enrollment
    FROM dbo.Student
    WHERE @student_id IS NULL
       OR student_id = @student_id
    ORDER BY student_id;

END;
GO


/*=====================================================
  3. UPDATE STUDENT
=====================================================*/

CREATE OR ALTER PROCEDURE dbo.usp_UpdateStudent
    @student_id INT,
    @user_id INT,
    @user_role VARCHAR(12),
    @first_name NVARCHAR(100),
    @last_name NVARCHAR(150),
    @gender NVARCHAR(30),
    @birth_date DATE,
    @track_id INT,
    @email NVARCHAR(254),
    @phone NVARCHAR(40),
    @date_of_enrollment DATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Check Student
    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.Student
        WHERE student_id = @student_id
    )
    BEGIN
        RAISERROR('Student does not exist.', 16, 1);
        RETURN;
    END;

    -- Validate User
    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.[User]
        WHERE user_id = @user_id
          AND [role] = @user_role
    )
    BEGIN
        RAISERROR('User does not exist or role does not match.', 16, 1);
        RETURN;
    END;

    -- Validate Track
    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.Track
        WHERE track_id = @track_id
    )
    BEGIN
        RAISERROR('Track does not exist.', 16, 1);
        RETURN;
    END;

    -- Validate Required Names
    IF @first_name IS NULL OR LTRIM(RTRIM(@first_name)) = ''
       OR @last_name IS NULL OR LTRIM(RTRIM(@last_name)) = ''
    BEGIN
        RAISERROR('First name and last name are required.', 16, 1);
        RETURN;
    END;

    UPDATE dbo.Student
    SET
        user_id = @user_id,
        user_role = @user_role,
        first_name = @first_name,
        last_name = @last_name,
        gender = @gender,
        birth_date = @birth_date,
        track_id = @track_id,
        email = @email,
        phone = @phone,
        date_of_enrollment = @date_of_enrollment
    WHERE student_id = @student_id;

END;
GO


/*=====================================================
  4. DELETE STUDENT
=====================================================*/

CREATE OR ALTER PROCEDURE dbo.usp_DeleteStudent
    @student_id INT
AS
BEGIN
    SET NOCOUNT ON;

    -- Check Student
    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.Student
        WHERE student_id = @student_id
    )
    BEGIN
        RAISERROR('Student does not exist.', 16, 1);
        RETURN;
    END;

    -- Check Related Records
    IF EXISTS
    (
        SELECT 1
        FROM dbo.StudentCourse
        WHERE student_id = @student_id
    )
    OR EXISTS
    (
        SELECT 1
        FROM dbo.ExamAttempt
        WHERE student_id = @student_id
    )
    BEGIN
        RAISERROR(
            'Cannot delete student because related records exist.',
            16,
            1
        );
        RETURN;
    END;

    DELETE FROM dbo.Student
    WHERE student_id = @student_id;

END;
GO
