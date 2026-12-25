USE [ITISystem];
GO

CREATE OR ALTER PROCEDURE dbo.usp_GetAvailableExams
    @UserID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        e.exam_id,
        e.exam_name,
        c.course_name,
        e.exam_date,
        e.duration_minutes,
        e.pass_marks
    FROM dbo.Student s
    INNER JOIN dbo.TrackCourse tc
        ON tc.track_id = s.track_id
    INNER JOIN dbo.Exam e
        ON e.course_id = tc.course_id
    INNER JOIN dbo.Course c
        ON c.course_id = e.course_id
    WHERE s.user_id = @UserID
      AND NOT EXISTS
      (
          SELECT 1
          FROM dbo.ExamAttempt ea
          WHERE ea.student_id = s.student_id
            AND ea.exam_id = e.exam_id
      )
    ORDER BY e.exam_date, e.exam_name;
END;
GO