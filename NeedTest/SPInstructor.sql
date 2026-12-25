/* =========================
   INSERT
   - No @user_id: creates the User (role = Instructor) and the Instructor together.
   - With @user_id: links an existing Instructor user (@user_name, @password_hash ignored).
   ========================= */
CREATE OR ALTER PROCEDURE dbo.SPInstructor_Insert
    @branch_id      int,
    @first_name     nvarchar(100),
    @last_name      nvarchar(150),
    @user_name      nvarchar(100) = NULL,
    @password_hash  nvarchar(512) = NULL,
    @email          nvarchar(254) = NULL,
    @phone          nvarchar(40)  = NULL,
    @specialization nvarchar(200) = NULL,
    @user_id        int = NULL,
    @instructor_id  int = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (SELECT 1 FROM dbo.Branch WHERE branch_id = @branch_id)
            THROW 51001, N'Branch not found.', 1;

        IF @user_id IS NULL
        BEGIN
            IF @user_name IS NULL
                THROW 51002, N'@user_name is required to create a new user.', 1;

            IF EXISTS (SELECT 1 FROM dbo.[User] WHERE user_name = @user_name)
                THROW 51003, N'User name already exists.', 1;

            INSERT INTO dbo.[User] (user_name, password_hash, [role])
            VALUES (@user_name, @password_hash, 'Instructor');

            SET @user_id = SCOPE_IDENTITY();
        END
        ELSE
        BEGIN
            IF NOT EXISTS (SELECT 1 FROM dbo.[User]
                           WHERE user_id = @user_id AND [role] = 'Instructor')
                THROW 51004, N'User not found or does not have the Instructor role.', 1;

            IF EXISTS (SELECT 1 FROM dbo.Instructor WHERE user_id = @user_id)
                THROW 51005, N'This user is already registered as an instructor.', 1;
        END

        INSERT INTO dbo.Instructor
            (user_id, branch_id, first_name, last_name, email, phone, specialization)
        VALUES
            (@user_id, @branch_id, @first_name, @last_name, @email, @phone, @specialization);

        SET @instructor_id = SCOPE_IDENTITY();

        COMMIT TRANSACTION;

        SELECT @instructor_id AS instructor_id, @user_id AS user_id;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

/* =========================
   UPDATE
   Instructor columns are all replaced.
   @user_name / @password_hash stay unchanged if not sent.
   ========================= */
CREATE OR ALTER PROCEDURE dbo.SPInstructor_Update
    @instructor_id  int,
    @branch_id      int,
    @first_name     nvarchar(100),
    @last_name      nvarchar(150),
    @email          nvarchar(254) = NULL,
    @phone          nvarchar(40)  = NULL,
    @specialization nvarchar(200) = NULL,
    @user_name      nvarchar(100) = NULL,
    @password_hash  nvarchar(512) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @user_id int =
            (SELECT user_id FROM dbo.Instructor WHERE instructor_id = @instructor_id);

        IF @user_id IS NULL
            THROW 51006, N'Instructor not found.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.Branch WHERE branch_id = @branch_id)
            THROW 51001, N'Branch not found.', 1;

        IF EXISTS (SELECT 1 FROM dbo.[User]
                   WHERE user_name = @user_name AND user_id <> @user_id)
            THROW 51003, N'User name already exists.', 1;

        UPDATE dbo.Instructor
        SET branch_id      = @branch_id,
            first_name     = @first_name,
            last_name      = @last_name,
            email          = @email,
            phone          = @phone,
            specialization = @specialization
        WHERE instructor_id = @instructor_id;

        UPDATE dbo.[User]
        SET user_name     = ISNULL(@user_name, user_name),
            password_hash = ISNULL(@password_hash, password_hash)
        WHERE user_id = @user_id;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

/* =========================
   DELETE
   Refused if the instructor has exams.
   Otherwise removes course assignments, the instructor, then the user.
   ========================= */
CREATE OR ALTER PROCEDURE dbo.SPInstructor_Delete
    @instructor_id int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @user_id int =
            (SELECT user_id FROM dbo.Instructor WHERE instructor_id = @instructor_id);

        IF @user_id IS NULL
            THROW 51006, N'Instructor not found.', 1;

        IF EXISTS (SELECT 1 FROM dbo.Exam WHERE instructor_id = @instructor_id)
            THROW 51007, N'Cannot delete: this instructor has exams.', 1;

        DELETE FROM dbo.InstructorCourse WHERE instructor_id = @instructor_id;
        DELETE FROM dbo.Instructor       WHERE instructor_id = @instructor_id;
        DELETE FROM dbo.[User]           WHERE user_id = @user_id;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

/* =========================
   SELECT (all, by id, or by branch)
   password_hash is deliberately not returned.
   ========================= */
CREATE OR ALTER PROCEDURE dbo.SPInstructor_Select
    @instructor_id int = NULL,
    @branch_id     int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT i.instructor_id, i.user_id, u.user_name,
           i.first_name, i.last_name, i.email, i.phone, i.specialization,
           i.branch_id, b.branch_name
    FROM dbo.Instructor AS i
    JOIN dbo.[User]     AS u ON u.user_id   = i.user_id
    JOIN dbo.Branch     AS b ON b.branch_id = i.branch_id
    WHERE (@instructor_id IS NULL OR i.instructor_id = @instructor_id)
      AND (@branch_id     IS NULL OR i.branch_id     = @branch_id)
    ORDER BY i.instructor_id
    OPTION (RECOMPILE);
END;
GO

DECLARE @id int;
EXEC dbo.SPInstructor_Insert
     @branch_id = 1,
     @first_name = N'Ahmed', @last_name = N'Mamdouh',
     @user_name = N'ahmed.mamdouh',
     @instructor_id = @id OUTPUT;

EXEC dbo.SPInstructor_Select @instructor_id = @id;

EXEC dbo.SPInstructor_Update @instructor_id = 10, @branch_id = 2,
     @first_name = N'Heba', @last_name = N'Mostafa', @specialization = N'SQL';


EXEC dbo.SPInstructor_Delete @instructor_id = 13;

EXEC dbo.SPInstructor_Select;

