
/*==============================================================
    File Name    : usp_GetStudentsByTrack.sql
    Object Name  : dbo.usp_GetStudentsByTrack
    Object Type  : Stored Procedure

    Description  :
        Retrieves all students belonging to a specific track.

    Parameters   :
        @TrackID : The ID of the requested track.

    Returns      :
        All student columns for the selected track.

    Notes        :
        - TrackID represents DepartmentNo in the project report.
        - Returns students belonging to the specified track.

==============================================================*/

USE [ITISystem];
GO

CREATE OR ALTER PROCEDURE dbo.usp_GetStudentsByTrack
    @TrackID INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.Track
        WHERE track_id = @TrackID
    )
    BEGIN
        RAISERROR('Track does not exist.', 16, 1);
        RETURN;
    END;

    SELECT *
    FROM dbo.Student
    WHERE track_id = @TrackID
    ORDER BY student_id;

END;
GO
