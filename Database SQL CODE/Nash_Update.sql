-- Updates the existing BoredGames database.
-- Replaces MinPlayers and MaxPlayers with Players.
-- Preserves existing game data.
-- Updates the views, stored procedures, and index.
-- Adds the image column and assigns game images.
-- Run this file in SSMS after pulling the latest GitHub changes.



USE BoredGames;
GO

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    -- Add Players column if missing
    IF COL_LENGTH('dbo.GAME', 'Players') IS NULL
        ALTER TABLE dbo.GAME ADD Players VARCHAR(50) NULL;

    -- Preserve existing player information
    IF COL_LENGTH('dbo.GAME', 'MinPlayers') IS NOT NULL
       AND COL_LENGTH('dbo.GAME', 'MaxPlayers') IS NOT NULL
    BEGIN
        EXEC('
            UPDATE dbo.GAME
            SET Players = CONCAT(MinPlayers, ''-'', MaxPlayers)
            WHERE Players IS NULL OR TRIM(Players) = '''';
        ');
    END;

    -- Check player data before changing columns
    IF EXISTS (
        SELECT 1 FROM dbo.GAME
        WHERE Players IS NULL
           OR TRIM(Players) = ''
           OR DATALENGTH(Players) > 20
    )
        THROW 50010, 'Invalid or missing player information.', 1;

    -- Add image column if missing
    IF COL_LENGTH('dbo.GAME', 'ImageFile') IS NULL
        ALTER TABLE dbo.GAME ADD ImageFile VARCHAR(255) NULL;

    -- Update game catalog view
    EXEC('
        CREATE OR ALTER VIEW dbo.vw_GameCatalog AS
        SELECT g.GAME_ID, g.GameName, g.Description,
               g.Players, g.PlayTimeMinutes,
               t.TypeName, c.COUNTRY_NAME
        FROM dbo.GAME g
        JOIN dbo.GAME_TYPE t
            ON g.GameTypeID = t.GameTypeID
        JOIN dbo.COUNTRY c
            ON g.COUNTRY_ID = c.COUNTRY_ID;
    ');

    -- Update search procedure
    EXEC('
        CREATE OR ALTER PROCEDURE dbo.sp_SearchGames
            @SearchText VARCHAR(100) = NULL,
            @TypeName VARCHAR(50) = NULL,
            @Players INT = NULL
        AS
        BEGIN
            SET NOCOUNT ON;

            SELECT GAME_ID, GameName, Description,
                   Players, PlayTimeMinutes,
                   TypeName, COUNTRY_NAME
            FROM dbo.vw_GameCatalog
            WHERE (@SearchText IS NULL
                OR GameName LIKE ''%'' + @SearchText + ''%'')
              AND (@TypeName IS NULL OR TypeName = @TypeName)
              AND (
                  @Players IS NULL
                  OR @Players BETWEEN
                      TRY_CONVERT(INT, LEFT(Players,
                          CHARINDEX(''-'', Players + ''-'') - 1))
                      AND COALESCE(
                          TRY_CONVERT(INT, NULLIF(
                              SUBSTRING(Players,
                              CHARINDEX(''-'', Players + ''-'') + 1, 20),
                              '''')),
                          TRY_CONVERT(INT, Players)
                      )
              )
            ORDER BY GameName;
        END;
    ');

    -- Update Add Game procedure
    EXEC('
        CREATE OR ALTER PROCEDURE dbo.sp_AddGame
            @GameName VARCHAR(100),
            @Description VARCHAR(1000) = NULL,
            @Rules VARCHAR(2000) = NULL,
            @Players VARCHAR(20),
            @PlayTimeMinutes INT = NULL,
            @TypeName VARCHAR(50),
            @Country_Name VARCHAR(100)
        AS
        BEGIN
            SET NOCOUNT ON;

            DECLARE @TypeID INT;
            DECLARE @CountryID INT;

            SELECT @TypeID = GameTypeID
            FROM dbo.GAME_TYPE
            WHERE TypeName = @TypeName;

            SELECT @CountryID = COUNTRY_ID
            FROM dbo.COUNTRY
            WHERE COUNTRY_NAME = @Country_Name;

            IF @TypeID IS NULL
                THROW 50001, ''Game type does not exist.'', 1;

            IF @CountryID IS NULL
                THROW 50002, ''Country does not exist.'', 1;

            INSERT INTO dbo.GAME
                (GameName, Description, Rules, Players,
                 PlayTimeMinutes, GameTypeID, COUNTRY_ID)
            VALUES
                (@GameName, @Description, @Rules, @Players,
                 @PlayTimeMinutes, @TypeID, @CountryID);

            SELECT SCOPE_IDENTITY() AS New_Game_ID;
        END;
    ');

    -- Remove old index and constraints
    DROP INDEX IF EXISTS IX_GAME_Players ON dbo.GAME;

    IF OBJECT_ID('dbo.CK_GAME_MinPlayers', 'C') IS NOT NULL
    ALTER TABLE dbo.GAME
    DROP CONSTRAINT CK_GAME_MinPlayers;

IF OBJECT_ID('dbo.CK_GAME_MaxPlayers', 'C') IS NOT NULL
    ALTER TABLE dbo.GAME
    DROP CONSTRAINT CK_GAME_MaxPlayers;

    -- Remove old player columns
    IF COL_LENGTH('dbo.GAME', 'MinPlayers') IS NOT NULL
        ALTER TABLE dbo.GAME DROP COLUMN MinPlayers;

    IF COL_LENGTH('dbo.GAME', 'MaxPlayers') IS NOT NULL
        ALTER TABLE dbo.GAME DROP COLUMN MaxPlayers;

    -- Update Players column
    ALTER TABLE dbo.GAME
    ALTER COLUMN Players VARCHAR(20) NOT NULL;

    -- Recreate player index
    CREATE INDEX IX_GAME_Players
    ON dbo.GAME (Players);

    -- Assign game images
    UPDATE dbo.GAME SET ImageFile = 'CLUE.jpg' WHERE GameName = 'Clue';
    UPDATE dbo.GAME SET ImageFile = 'SCRABBLE.jpg' WHERE GameName = 'Scrabble';
    UPDATE dbo.GAME SET ImageFile = 'MONOPOLY.jpg' WHERE GameName = 'Monopoly';
    UPDATE dbo.GAME SET ImageFile = 'CHESS.jpg' WHERE GameName = 'Chess';
    UPDATE dbo.GAME SET ImageFile = 'CODENAMES.jpg' WHERE GameName = 'Codenames';
    UPDATE dbo.GAME SET ImageFile = 'THE-GAME-OF-LIFE.jpg' WHERE GameName = 'The Game of Life';
    UPDATE dbo.GAME SET ImageFile = 'BATTLESHIP.jpg' WHERE GameName = 'Battleship';
    UPDATE dbo.GAME SET ImageFile = 'CONNECT-4.jpg' WHERE GameName = 'Connect 4';
    UPDATE dbo.GAME SET ImageFile = 'OPERATION.jpg' WHERE GameName = 'Operation';
    UPDATE dbo.GAME SET ImageFile = 'SORRY.jpg' WHERE GameName = 'Sorry!';
    UPDATE dbo.GAME SET ImageFile = 'TROUBLE.jpg' WHERE GameName = 'Trouble';
    UPDATE dbo.GAME SET ImageFile = 'GUESS-WHO.jpg' WHERE GameName = 'Guess Who?';
    UPDATE dbo.GAME SET ImageFile = 'JENGA.jpg' WHERE GameName = 'Jenga';
    UPDATE dbo.GAME SET ImageFile = 'MANCALA.jpg' WHERE GameName = 'Mancala';
    UPDATE dbo.GAME SET ImageFile = 'UNO.jpg' WHERE GameName = 'Uno';
    UPDATE dbo.GAME SET ImageFile = 'SUSHI-GO.jpg' WHERE GameName = 'Sushi Go!';
    UPDATE dbo.GAME SET ImageFile = 'GO-FISH.jpg' WHERE GameName = 'Go Fish';

    COMMIT TRANSACTION;

    PRINT 'Database updated successfully.';

END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO