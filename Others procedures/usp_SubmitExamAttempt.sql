
USE [ITISystem];
GO

CREATE OR ALTER PROCEDURE dbo.usp_SubmitExamAttempt
    @AttemptID INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.ExamAttempt
        WHERE attempt_id = @AttemptID
    )
        THROW 50010, 'Exam attempt does not exist.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM dbo.ExamAttempt
        WHERE attempt_id = @AttemptID
          AND attempt_status = 'Submitted'
    )
        THROW 50011, 'Exam attempt has already been submitted.', 1;

    UPDATE dbo.ExamAttempt
    SET
        attempt_status = 'Submitted',
        submit_time = SYSDATETIME()
    WHERE attempt_id = @AttemptID
      AND attempt_status = 'InProgress';
    
    IF @@ROWCOUNT = 0
        THROW 50012, 'Could not submit exam attempt.', 1;
END;
GO
