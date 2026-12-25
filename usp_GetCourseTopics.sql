
/*==============================================================
    File Name    : usp_GetCourseTopics.sql
    Object Name  : dbo.usp_GetCourseTopics
    Object Type  : Stored Procedure

    Description  :
        Retrieves all topics belonging to a specific course.

    Parameters   :
        @CourseID : The ID of the requested course.

    Returns      :
        All topic details belonging to the selected course.

    Notes        :
        - Topics are retrieved from the Topic table.
        - Each topic is linked to its course through course_id.

    Created By   : [Your Name]
    Created Date : 2026-12-24
==============================================================*/

USE [ITISystem];
GO

CREATE OR ALTER PROCEDURE dbo.usp_GetCourseTopics
    @CourseID INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.Course
        WHERE course_id = @CourseID
    )
    BEGIN
        RAISERROR('Course does not exist.', 16, 1);
        RETURN;
    END;

    SELECT *
    FROM dbo.Topic
    WHERE course_id = @CourseID
    ORDER BY topic_id;

END;
GO
