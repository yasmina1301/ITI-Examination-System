USE [ITISystem];
GO

CREATE OR ALTER PROCEDURE dbo.usp_InsertExamAttempt
    @UserID INT,
    @ExamID INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @StudentID INT;
    DECLARE @AttemptID INT;

    -- Get Student ID
    SELECT @StudentID = s.student_id
    FROM dbo.Student AS s
    WHERE s.user_id = @UserID;

    IF @StudentID IS NULL
        THROW 50001, 'Student account not found.', 1;

    -- Check exam availability
    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.Student AS s
        INNER JOIN dbo.TrackCourse AS tc
            ON s.track_id = tc.track_id
        INNER JOIN dbo.Exam AS e
            ON tc.course_id = e.course_id
        WHERE s.student_id = @StudentID
          AND e.exam_id = @ExamID
    )
        THROW 50002, 'Exam is not available for this student.', 1;

    -- Prevent duplicate attempts
    IF EXISTS
    (
        SELECT 1
        FROM dbo.ExamAttempt AS ea
        WHERE ea.student_id = @StudentID
          AND ea.exam_id = @ExamID
    )
        THROW 50003, 'You have already attempted this exam.', 1;

    -- Start attempt
    INSERT INTO dbo.ExamAttempt (student_id, exam_id)
    VALUES (@StudentID, @ExamID);

    SET @AttemptID = CONVERT(INT, SCOPE_IDENTITY());

    SELECT @AttemptID AS attempt_id;
END;
GO
