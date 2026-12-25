/* ========== INSERT ==========
   course_id is taken from the exam.
   question_mark defaults to the question's default_mark.
   ============================ */
CREATE OR ALTER PROCEDURE dbo.SPExamQuestion_Insert
    @exam_id       int,
    @question_id   int,
    @question_mark decimal(9,2) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @course_id int =
            (SELECT course_id FROM dbo.Exam WHERE exam_id = @exam_id);

        IF @course_id IS NULL
            THROW 53001, N'Exam not found.', 1;

        IF EXISTS (SELECT 1 FROM dbo.ExamAttempt WITH (UPDLOCK, HOLDLOCK)
                   WHERE exam_id = @exam_id)
            THROW 53002, N'Cannot change an exam that already has attempts.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.Question
                       WHERE question_id = @question_id AND course_id = @course_id)
            THROW 53003, N'Question not found in this exam''s course.', 1;

        IF EXISTS (SELECT 1 FROM dbo.ExamQuestion
                   WHERE exam_id = @exam_id AND question_id = @question_id)
            THROW 53004, N'Question is already in this exam.', 1;

        IF @question_mark IS NULL
            SELECT @question_mark = default_mark
            FROM dbo.Question WHERE question_id = @question_id;

        IF @question_mark <= 0
            THROW 53005, N'Mark must be greater than zero.', 1;

        INSERT INTO dbo.ExamQuestion (exam_id, question_id, course_id, question_mark)
        VALUES (@exam_id, @question_id, @course_id, @question_mark);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

/* ========== UPDATE (mark only) ========== */
CREATE OR ALTER PROCEDURE dbo.SPExamQuestion_Update
    @exam_id       int,
    @question_id   int,
    @question_mark decimal(9,2)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF EXISTS (SELECT 1 FROM dbo.ExamAttempt WITH (UPDLOCK, HOLDLOCK)
                   WHERE exam_id = @exam_id)
            THROW 53002, N'Cannot change an exam that already has attempts.', 1;

        IF @question_mark IS NULL OR @question_mark <= 0
            THROW 53005, N'Mark must be greater than zero.', 1;

        UPDATE dbo.ExamQuestion
        SET question_mark = @question_mark
        WHERE exam_id = @exam_id AND question_id = @question_id;

        IF @@ROWCOUNT = 0
            THROW 53006, N'This question is not in this exam.', 1;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

/* ========== DELETE ========== */
CREATE OR ALTER PROCEDURE dbo.SPExamQuestion_Delete
    @exam_id     int,
    @question_id int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF EXISTS (SELECT 1 FROM dbo.ExamAttempt WITH (UPDLOCK, HOLDLOCK)
                   WHERE exam_id = @exam_id)
            THROW 53002, N'Cannot change an exam that already has attempts.', 1;

        DELETE FROM dbo.ExamQuestion
        WHERE exam_id = @exam_id AND question_id = @question_id;

        IF @@ROWCOUNT = 0
            THROW 53006, N'This question is not in this exam.', 1;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

/* ========== SELECT (all, by exam, or one question) ========== */
CREATE OR ALTER PROCEDURE dbo.SPExamQuestion_Select
    @exam_id     int = NULL,
    @question_id int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT eq.exam_id, e.exam_name, eq.question_id, q.question_text,
           q.question_type, q.difficulty_level, eq.course_id, eq.question_mark
    FROM dbo.ExamQuestion AS eq
    JOIN dbo.Exam     AS e ON e.exam_id     = eq.exam_id
    JOIN dbo.Question AS q ON q.question_id = eq.question_id
    WHERE (@exam_id     IS NULL OR eq.exam_id     = @exam_id)
      AND (@question_id IS NULL OR eq.question_id = @question_id)
    ORDER BY eq.exam_id, eq.question_id
    OPTION (RECOMPILE);
END;
GO



EXEC dbo.SPExamQuestion_Insert @exam_id = 5, @question_id = 4;
EXEC dbo.SPExamQuestion_Select;

EXEC dbo.SPExamQuestion_Delete @exam_id = 5, @question_id = 2;
EXEC dbo.SPExamQuestion_Delete @exam_id = 5, @question_id = 4;
