
/*==============================================================
    File Name    : usp_GetInstructorCourses.sql
    Object Name  : dbo.usp_GetInstructorCourses
    Object Type  : Stored Procedure

    Description  :
        Retrieves all courses taught by a specific instructor
        and the number of students enrolled in each course.

    Parameters   :
        @InstructorID : The ID of the instructor.

    Returns      :
        Course ID, Number of Students.

    Notes        :
        - InstructorCourse identifies the instructor's courses.
        - StudentCourse identifies student course enrollment.
        - COUNT(DISTINCT) prevents duplicate student counting.
        - Courses with no enrolled students are included.

==============================================================*/

USE [ITISystem];
GO

CREATE OR ALTER PROCEDURE dbo.usp_GetInstructorCourses
    @InstructorID INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.InstructorCourse
        WHERE instructor_id = @InstructorID
    )
    BEGIN
        RAISERROR(
            'No courses found for this instructor.',
            16, 1
        );
        RETURN;
    END;

    SELECT
        IC.course_id,
        COUNT(DISTINCT SC.student_id) AS students_count

    FROM dbo.InstructorCourse IC

    LEFT JOIN dbo.StudentCourse SC
        ON IC.course_id = SC.course_id

    WHERE IC.instructor_id = @InstructorID

    GROUP BY IC.course_id

    ORDER BY IC.course_id;

END;
GO
