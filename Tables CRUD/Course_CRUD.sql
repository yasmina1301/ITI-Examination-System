USE [ITISystem];
GO
/*
=====================================================
 Project Name : ITI Examination System
 Module       : Course Management
 Description  : CRUD Stored Procedures for Course Table
=====================================================
*/


/*=====================================================
  1. INSERT COURSE
=====================================================*/

CREATE OR ALTER PROCEDURE dbo.usp_InsertCourse
    @course_name NVARCHAR(255),
    @hours DECIMAL(10,2),
    @description NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @course_name IS NULL OR LTRIM(RTRIM(@course_name)) = ''
    BEGIN
        RAISERROR('Course name is required.', 16, 1);
        RETURN;
    END;

    IF @hours <= 0
    BEGIN
        RAISERROR('Course hours must be greater than zero.', 16, 1);
        RETURN;
    END;

    INSERT INTO dbo.Course
    (
        course_name,
        hours,
        description
    )
    VALUES
    (
        @course_name,
        @hours,
        @description
    );

    SELECT CAST(SCOPE_IDENTITY() AS INT) AS NewCourseID;
END;
GO


/*=====================================================
  2. SELECT COURSE
=====================================================*/

CREATE OR ALTER PROCEDURE dbo.usp_SelectCourse
    @course_id INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        course_id,
        course_name,
        hours,
        description
    FROM dbo.Course
    WHERE @course_id IS NULL
       OR course_id = @course_id
    ORDER BY course_id;
END;
GO


/*=====================================================
  3. UPDATE COURSE
=====================================================*/

CREATE OR ALTER PROCEDURE dbo.usp_UpdateCourse
    @course_id INT,
    @course_name NVARCHAR(255),
    @hours DECIMAL(10,2),
    @description NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.Course
        WHERE course_id = @course_id
    )
    BEGIN
        RAISERROR('Course does not exist.', 16, 1);
        RETURN;
    END;

    IF @course_name IS NULL OR LTRIM(RTRIM(@course_name)) = ''
    BEGIN
        RAISERROR('Course name is required.', 16, 1);
        RETURN;
    END;

    IF @hours <= 0
    BEGIN
        RAISERROR('Course hours must be greater than zero.', 16, 1);
        RETURN;
    END;

    UPDATE dbo.Course
    SET
        course_name = @course_name,
        hours = @hours,
        description = @description
    WHERE course_id = @course_id;

END;
GO


/*=====================================================
  4. DELETE COURSE
=====================================================*/

CREATE OR ALTER PROCEDURE dbo.usp_DeleteCourse
    @course_id INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.Course
        WHERE course_id = @course_id
    )
    BEGIN
        RAISERROR('Course does not exist.', 16, 1);
        RETURN;
    END;

    IF EXISTS
       (SELECT 1 FROM dbo.Topic
        WHERE course_id = @course_id)

       OR EXISTS
       (SELECT 1 FROM dbo.Question
        WHERE course_id = @course_id)

       OR EXISTS
       (SELECT 1 FROM dbo.Exam
        WHERE course_id = @course_id)

       OR EXISTS
       (SELECT 1 FROM dbo.StudentCourse
        WHERE course_id = @course_id)

       OR EXISTS
       (SELECT 1 FROM dbo.InstructorCourse
        WHERE course_id = @course_id)

       OR EXISTS
       (SELECT 1 FROM dbo.TrackCourse
        WHERE course_id = @course_id)

    BEGIN
        RAISERROR(
            'Cannot delete course because it is referenced by other records.',
            16,
            1
        );
        RETURN;
    END;

    DELETE FROM dbo.Course
    WHERE course_id = @course_id;

END;
GO





-- Add
EXEC dbo.usp_InsertCourse
    @course_name = N'C# Fundamentals',
    @hours = 30,
    @description = N'Introduction to C# programming';

-- Select all
EXEC dbo.usp_SelectCourse;

-- Select one
EXEC dbo.usp_SelectCourse @course_id = 1;

-- Update
EXEC dbo.usp_UpdateCourse
    @course_id = 1,
    @course_name = N'Advanced C#',
    @hours = 40,
    @description = N'Advanced programming concepts';

-- Delete (اختبريه على كورس غير مرتبط ببيانات)
EXEC dbo.usp_DeleteCourse @course_id = 2;
