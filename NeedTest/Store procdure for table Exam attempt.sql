USE [ITISystem];
GO

CREATE OR ALTER PROCEDURE dbo.usp_ExamAttempt_Select
    @attempt_id int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        attempt_id,
        student_id,
        exam_id,
        start_time,
        submit_time,
        attempt_status
    FROM dbo.ExamAttempt
    WHERE @attempt_id IS NULL OR attempt_id = @attempt_id
    ORDER BY attempt_id;
END;
GO
USE [ITI];
GO

-- Starts an exam attempt. The table default sets start_time and status.
CREATE OR ALTER PROCEDURE dbo.usp_ExamAttempt_Insert
    @student_id int,
    @exam_id int
AS
BEGIN
    SET NOCOUNT ON;

    INSERT dbo.ExamAttempt (student_id, exam_id)
    VALUES (@student_id, @exam_id);

    SELECT CONVERT(int, SCOPE_IDENTITY()) AS attempt_id;
END;
GO

-- Submits an attempt that is currently in progress.
CREATE OR ALTER PROCEDURE dbo.usp_ExamAttempt_Submit
    @attempt_id int
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo.ExamAttempt
    SET attempt_status = 'Submitted',
        submit_time = SYSDATETIME()
    WHERE attempt_id = @attempt_id
      AND attempt_status = 'InProgress';

    IF @@ROWCOUNT = 0
        THROW 51005, 'Attempt was not found or is already submitted.', 1;

    SELECT attempt_id, student_id, exam_id, start_time, submit_time, attempt_status
    FROM dbo.ExamAttempt
    WHERE attempt_id = @attempt_id;
END;
GO
