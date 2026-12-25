
/*==============================================================
    File Name    : usp_GetStudentAnswers.sql
    Object Name  : dbo.usp_GetStudentAnswers
    Object Type  : Stored Procedure

    Description  :
        Retrieves a student's answers for a specific exam.
        Displays all exam questions, including unanswered ones.

    Parameters   :
        @StudentID : The ID of the student.
        @ExamID    : The ID of the exam.

    Returns      :
        Attempt ID, Question ID, Question Text,
        Question Type, Question Mark,
        Selected Choice ID, Selected Choice Text.

    Notes        :
        - Retrieves answers through ExamAttempt.
        - Does not expose the correct answer.
        - Unanswered questions are included.
        - Assumes one attempt per student per exam.

    Created By   : [Yasmin Sofian]
    Created Date : 2026-12-24
==============================================================*/

USE [ITISystem];
GO

CREATE OR ALTER PROCEDURE dbo.usp_GetStudentAnswers
    @StudentID INT,
    @ExamID INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @AttemptID INT;
    DECLARE @AttemptCount INT;

    -- Check if the student has an attempt for this exam
    SELECT
        @AttemptCount = COUNT(*),
        @AttemptID = MAX(attempt_id)
    FROM dbo.ExamAttempt
    WHERE student_id = @StudentID
      AND exam_id = @ExamID;

    IF @AttemptCount = 0
    BEGIN
        RAISERROR('No attempt found for this student and exam.', 16, 1);
        RETURN;
    END;

    IF @AttemptCount > 1
    BEGIN
        RAISERROR('Multiple attempts found. Expected one attempt per exam.', 16, 1);
        RETURN;
    END;

    -- Retrieve all exam questions and the student's answers
    SELECT
        EA.attempt_id,
        EQ.exam_id,
        Q.question_id,
        Q.question_text,
        Q.question_type,
        EQ.question_mark,
        A.choice_id AS selected_choice_id,
        C.choice_text AS selected_choice
    FROM dbo.ExamAttempt EA
    INNER JOIN dbo.ExamQuestion EQ
        ON EA.exam_id = EQ.exam_id
    INNER JOIN dbo.Question Q
        ON EQ.question_id = Q.question_id
       AND EQ.course_id = Q.course_id
    LEFT JOIN dbo.Answer A
        ON A.attempt_id = EA.attempt_id
       AND A.exam_id = EQ.exam_id
       AND A.question_id = EQ.question_id
    LEFT JOIN dbo.Choice C
        ON A.choice_id = C.choice_id
       AND A.question_id = C.question_id
    WHERE EA.attempt_id = @AttemptID
    ORDER BY Q.question_id;

END;
GO
