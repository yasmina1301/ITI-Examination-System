---------------------select----------------------------
CREATE OR ALTER PROCEDURE sp_StudentCourse_Select
    @student_id INT = NULL,
    @course_id INT = NULL,
    @track_id INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT student_id, course_id, track_id
    FROM dbo.StudentCourse
    WHERE
        (@student_id IS NULL OR student_id = @student_id)
        AND
        (@course_id IS NULL OR course_id = @course_id)
        AND
        (@track_id IS NULL OR track_id = @track_id);
END;

-----------------------insert--------------------------
CREATE OR ALTER PROCEDURE dbo.sp_StudentCourse_Insert
    @track_id INT,
    @course_id INT,
    @student_id INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (
        SELECT 1
        FROM dbo.TrackCourse
        WHERE track_id = @track_id
          AND course_id = @course_id
    )
    BEGIN
        PRINT 'Course does not belong to this Track';
        RETURN;
    END;

    IF @student_id IS NOT NULL
    BEGIN
        IF NOT EXISTS (
            SELECT 1
            FROM dbo.Student
            WHERE student_id = @student_id
              AND track_id = @track_id
        )
        BEGIN
            PRINT 'Student does not belong to this Track';
            RETURN;
        END;

        INSERT INTO dbo.StudentCourse
            (student_id, track_id, course_id)
        SELECT @student_id, @track_id, @course_id
        WHERE NOT EXISTS (
            SELECT 1
            FROM dbo.StudentCourse
            WHERE student_id = @student_id
              AND course_id = @course_id
        );
    END
    ELSE
    BEGIN
        INSERT INTO dbo.StudentCourse
            (student_id, track_id, course_id)
        SELECT
            s.student_id, s.track_id, @course_id
        FROM dbo.Student s
        WHERE s.track_id = @track_id
          AND NOT EXISTS (
              SELECT 1
              FROM dbo.StudentCourse sc
              WHERE sc.student_id = s.student_id
                AND sc.course_id = @course_id
          );
    END;
END;
GO
-------------------------delete--------------------------
CREATE PROCEDURE dbo.sp_StudentCourse_Delete
    @track_id INT,
    @course_id INT,
    @student_id INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @student_id IS NOT NULL
    BEGIN
        DELETE FROM dbo.StudentCourse
        WHERE student_id = @student_id
          AND track_id = @track_id
          AND course_id = @course_id;
    END
    ELSE
    BEGIN
        DELETE FROM dbo.StudentCourse
        WHERE track_id = @track_id
          AND course_id = @course_id;
    END;
END;
GO
