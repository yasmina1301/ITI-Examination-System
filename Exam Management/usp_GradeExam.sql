
/*==============================================================
    File Name    : usp_GradeExam.sql
    Object Name  : dbo.usp_GradeExam
    Object Type  : Stored Procedure

    Description  :
        Grades a student's submitted exam attempt.
        Calculates marks for submitted answers and
        calculates the student's final score.

    Parameters   :
        @AttemptID : The ID of the student's exam attempt.

    Returns      :
        Attempt ID,
        Student ID,
        Exam ID,
        Earned Marks,
        Total Marks,
        Percentage.

    Notes        :
        - Exam must be submitted before grading.
        - Correct answers receive the question's full mark.
        - Wrong answers receive zero.
        - Unanswered questions receive zero.
        - Marks are calculated by the system.
        - The final score is calculated, not stored.
==============================================================*/

USE [ITISystem];
GO

CREATE OR ALTER PROCEDURE dbo.usp_GradeExam
    @AttemptID INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @ExamID INT;
    DECLARE @StudentID INT;
    DECLARE @EarnedMarks DECIMAL(9,2);
    DECLARE @TotalMarks DECIMAL(9,2);

    -- Check if the attempt exists
    SELECT
        @ExamID = exam_id,
        @StudentID = student_id
    FROM dbo.ExamAttempt
    WHERE attempt_id = @AttemptID;

    IF @ExamID IS NULL
        THROW 50001, 'Exam attempt does not exist.', 1;

    -- Ensure the exam has been submitted
    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.ExamAttempt
        WHERE attempt_id = @AttemptID
          AND attempt_status = 'Submitted'
    )
        THROW 50030, 'Exam must be submitted before grading.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Calculate marks for submitted answers
        UPDATE A
        SET A.mark =
            CASE
                WHEN C.is_correct = 1
                    THEN EQ.question_mark
                ELSE 0
            END
        FROM dbo.Answer AS A
        INNER JOIN dbo.ExamQuestion AS EQ
            ON A.exam_id = EQ.exam_id
           AND A.question_id = EQ.question_id
        INNER JOIN dbo.Choice AS C
            ON A.choice_id = C.choice_id
           AND A.question_id = C.question_id
        WHERE A.attempt_id = @AttemptID
          AND A.exam_id = @ExamID;

        -- Calculate total exam marks
        SELECT
            @TotalMarks = SUM(EQ.question_mark)
        FROM dbo.ExamQuestion AS EQ
        WHERE EQ.exam_id = @ExamID;

        -- Calculate earned marks, including unanswered questions as zero
        SELECT
            @EarnedMarks = COALESCE(SUM(A.mark), 0)
        FROM dbo.ExamQuestion AS EQ
        LEFT JOIN dbo.Answer AS A
            ON A.exam_id = EQ.exam_id
           AND A.question_id = EQ.question_id
           AND A.attempt_id = @AttemptID
        WHERE EQ.exam_id = @ExamID;

        COMMIT TRANSACTION;

        -- Return grading result
        SELECT
            @AttemptID AS attempt_id,
            @StudentID AS student_id,
            @ExamID AS exam_id,
            @EarnedMarks AS earned_marks,
            @TotalMarks AS total_marks,
            CAST
            (
                @EarnedMarks * 100.0 / NULLIF(@TotalMarks, 0)
                AS DECIMAL(5,2)
            ) AS percentage;

    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO
