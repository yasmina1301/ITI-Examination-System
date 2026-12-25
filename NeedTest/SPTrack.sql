/* ========== INSERT ========== */
CREATE OR ALTER PROCEDURE dbo.SPTrack_Insert
    @branch_id       int,
    @track_name      nvarchar(250),
    @description     nvarchar(1000) = NULL,
    @duration_months int = NULL,
    @track_id        int = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Branch WHERE branch_id = @branch_id)
        THROW 52001, N'Branch not found.', 1;

    IF @duration_months <= 0
        THROW 52002, N'Duration must be greater than zero.', 1;

    INSERT INTO dbo.Track (branch_id, track_name, [description], duration_months)
    VALUES (@branch_id, @track_name, @description, @duration_months);

    SET @track_id = SCOPE_IDENTITY();
    SELECT @track_id AS track_id;
END;
GO

/* ========== UPDATE (replaces all columns) ========== */
CREATE OR ALTER PROCEDURE dbo.SPTrack_Update
    @track_id        int,
    @branch_id       int,
    @track_name      nvarchar(250),
    @description     nvarchar(1000) = NULL,
    @duration_months int = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Branch WHERE branch_id = @branch_id)
        THROW 52001, N'Branch not found.', 1;

    IF @duration_months <= 0
        THROW 52002, N'Duration must be greater than zero.', 1;

    UPDATE dbo.Track
    SET branch_id       = @branch_id,
        track_name      = @track_name,
        [description]   = @description,
        duration_months = @duration_months
    WHERE track_id = @track_id;

    IF @@ROWCOUNT = 0
        THROW 52003, N'Track not found.', 1;
END;
GO

/* ========== DELETE ==========
   Refused if the track has students.
   Otherwise removes its course links, then the track.
   ============================ */
CREATE OR ALTER PROCEDURE dbo.SPTrack_Delete
    @track_id int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (SELECT 1 FROM dbo.Track WHERE track_id = @track_id)
            THROW 52003, N'Track not found.', 1;

        IF EXISTS (SELECT 1 FROM dbo.Student WHERE track_id = @track_id)
            THROW 52004, N'Cannot delete: this track has students.', 1;

        DELETE FROM dbo.TrackCourse WHERE track_id = @track_id;
        DELETE FROM dbo.Track       WHERE track_id = @track_id;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

/* ========== SELECT (all, by id, or by branch) ========== */
CREATE OR ALTER PROCEDURE dbo.SPTrack_Select
    @track_id  int = NULL,
    @branch_id int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT t.track_id, t.track_name, t.[description], t.duration_months,
           t.branch_id, b.branch_name
    FROM dbo.Track  AS t
    JOIN dbo.Branch AS b ON b.branch_id = t.branch_id
    WHERE (@track_id  IS NULL OR t.track_id  = @track_id)
      AND (@branch_id IS NULL OR t.branch_id = @branch_id)
    ORDER BY t.track_id
    OPTION (RECOMPILE);
END;
GO


DECLARE @id int;
EXEC dbo.SPTrack_Insert @branch_id = 1, @track_name = N'Data Engineering',
     @duration_months = 9, @track_id = @id OUTPUT;

EXEC dbo.SPTrack_Update @track_id = 12 , @branch_id = 1 , @track_name = N'Data Analysis';


EXEC dbo.SPTrack_Delete @track_id = 12;

EXEC dbo.SPTrack_Select;
