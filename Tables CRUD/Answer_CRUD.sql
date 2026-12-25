
/*==============================================================
    ITI Examination System
    Answer CRUD Stored Procedures

    1. usp_InsertAnswer
    2. usp_SelectAnswer
    3. usp_UpdateAnswer
    4. usp_DeleteAnswer

    Grading is performed only by usp_GradeExam
==============================================================*/

USE [ITISystem];
GO

/*==============================================================
    1. INSERT ANSWER
==============================================================*/

CREATE OR ALTER PROCEDURE dbo.usp_InsertAnswer
    @attempt_id INT,
    @question_id INT,
    @exam_id INT,
    @choice_id INT
AS
BEGIN
    SET NOCOUNT ON;

    -- Validate active attempt
    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.ExamAttempt
        WHERE attempt_id = @attempt_id
          AND exam_id = @exam_id
          AND attempt_status = 'InProgress'
    )
        THROW 50020, 'Invalid or inactive exam attempt.', 1;

    -- Validate question
    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.ExamQuestion
        WHERE exam_id = @exam_id
          AND question_id = @question_id
    )
        THROW 50021, 'Question does not belong to this exam.', 1;

    -- Validate choice
    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.Choice
        WHERE choice_id = @choice_id
          AND question_id = @question_id
    )
        THROW 50022, 'Choice does not belong to this question.', 1;

    -- Prevent duplicate answers
    IF EXISTS
    (
        SELECT 1
        FROM dbo.Answer
        WHERE attempt_id = @attempt_id
          AND question_id = @question_id
    )
        THROW 50023, 'An answer already exists for this question.', 1;

    -- Insert answer without grading
    INSERT INTO dbo.Answer
    (
        attempt_id,
        question_id,
        exam_id,
        choice_id,
        mark
    )
    VALUES
    (
        @attempt_id,
        @question_id,
        @exam_id,
        @choice_id,
        0
    );
END;
GO


/*==============================================================
    2. SELECT ANSWERS
==============================================================*/

CREATE OR ALTER PROCEDURE dbo.usp_SelectAnswer
    @attempt_id INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        A.attempt_id,
        A.exam_id,
        A.question_id,
        Q.question_text,
        Q.question_type,
        A.choice_id,
        C.choice_text,
        A.mark
    FROM dbo.Answer AS A
    INNER JOIN dbo.Question AS Q
        ON A.question_id = Q.question_id
    INNER JOIN dbo.Choice AS C
        ON A.choice_id = C.choice_id
       AND A.question_id = C.question_id
    WHERE A.attempt_id = @attempt_id
    ORDER BY A.question_id;
END;
GO


/*==============================================================
    3. UPDATE ANSWER
==============================================================*/

CREATE OR ALTER PROCEDURE dbo.usp_UpdateAnswer
    @attempt_id INT,
    @question_id INT,
    @choice_id INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @ExamID INT;

    -- Get exam ID and validate active attempt
    SELECT @ExamID = exam_id
    FROM dbo.ExamAttempt
    WHERE attempt_id = @attempt_id
      AND attempt_status = 'InProgress';

    IF @ExamID IS NULL
        THROW 50024, 'Invalid or inactive exam attempt.', 1;

    -- Validate question
    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.ExamQuestion
        WHERE exam_id = @ExamID
          AND question_id = @question_id
    )
        THROW 50025, 'Question does not belong to this exam.', 1;

    -- Validate choice
    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.Choice
        WHERE choice_id = @choice_id
          AND question_id = @question_id
    )
        THROW 50026, 'Choice does not belong to this question.', 1;

    -- Check existing answer
    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.Answer
        WHERE attempt_id = @attempt_id
          AND question_id = @question_id
    )
        THROW 50027, 'Answer does not exist.', 1;

    -- Update selected choice without grading
    UPDATE dbo.Answer
    SET
        choice_id = @choice_id,
        mark = 0
    WHERE attempt_id = @attempt_id
      AND question_id = @question_id;
END;
GO


/*==============================================================
    4. DELETE ANSWER
==============================================================*/

CREATE OR ALTER PROCEDURE dbo.usp_DeleteAnswer
    @attempt_id INT,
    @question_id INT
AS
BEGIN
    SET NOCOUNT ON;

    -- Validate active attempt
    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.ExamAttempt
        WHERE attempt_id = @attempt_id
          AND attempt_status = 'InProgress'
    )
        THROW 50028, 'Invalid or inactive exam attempt.', 1;

    -- Check answer existence
    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.Answer
        WHERE attempt_id = @attempt_id
          AND question_id = @question_id
    )
        THROW 50029, 'Answer does not exist.', 1;

    DELETE FROM dbo.Answer
    WHERE attempt_id = @attempt_id
      AND question_id = @question_id;
END;
GO
