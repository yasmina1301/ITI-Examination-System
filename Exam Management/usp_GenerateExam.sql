/*==============================================================
    File Name    : usp_GenerateExam.sql
    Object Name  : dbo.usp_GenerateExam
    Object Type  : Stored Procedure

    Description  :
        Generates a new exam for a specific course.
        Randomly selects the requested number of MCQ and
        TrueFalse questions and links them to the new exam.

    Parameters   :
        @CourseID          : Target course ID.
        @InstructorID      : Instructor assigned to the course.
        @ExamName          : Exam name.
        @ExamDate          : Exam date.
        @DurationMinutes   : Exam duration in minutes.
        @PassMarks         : Minimum passing marks.
        @MCQCount          : Required number of MCQ questions.
        @TrueFalseCount    : Required number of TrueFalse questions.

    Notes        :
        - Questions are selected randomly from the same course.
        - MCQ questions must have 4 choices and 1 correct answer.
        - TrueFalse questions must have 2 choices and 1 correct answer.
        - The operation uses a transaction to prevent partial creation.

    Created By   : [Yasmin Sofian]
    Created Date : 2026-12-24
==============================================================*/

USE [ITISystem];
GO


CREATE OR ALTER PROCEDURE dbo.usp_GenerateExam
    @CourseID INT,
    @InstructorID INT,
    @ExamName NVARCHAR(100),
    @ExamDate DATE,
    @DurationMinutes INT,
    @PassMarks DECIMAL(9,2),
    @MCQCount INT,
    @TrueFalseCount INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @SelectedQuestions TABLE
    (
        question_id INT PRIMARY KEY,
        question_mark DECIMAL(9,2)
    );

    DECLARE @NewExamID INT;
    DECLARE @TotalMarks DECIMAL(9,2);

    -- Validate input parameters
    IF @MCQCount < 0 OR @TrueFalseCount < 0
       OR (@MCQCount + @TrueFalseCount) = 0
    BEGIN
        RAISERROR('Invalid question counts.', 16, 1);
        RETURN;
    END;

    IF @DurationMinutes <= 0 OR @PassMarks < 0
       OR @ExamName IS NULL OR LTRIM(RTRIM(@ExamName)) = ''
    BEGIN
        RAISERROR('Invalid exam information.', 16, 1);
        RETURN;
    END;

    -- Check instructor-course assignment
    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.InstructorCourse
        WHERE instructor_id = @InstructorID
          AND course_id = @CourseID
    )
    BEGIN
        RAISERROR('This instructor is not assigned to this course.', 16, 1);
        RETURN;
    END;

    -- Select random MCQ questions with 4 choices and 1 correct answer
    INSERT INTO @SelectedQuestions (question_id, question_mark)
    SELECT TOP (@MCQCount)
        Q.question_id,
        Q.default_mark
    FROM dbo.Question Q
    WHERE Q.course_id = @CourseID
      AND Q.question_type = 'MCQ'
      AND
      (
          SELECT COUNT(*)
          FROM dbo.Choice C
          WHERE C.question_id = Q.question_id
      ) = 4
      AND
      (
          SELECT COUNT(*)
          FROM dbo.Choice C
          WHERE C.question_id = Q.question_id
            AND C.is_correct = 1
      ) = 1
    ORDER BY NEWID();

    -- Select random TrueFalse questions with 2 choices and 1 correct answer
    INSERT INTO @SelectedQuestions (question_id, question_mark)
    SELECT TOP (@TrueFalseCount)
        Q.question_id,
        Q.default_mark
    FROM dbo.Question Q
    WHERE Q.course_id = @CourseID
      AND Q.question_type = 'TrueFalse'
      AND
      (
          SELECT COUNT(*)
          FROM dbo.Choice C
          WHERE C.question_id = Q.question_id
      ) = 2
      AND
      (
          SELECT COUNT(*)
          FROM dbo.Choice C
          WHERE C.question_id = Q.question_id
            AND C.is_correct = 1
      ) = 1
    ORDER BY NEWID();

    -- Ensure all requested questions were selected
    IF (SELECT COUNT(*) FROM @SelectedQuestions)
       <> (@MCQCount + @TrueFalseCount)
    BEGIN
        RAISERROR(
            'Not enough valid questions available for the requested distribution.',
            16, 1
        );
        RETURN;
    END;

    -- Calculate total exam marks
    SELECT @TotalMarks = SUM(question_mark)
    FROM @SelectedQuestions;

    IF @PassMarks > @TotalMarks
    BEGIN
        RAISERROR('Pass marks cannot exceed total exam marks.', 16, 1);
        RETURN;
    END;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Create the exam
        INSERT INTO dbo.Exam
        (
            course_id,
            instructor_id,
            exam_name,
            exam_date,
            duration_minutes,
            pass_marks
        )
        VALUES
        (
            @CourseID,
            @InstructorID,
            @ExamName,
            @ExamDate,
            @DurationMinutes,
            @PassMarks
        );

        SET @NewExamID = SCOPE_IDENTITY();

        -- Link selected questions to the new exam
        INSERT INTO dbo.ExamQuestion
        (
            exam_id,
            question_id,
            course_id,
            question_mark
        )
        SELECT
            @NewExamID,
            question_id,
            @CourseID,
            question_mark
        FROM @SelectedQuestions;

        COMMIT TRANSACTION;

        SELECT
            @NewExamID AS exam_id,
            @TotalMarks AS total_marks,
            @MCQCount AS mcq_count,
            @TrueFalseCount AS true_false_count;

    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();

        RAISERROR('%s', 16, 1, @ErrorMessage);
        RETURN;
    END CATCH;
END;
GO



