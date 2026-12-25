USE [ITISystem];
GO

CREATE OR ALTER PROCEDURE dbo.usp_GetInProgressAttempt
    @UserID INT,
    @ExamID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        ea.attempt_id,
        ea.exam_id,
        e.exam_name,
        c.course_name
    FROM dbo.ExamAttempt ea
    INNER JOIN dbo.Student s
        ON ea.student_id = s.student_id
    INNER JOIN dbo.Exam e
        ON ea.exam_id = e.exam_id
    INNER JOIN dbo.Course c
        ON e.course_id = c.course_id
    WHERE s.user_id = @UserID
      AND ea.exam_id = @ExamID
      AND ea.attempt_status = 'InProgress';
END;
GO