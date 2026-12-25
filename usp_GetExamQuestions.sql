
/*==============================================================
    File Name    : usp_GetExamQuestions.sql
    Object Name  : dbo.usp_GetExamQuestions
    Object Type  : Stored Procedure

    Description  :
        Retrieves all questions and their choices
        for a specific exam.

    Parameters   :
        @ExamID : The ID of the requested exam.

    Returns      :
        Exam ID, Question ID, Question Text,
        Question Type, Question Mark,
        Choice ID, Choice Text.

    Created By   : [Yasmin Sofian]
    Created Date : 2026-12-24
==============================================================*/

USE [ITISystem];
GO

CREATE OR ALTER PROCEDURE dbo.usp_GetExamQuestions
    @ExamID INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.Exam
        WHERE exam_id = @ExamID
    )
    BEGIN
        RAISERROR('Exam does not exist.', 16, 1);
        RETURN;
    END;

    SELECT
        EQ.exam_id,
        Q.question_id,
        Q.question_text,
        Q.question_type,
        EQ.question_mark,
        C.choice_id,
        C.choice_text
    FROM dbo.ExamQuestion EQ
    INNER JOIN dbo.Question Q
        ON EQ.question_id = Q.question_id
       AND EQ.course_id = Q.course_id
    LEFT JOIN dbo.Choice C
        ON Q.question_id = C.question_id
    WHERE EQ.exam_id = @ExamID
    ORDER BY Q.question_id, C.choice_id;

END;
GO
