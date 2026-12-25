--------------------------select-------------------------
CREATE PROCEDURE dbo.sp_Question_Select
    @question_id INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT *
    FROM dbo.Question
    WHERE @question_id IS NULL
       OR question_id = @question_id;
END;
GO

---------------------------insert-------------------------
CREATE OR ALTER PROCEDURE dbo.sp_Question_Insert
    @course_id INT,
    @question_text NVARCHAR(MAX),
    @question_type VARCHAR(10),
    @default_mark DECIMAL(9,2),
    @difficulty_level VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.Question
    (
        course_id,
        question_text,
        question_type,
        default_mark,
        difficulty_level
    )
    VALUES
    (
        @course_id,
        @question_text,
        @question_type,
        @default_mark,
        @difficulty_level
    );
END;
GO
----------------------update---------------------
CREATE OR ALTER PROCEDURE dbo.sp_Question_Update
    @question_id INT,
    @course_id INT = NULL,
    @question_text NVARCHAR(MAX) = NULL,
    @question_type VARCHAR(10) = NULL,
    @default_mark DECIMAL(9,2) = NULL,
    @difficulty_level VARCHAR(10) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    -- Check if the question exists
    IF NOT EXISTS (
        SELECT 1
        FROM dbo.Question
        WHERE question_id = @question_id
    )
    BEGIN
        PRINT 'Question not found';
        RETURN;
    END;

    -- Update only the provided columns
    UPDATE dbo.Question
    SET
        course_id = ISNULL(@course_id, course_id),
        question_text = ISNULL(@question_text, question_text),
        question_type = ISNULL(@question_type, question_type),
        default_mark = ISNULL(@default_mark, default_mark),
        difficulty_level = ISNULL(@difficulty_level, difficulty_level)
    WHERE question_id = @question_id;
END;
GO
--------------------------delete----------------------------
CREATE OR ALTER PROCEDURE dbo.sp_Question_Delete
    @question_id INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (
        SELECT 1
        FROM dbo.Question
        WHERE question_id = @question_id
    )
    BEGIN
        PRINT 'Question not found';
        RETURN;
    END;

    DELETE FROM dbo.Question
    WHERE question_id = @question_id;
END;
GO