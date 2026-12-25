use ITISystem
-------------------------track course------------------------
------------------------select-------------------------
CREATE OR ALTER PROCEDURE sp_TrackCourse_Select
    @track_id INT = NULL,
    @course_id INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT track_id, course_id
    FROM dbo.TrackCourse
    WHERE
        (@track_id IS NULL OR track_id = @track_id)
        AND
        (@course_id IS NULL OR course_id = @course_id);
END;
----------------------insert-----------------------

CREATE OR ALTER PROCEDURE sp_TrackCourse_Insert
    @track_id INT,
    @course_id INT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.TrackCourse (track_id, course_id)
    VALUES (@track_id, @course_id);
END;
---------------------update-------------------

CREATE OR ALTER PROCEDURE sp_TrackCourse_Update
    @old_track_id INT,
    @old_course_id INT,
    @new_track_id INT,
    @new_course_id INT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo.TrackCourse
    SET
        track_id = @new_track_id,
        course_id = @new_course_id
    WHERE
        track_id = @old_track_id
        AND course_id = @old_course_id;
END;

-------------------------delete---------------------
CREATE OR ALTER PROCEDURE sp_TrackCourse_Delete
    @track_id INT,
    @course_id INT
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM dbo.TrackCourse
    WHERE
        track_id = @track_id
        AND course_id = @course_id;
END;

-- ------------------student course---------------------
---------------------select----------------------------
CREATE OR ALTER PROCEDURE sp_StudentCourse_Select
    @student_id INT = NULL,
    @course_id INT = NULL,
    @track_id INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT student_id, course_id, track_id
    FROM dbo.StudentCourse
    WHERE
        (@student_id IS NULL OR student_id = @student_id)
        AND
        (@course_id IS NULL OR course_id = @course_id)
        AND
        (@track_id IS NULL OR track_id = @track_id);
END;

-----------------------insert--------------------------
CREATE OR ALTER PROCEDURE dbo.sp_StudentCourse_Insert
    @track_id INT,
    @course_id INT,
    @student_id INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (
        SELECT 1
        FROM dbo.TrackCourse
        WHERE track_id = @track_id
          AND course_id = @course_id
    )
    BEGIN
        PRINT 'Course does not belong to this Track';
        RETURN;
    END;

    IF @student_id IS NOT NULL
    BEGIN
        IF NOT EXISTS (
            SELECT 1
            FROM dbo.Student
            WHERE student_id = @student_id
              AND track_id = @track_id
        )
        BEGIN
            PRINT 'Student does not belong to this Track';
            RETURN;
        END;

        INSERT INTO dbo.StudentCourse
            (student_id, track_id, course_id)
        SELECT @student_id, @track_id, @course_id
        WHERE NOT EXISTS (
            SELECT 1
            FROM dbo.StudentCourse
            WHERE student_id = @student_id
              AND course_id = @course_id
        );
    END
    ELSE
    BEGIN
        INSERT INTO dbo.StudentCourse
            (student_id, track_id, course_id)
        SELECT
            s.student_id, s.track_id, @course_id
        FROM dbo.Student s
        WHERE s.track_id = @track_id
          AND NOT EXISTS (
              SELECT 1
              FROM dbo.StudentCourse sc
              WHERE sc.student_id = s.student_id
                AND sc.course_id = @course_id
          );
    END;
END;
GO
-------------------------delete--------------------------
CREATE PROCEDURE dbo.sp_StudentCourse_Delete
    @track_id INT,
    @course_id INT,
    @student_id INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @student_id IS NOT NULL
    BEGIN
        DELETE FROM dbo.StudentCourse
        WHERE student_id = @student_id
          AND track_id = @track_id
          AND course_id = @course_id;
    END
    ELSE
    BEGIN
        DELETE FROM dbo.StudentCourse
        WHERE track_id = @track_id
          AND course_id = @course_id;
    END;
END;
GO


---------------------------question------------------------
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
