-- SQL Server. Creates ITI if it does not exist.
IF DB_ID(N'ITISystem') IS NULL
    EXEC(N'CREATE DATABASE [ITISystem]');


GO
USE [ITISystem];
GO
-- Run against an empty ITI database or after removing the previous tables.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.[User] (
    user_id int IDENTITY(1,1) NOT NULL,
    user_name nvarchar(100) NOT NULL,
    password_hash nvarchar(512) NULL,
    [role] varchar(12) NOT NULL,
    CONSTRAINT PK_User PRIMARY KEY (user_id),
    CONSTRAINT UQ_User_Name UNIQUE (user_name),
    CONSTRAINT UQ_User_IdRole UNIQUE (user_id, [role]),
    CONSTRAINT CK_User_Role CHECK ([role] IN ('Student','Instructor','Admin'))
);
GO
CREATE TABLE dbo.Branch (
    branch_id int IDENTITY(1,1) NOT NULL,
    branch_name nvarchar(150) NOT NULL,
    city nvarchar(100) NULL,
    [address] nvarchar(300) NULL,
    phone nvarchar(40) NULL,
    CONSTRAINT PK_Branch PRIMARY KEY (branch_id)
);
GO
CREATE TABLE dbo.Track (
    track_id int IDENTITY(1,1) NOT NULL,
    branch_id int NOT NULL,
    track_name nvarchar(250) NOT NULL,
    [description] nvarchar(1000) NULL,
    duration_months int NULL,
    CONSTRAINT PK_Track PRIMARY KEY (track_id),
    CONSTRAINT FK_Track_Branch FOREIGN KEY (branch_id) REFERENCES dbo.Branch(branch_id)
        ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT CK_Track_Duration CHECK (duration_months > 0)
);
GO
CREATE TABLE dbo.Student (
    student_id int IDENTITY(1,1) NOT NULL,
    user_id int NOT NULL,
    user_role varchar(12) NOT NULL CONSTRAINT DF_Student_Role DEFAULT ('Student'),
    first_name nvarchar(100) NOT NULL,
    last_name nvarchar(150) NOT NULL,
    gender nvarchar(30) NOT NULL,
    birth_date date NOT NULL,
    track_id int NOT NULL,
    email nvarchar(254) NOT NULL,
    phone nvarchar(40) NOT NULL,
    date_of_enrollment date NOT NULL,
    CONSTRAINT PK_Student PRIMARY KEY (student_id),
    CONSTRAINT UQ_Student_User UNIQUE (user_id),
    CONSTRAINT UQ_Student_Track UNIQUE (student_id, track_id),
    CONSTRAINT CK_Student_Role CHECK (user_role = 'Student'),
    CONSTRAINT FK_Student_User FOREIGN KEY (user_id, user_role) REFERENCES dbo.[User](user_id, [role])
        ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT FK_Student_Track FOREIGN KEY (track_id) REFERENCES dbo.Track(track_id)
        ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO
CREATE TABLE dbo.Instructor (
    instructor_id int IDENTITY(1,1) NOT NULL,
    user_id int NOT NULL,
    user_role varchar(12) NOT NULL CONSTRAINT DF_Instructor_Role DEFAULT ('Instructor'),
    branch_id int NOT NULL,
    first_name nvarchar(100) NOT NULL,
    last_name nvarchar(150) NOT NULL,
    email nvarchar(254) NULL,
    phone nvarchar(40) NULL,
    specialization nvarchar(200) NULL,
    CONSTRAINT PK_Instructor PRIMARY KEY (instructor_id),
    CONSTRAINT UQ_Instructor_User UNIQUE (user_id),
    CONSTRAINT CK_Instructor_Role CHECK (user_role = 'Instructor'),
    CONSTRAINT FK_Instructor_User FOREIGN KEY (user_id, user_role) REFERENCES dbo.[User](user_id, [role])
        ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT FK_Instructor_Branch FOREIGN KEY (branch_id) REFERENCES dbo.Branch(branch_id)
        ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO
CREATE TABLE dbo.Course (
    course_id int IDENTITY(1,1) NOT NULL,
    course_name nvarchar(200) NOT NULL,
    hours decimal(8,2) NOT NULL,
    [description] nvarchar(1000) NULL,
    CONSTRAINT PK_Course PRIMARY KEY (course_id),
    CONSTRAINT CK_Course_Hours CHECK (hours > 0)
);
GO
CREATE TABLE dbo.Topic (
    topic_id int IDENTITY(1,1) NOT NULL,
    course_id int NOT NULL,
    topic_name nvarchar(200) NOT NULL,
    topic_desc nvarchar(1000) NULL,
    CONSTRAINT PK_Topic PRIMARY KEY (topic_id),
    CONSTRAINT FK_Topic_Course FOREIGN KEY (course_id) REFERENCES dbo.Course(course_id)
        ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO
CREATE TABLE dbo.Question (
    question_id int IDENTITY(1,1) NOT NULL,
    course_id int NOT NULL,
    question_text nvarchar(max) NOT NULL,
    question_type varchar(10) NOT NULL,
    default_mark decimal(9,2) NOT NULL,
    difficulty_level varchar(10) NOT NULL,
    CONSTRAINT PK_Question PRIMARY KEY (question_id),
    CONSTRAINT UQ_Question_Course UNIQUE (question_id, course_id),
    CONSTRAINT CK_Question_Type CHECK (question_type IN ('MCQ','TrueFalse')),
    CONSTRAINT CK_Question_Mark CHECK (default_mark > 0),
    CONSTRAINT CK_Question_Difficulty CHECK (difficulty_level IN ('Easy','Medium','Hard')),
    CONSTRAINT FK_Question_Course FOREIGN KEY (course_id) REFERENCES dbo.Course(course_id)
        ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO
CREATE TABLE dbo.Choice (
    choice_id int IDENTITY(1,1) NOT NULL,
    question_id int NOT NULL,
    choice_text nvarchar(1000) NOT NULL,
    is_correct bit NOT NULL CONSTRAINT DF_Choice_Correct DEFAULT (0),
    CONSTRAINT PK_Choice PRIMARY KEY (choice_id),
    CONSTRAINT UQ_Choice_Question UNIQUE (choice_id, question_id),
    CONSTRAINT FK_Choice_Question FOREIGN KEY (question_id) REFERENCES dbo.Question(question_id)
        ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO
CREATE TABLE dbo.TrackCourse (
    track_id int NOT NULL,
    course_id int NOT NULL,
    CONSTRAINT PK_TrackCourse PRIMARY KEY (track_id, course_id),
    CONSTRAINT FK_TrackCourse_Track FOREIGN KEY (track_id) REFERENCES dbo.Track(track_id)
        ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT FK_TrackCourse_Course FOREIGN KEY (course_id) REFERENCES dbo.Course(course_id)
        ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO
CREATE TABLE dbo.InstructorCourse (
    instructor_id int NOT NULL,
    course_id int NOT NULL,
    CONSTRAINT PK_InstructorCourse PRIMARY KEY (instructor_id, course_id),
    CONSTRAINT FK_InstructorCourse_Instructor FOREIGN KEY (instructor_id) REFERENCES dbo.Instructor(instructor_id)
        ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT FK_InstructorCourse_Course FOREIGN KEY (course_id) REFERENCES dbo.Course(course_id)
        ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO
CREATE TABLE dbo.StudentCourse (
    student_id int NOT NULL,
    course_id int NOT NULL,
    track_id int NOT NULL,
    CONSTRAINT PK_StudentCourse PRIMARY KEY (student_id, course_id),
    CONSTRAINT FK_StudentCourse_StudentTrack FOREIGN KEY (student_id, track_id) REFERENCES dbo.Student(student_id, track_id)
        ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT FK_StudentCourse_TrackCourse FOREIGN KEY (track_id, course_id) REFERENCES dbo.TrackCourse(track_id, course_id)
        ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO
CREATE TABLE dbo.Exam (
    exam_id int IDENTITY(1,1) NOT NULL,
    course_id int NOT NULL,
    instructor_id int NOT NULL,
    exam_name nvarchar(200) NOT NULL,
    exam_date date NOT NULL,
    duration_minutes int NOT NULL,
    pass_marks decimal(9,2) NOT NULL,
    CONSTRAINT PK_Exam PRIMARY KEY (exam_id),
    CONSTRAINT UQ_Exam_Course UNIQUE (exam_id, course_id),
    CONSTRAINT CK_Exam_Duration CHECK (duration_minutes > 0),
    CONSTRAINT CK_Exam_PassMarks CHECK (pass_marks >= 0),
    CONSTRAINT FK_Exam_Teaching FOREIGN KEY (instructor_id, course_id) REFERENCES dbo.InstructorCourse(instructor_id, course_id)
        ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO
CREATE TABLE dbo.ExamQuestion (
    exam_id int NOT NULL,
    question_id int NOT NULL,
    course_id int NOT NULL,
    question_mark decimal(9,2) NOT NULL,
    CONSTRAINT PK_ExamQuestion PRIMARY KEY (exam_id, question_id),
    CONSTRAINT CK_ExamQuestion_Mark CHECK (question_mark > 0),
    CONSTRAINT FK_ExamQuestion_Exam FOREIGN KEY (exam_id, course_id) REFERENCES dbo.Exam(exam_id, course_id)
        ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT FK_ExamQuestion_Question FOREIGN KEY (question_id, course_id) REFERENCES dbo.Question(question_id, course_id)
        ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO
CREATE TABLE dbo.ExamAttempt (
    attempt_id int IDENTITY(1,1) NOT NULL,
    student_id int NOT NULL,
    exam_id int NOT NULL,
    start_time datetime2(0) NOT NULL CONSTRAINT DF_Attempt_Start DEFAULT (SYSDATETIME()),
    submit_time datetime2(0) NULL,
    attempt_status varchar(12) NOT NULL CONSTRAINT DF_Attempt_Status DEFAULT ('InProgress'),
    CONSTRAINT PK_ExamAttempt PRIMARY KEY (attempt_id),
    CONSTRAINT UQ_Attempt_StudentExam UNIQUE (student_id, exam_id),
    CONSTRAINT UQ_Attempt_Exam UNIQUE (attempt_id, exam_id),
    CONSTRAINT CK_Attempt_StatusTime CHECK (
        (attempt_status = 'InProgress' AND submit_time IS NULL) OR
        (attempt_status = 'Submitted' AND submit_time IS NOT NULL AND submit_time >= start_time)
    ),
    CONSTRAINT FK_Attempt_Student FOREIGN KEY (student_id) REFERENCES dbo.Student(student_id)
        ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT FK_Attempt_Exam FOREIGN KEY (exam_id) REFERENCES dbo.Exam(exam_id)
        ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO
CREATE TABLE dbo.Answer (
    attempt_id int NOT NULL,
    question_id int NOT NULL,
    exam_id int NOT NULL,
    choice_id int NOT NULL,
    mark decimal(9,2) NOT NULL CONSTRAINT DF_Answer_Mark DEFAULT (0),
    CONSTRAINT PK_Answer PRIMARY KEY (attempt_id, question_id),
    CONSTRAINT CK_Answer_Mark CHECK (mark >= 0),
    CONSTRAINT FK_Answer_Attempt FOREIGN KEY (attempt_id, exam_id) REFERENCES dbo.ExamAttempt(attempt_id, exam_id)
        ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT FK_Answer_ExamQuestion FOREIGN KEY (exam_id, question_id) REFERENCES dbo.ExamQuestion(exam_id, question_id)
        ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT FK_Answer_Choice FOREIGN KEY (choice_id, question_id) REFERENCES dbo.Choice(choice_id, question_id)
        ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO

-- Keep submitted attempts and their answers unchanged.
CREATE TRIGGER dbo.TR_Answer_ProtectSubmitted ON dbo.Answer
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1
        FROM dbo.ExamAttempt AS a WITH (UPDLOCK, HOLDLOCK)
        JOIN (SELECT attempt_id FROM inserted UNION SELECT attempt_id FROM deleted) AS x
          ON x.attempt_id = a.attempt_id
        WHERE a.attempt_status = 'Submitted'
    )
        THROW 50001, 'Answers of a submitted attempt cannot be changed.', 1;
END;
GO
CREATE TRIGGER dbo.TR_Attempt_ProtectSubmitted ON dbo.ExamAttempt
AFTER UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM deleted WHERE attempt_status = 'Submitted')
        THROW 50002, 'A submitted attempt cannot be changed or deleted.', 1;
END;
GO
-- Validate the question/choice rules when an attempt begins.
CREATE TRIGGER dbo.TR_Attempt_ValidateExam ON dbo.ExamAttempt
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted WHERE attempt_status <> 'InProgress')
        THROW 50003, 'A new attempt must start in progress.', 1;
    IF EXISTS (
        SELECT 1 FROM inserted AS i
        WHERE NOT EXISTS (SELECT 1 FROM dbo.ExamQuestion AS q WHERE q.exam_id = i.exam_id)
    )
        THROW 50004, 'An exam must contain at least one question.', 1;
    IF EXISTS (
        SELECT 1
        FROM (SELECT DISTINCT exam_id FROM inserted) AS i
        JOIN dbo.ExamQuestion AS eq ON eq.exam_id = i.exam_id
        JOIN dbo.Question AS q ON q.question_id = eq.question_id
        LEFT JOIN dbo.Choice AS c ON c.question_id = q.question_id
        GROUP BY i.exam_id, q.question_id, q.question_type
        HAVING (q.question_type = 'MCQ' AND COALESCE(SUM(CONVERT(int,c.is_correct)),0) < 1)
            OR (q.question_type = 'TrueFalse' AND COUNT(c.choice_id) <> 2)
    )
        THROW 50005, 'An exam contains a question with invalid choices.', 1;
    IF EXISTS (
        SELECT 1 FROM (SELECT DISTINCT exam_id FROM inserted) AS i
        JOIN dbo.Exam AS e ON e.exam_id = i.exam_id
        JOIN dbo.ExamQuestion AS q ON q.exam_id = e.exam_id
        GROUP BY e.exam_id, e.pass_marks
        HAVING e.pass_marks > SUM(q.question_mark)
    )
        THROW 50006, 'Pass marks exceed the exam total.', 1;
END;
GO

-- Derived attributes are calculated when queried.
CREATE VIEW dbo.vExamTotals AS
SELECT e.exam_id, COALESCE(SUM(eq.question_mark), 0) AS total_marks
FROM dbo.Exam AS e
LEFT JOIN dbo.ExamQuestion AS eq ON eq.exam_id = e.exam_id
GROUP BY e.exam_id;
GO
CREATE VIEW dbo.vAttemptResults AS
SELECT a.attempt_id, a.student_id, a.exam_id,
       CASE WHEN a.attempt_status = 'Submitted' THEN COALESCE(SUM(r.mark), 0) END AS total_grade,
       CASE WHEN a.attempt_status <> 'Submitted' THEN NULL
            WHEN COALESCE(SUM(r.mark), 0) >= e.pass_marks THEN 'Pass' ELSE 'Fail' END AS result
FROM dbo.ExamAttempt AS a
JOIN dbo.Exam AS e ON e.exam_id = a.exam_id
LEFT JOIN dbo.Answer AS r ON r.attempt_id = a.attempt_id
GROUP BY a.attempt_id, a.student_id, a.exam_id, a.attempt_status, e.pass_marks;
GO

