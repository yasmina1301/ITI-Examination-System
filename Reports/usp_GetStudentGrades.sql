
/*==============================================================
    File Name    : usp_GetStudentGrades.sql
    Object Name  : dbo.usp_GetStudentGrades
    Object Type  : Stored Procedure

    Description  :
        Retrieves a student's exam grades across all courses.
        Calculates earned marks and percentage for each exam.

    Parameters   :
        @StudentID : The ID of the requested student.

    Returns      :
        Student ID, Student Name,
        Exam ID, Exam Name, Course ID,
        Attempt Status, Earned Marks,
        Total Marks, Percentage, Result.

    Notes        :
        - Each exam attempt is displayed separately.
        - Grade calculation uses Answer.mark.
        - usp_GradeExam must be executed before relying
          on the calculated grade.
        - Unanswered questions contribute zero marks.
==============================================================*/

USE [ITISystem];
GO

CREATE OR ALTER PROCEDURE dbo.usp_GetStudentGrades
    @StudentID INT
AS
BEGIN
    SET NOCOUNT ON;

    -- Check if student exists
    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.Student
        WHERE student_id = @StudentID
    )
    BEGIN
        RAISERROR('Student does not exist.', 16, 1);
        RETURN;
    END;

    -- Retrieve student exam grades
    SELECT
        S.student_id,
        S.first_name + ' ' + S.last_name AS student_name,
        E.exam_id,
        E.exam_name,
        E.course_id,
        EA.attempt_status,

        SUM(COALESCE(A.mark, 0)) AS earned_marks,

        SUM(EQ.question_mark) AS total_marks,

        CAST
        (
            SUM(COALESCE(A.mark, 0)) * 100.0
            / NULLIF(SUM(EQ.question_mark), 0)
            AS DECIMAL(5,2)
        ) AS percentage,

        CASE
            WHEN SUM(COALESCE(A.mark, 0)) >= E.pass_marks
                THEN 'Passed'
            ELSE 'Failed'
        END AS result

    FROM dbo.Student S
    INNER JOIN dbo.ExamAttempt EA
        ON S.student_id = EA.student_id
    INNER JOIN dbo.Exam E
        ON EA.exam_id = E.exam_id
    INNER JOIN dbo.ExamQuestion EQ
        ON E.exam_id = EQ.exam_id
    LEFT JOIN dbo.Answer A
        ON A.attempt_id = EA.attempt_id
       AND A.exam_id = EQ.exam_id
       AND A.question_id = EQ.question_id

    WHERE S.student_id = @StudentID

    GROUP BY
        S.student_id,
        S.first_name,
        S.last_name,
        E.exam_id,
        E.exam_name,
        E.course_id,
        EA.attempt_status,
        E.pass_marks

    ORDER BY E.exam_id;

END;
GO
