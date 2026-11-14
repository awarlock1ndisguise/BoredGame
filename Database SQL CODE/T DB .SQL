IF DB_ID('BoardGameDB') IS NULL
    CREATE DATABASE BoardGameDB;
GO
USE BoardGameDB;
GO

-- 2.1 GAME_TYPE
CREATE TABLE GAME_TYPE (
    GameTypeID  INT IDENTITY(1,1) NOT NULL,
    TypeName    VARCHAR(50)       NOT NULL,
    CONSTRAINT PK_GAME_TYPE PRIMARY KEY (GameTypeID),
    CONSTRAINT UQ_GAME_TYPE_TypeName UNIQUE (TypeName)
);
GO

-- 2.2 STORE
CREATE TABLE STORE (
    StoreID    INT IDENTITY(1,1) NOT NULL,
    StoreName  VARCHAR(100)      NOT NULL,
    Website    VARCHAR(255)      NULL,
    Location   VARCHAR(150)      NULL,
    CONSTRAINT PK_STORE PRIMARY KEY (StoreID),
    CONSTRAINT UQ_STORE_StoreName UNIQUE (StoreName)
);
GO

/* --- TEMPORARY STUB: only run this if Moontaha's COUNTRY table does not exist yet.
       Delete it once her real table is in place. ---
CREATE TABLE COUNTRY (
    CountryID    INT IDENTITY(1,1) PRIMARY KEY,
    CountryName  VARCHAR(100) NOT NULL UNIQUE
);
*/

-- 2.3 GAME   (needs GAME_TYPE and COUNTRY to exist first)
CREATE TABLE GAME (
    GameID           INT IDENTITY(1,1) NOT NULL,
    GameName         VARCHAR(100)      NOT NULL,
    Description      VARCHAR(1000)     NULL,
    Rules            VARCHAR(2000)     NULL,
    MinPlayers       INT               NOT NULL,
    MaxPlayers       INT               NOT NULL,
    PlayTimeMinutes  INT               NULL,
    GameTypeID       INT               NOT NULL,
    CountryID        INT               NOT NULL,
    CONSTRAINT PK_GAME PRIMARY KEY (GameID),
    CONSTRAINT UQ_GAME_GameName UNIQUE (GameName),
    CONSTRAINT FK_GAME_GAME_TYPE FOREIGN KEY (GameTypeID)
        REFERENCES GAME_TYPE (GameTypeID),
    CONSTRAINT FK_GAME_COUNTRY FOREIGN KEY (CountryID)
        REFERENCES COUNTRY (CountryID),
    CONSTRAINT CK_GAME_MinPlayers CHECK (MinPlayers >= 1),
    CONSTRAINT CK_GAME_MaxPlayers CHECK (MaxPlayers >= MinPlayers),
    CONSTRAINT CK_GAME_PlayTime   CHECK (PlayTimeMinutes IS NULL OR PlayTimeMinutes > 0)
);
GO


/* =====================================================================
   3. SAMPLE DATA
   NOTE: GAME inserts look up CountryID by name, so Moontaha's COUNTRY table
   must already contain these countries (column assumed to be CountryName):
     United States, United Kingdom, India, Czech Republic, Australia, Egypt
   ===================================================================== */

-- 3.1 GAME_TYPE
INSERT INTO GAME_TYPE (TypeName) VALUES
('Strategy'),
('Party'),
('Card'),
('Cooperative'),     -- no games yet (allowed)
('Trivia'),          -- no games yet (allowed)
('Mystery'),
('Family'),
('Dexterity');
GO

-- 3.2 STORE
INSERT INTO STORE (StoreName, Website, Location) VALUES
('Target',           'https://www.target.com',          'Sterling Heights, MI'),
('Walmart',          'https://www.walmart.com',         'Sterling Heights, MI'),
('Meijer',           'https://www.meijer.com',          'Sterling Heights, MI'),
('Amazon',           'https://www.amazon.com',          'Online'),
('Barnes & Noble',   'https://www.barnesandnoble.com',  'Sterling Heights, MI'),
('Local Toy Store',  NULL,                              'Detroit, MI'),
('Corner Game Cafe', NULL,                              'Royal Oak, MI');   -- sells no games yet (allowed)
GO

-- 3.3 GAME  (18 games from the team research document)
INSERT INTO GAME (GameName, Description, Rules, MinPlayers, MaxPlayers, PlayTimeMinutes, GameTypeID, CountryID) VALUES
('Clue',
 'Murder mystery deduction game. Players work out who committed the murder, with what weapon, and in which room.',
 'Suggestions must involve the room the player is in. Keep your cards secret. Show only one matching card when answering a suggestion. A wrong final accusation can prevent that player from winning.',
 3, 6, 45,
 (SELECT GameTypeID FROM GAME_TYPE WHERE TypeName = 'Mystery'),
 (SELECT CountryID FROM COUNTRY WHERE CountryName = 'United Kingdom')),

('Scrabble',
 'Word building game where players use letter tiles to create words on a crossword-style board.',
 'Each player starts with seven tiles. The first word must cross the center. Words must connect to existing words. Blank tiles are worth zero. Highest score wins.',
 2, 4, 90,
 (SELECT GameTypeID FROM GAME_TYPE WHERE TypeName = 'Strategy'),
 (SELECT CountryID FROM COUNTRY WHERE CountryName = 'United States')),

('Monopoly',
 'Property trading game where players buy properties, collect rent, build houses and hotels, and bankrupt opponents.',
 'Collect money when passing Go. Pay rent on opponents'' properties. Properties can be traded or mortgaged. Build houses evenly within a color group. Last solvent player wins.',
 2, 8, 120,
 (SELECT GameTypeID FROM GAME_TYPE WHERE TypeName = 'Strategy'),
 (SELECT CountryID FROM COUNTRY WHERE CountryName = 'United States')),

('Chess',
 'One of the world''s best known strategy games. Two players command opposing armies and try to checkmate the enemy king.',
 'White moves first. The king cannot move into check. Knights can jump over pieces. Special moves include castling, promotion, and en passant.',
 2, 2, 60,
 (SELECT GameTypeID FROM GAME_TYPE WHERE TypeName = 'Strategy'),
 (SELECT CountryID FROM COUNTRY WHERE CountryName = 'India')),

('Codenames',
 'Team-based word association game. Spymasters give one-word clues to help their team find its secret agents.',
 'Spymaster gives a one-word clue and a number. Guessing an opponent card helps the opponent, a neutral card ends the turn, and the assassin loses the game. First team to find all its agents wins.',
 4, 8, 15,
 (SELECT GameTypeID FROM GAME_TYPE WHERE TypeName = 'Party'),
 (SELECT CountryID FROM COUNTRY WHERE CountryName = 'Czech Republic')),

('The Game of Life',
 'Family board game simulating life decisions such as education, careers, homes, marriage, children, and retirement.',
 'Spin the wheel and move that many spaces. Follow the instructions on the space you land on. Pay or collect money when required. The player with the most money at retirement wins.',
 2, 4, 60,
 (SELECT GameTypeID FROM GAME_TYPE WHERE TypeName = 'Family'),
 (SELECT CountryID FROM COUNTRY WHERE CountryName = 'United States')),

('Battleship',
 'Two-player guessing and strategy game. Players secretly place ships and try to find and sink the opponent''s fleet.',
 'Place ships following the placement rules. Call one coordinate per turn. The opponent announces hit or miss. A ship sinks when all its spaces are hit. First to sink the whole fleet wins.',
 2, 2, 30,
 (SELECT GameTypeID FROM GAME_TYPE WHERE TypeName = 'Strategy'),
 (SELECT CountryID FROM COUNTRY WHERE CountryName = 'United States')),

('Connect 4',
 'Quick two-player strategy game. Drop colored discs into a vertical grid to connect four in a row.',
 'One disc per turn. Discs fall to the lowest open space. Four in a row horizontally, vertically, or diagonally wins. A full board with no winner is a draw.',
 2, 2, 10,
 (SELECT GameTypeID FROM GAME_TYPE WHERE TypeName = 'Strategy'),
 (SELECT CountryID FROM COUNTRY WHERE CountryName = 'United States')),

('Operation',
 'Dexterity game where players act as doctors removing funny objects from a patient with tweezers.',
 'Use the tweezers to remove objects without touching the metal edges. A buzz means you lose the turn. Successful operations earn money. Most money wins in competitive play.',
 1, 6, 20,
 (SELECT GameTypeID FROM GAME_TYPE WHERE TypeName = 'Dexterity'),
 (SELECT CountryID FROM COUNTRY WHERE CountryName = 'United States')),

('Sorry!',
 'Race game where players move pawns around the board while sending opponents'' pawns back to Start.',
 'Draw a card and follow its movement. Landing on an opponent sends that pawn back to Start. Follow the requirements for leaving Start. First to get all four pawns Home wins.',
 2, 4, 45,
 (SELECT GameTypeID FROM GAME_TYPE WHERE TypeName = 'Family'),
 (SELECT CountryID FROM COUNTRY WHERE CountryName = 'United Kingdom')),

('Trouble',
 'Simple racing game famous for its Pop-O-Matic dice roller. Race four pieces around the board.',
 'Press the Pop-O-Matic bubble and move the number shown. Some rolls let you enter the board. Landing on an opponent sends that piece back. First to get all four pieces Home wins.',
 2, 4, 30,
 (SELECT GameTypeID FROM GAME_TYPE WHERE TypeName = 'Family'),
 (SELECT CountryID FROM COUNTRY WHERE CountryName = 'United States')),

('Guess Who?',
 'Two-player deduction game. Ask yes or no questions to figure out the opponent''s secret character.',
 'Questions must be answerable with yes or no. Eliminate characters that do not match the answers. Do not see the opponent''s character. A correct final guess wins.',
 2, 2, 15,
 (SELECT GameTypeID FROM GAME_TYPE WHERE TypeName = 'Mystery'),
 (SELECT CountryID FROM COUNTRY WHERE CountryName = 'United Kingdom')),

('Jenga',
 'Dexterity game where players remove wooden blocks from a tower and stack them on top without making it fall.',
 'Build a tower of three blocks per level. Use one hand at a time. Remove one block per turn and place it on top. The player who makes the tower fall loses.',
 1, 8, 20,
 (SELECT GameTypeID FROM GAME_TYPE WHERE TypeName = 'Dexterity'),
 (SELECT CountryID FROM COUNTRY WHERE CountryName = 'United Kingdom')),

('Mancala',
 'Family of ancient counting and strategy games played with stones or beads on a board of pits.',
 'Pick one of your pits and sow its stones one at a time into following pits. Capturing rules depend on the version. The game ends when one side is empty. Most captured stones wins.',
 2, 2, 30,
 (SELECT GameTypeID FROM GAME_TYPE WHERE TypeName = 'Strategy'),
 (SELECT CountryID FROM COUNTRY WHERE CountryName = 'Egypt')),

('Uno',
 'Fast-paced card game. Be the first to get rid of all the cards in your hand by matching color, number, or symbol.',
 'Each player starts with 7 cards. Match the top discard by color, number, or symbol. If you cannot play, draw a card. Say UNO when you have one card left. Traditional games are won at 500 points.',
 2, 10, 30,
 (SELECT GameTypeID FROM GAME_TYPE WHERE TypeName = 'Card'),
 (SELECT CountryID FROM COUNTRY WHERE CountryName = 'United States')),

('Sushi Go!',
 'Quick card drafting game. Collect different sushi cards for points and pass the rest of your hand along.',
 'Everyone secretly picks one card, reveals at the same time, then passes the remaining hand. Different sushi cards score in different ways. Play multiple rounds. Highest total score wins.',
 2, 5, 15,
 (SELECT GameTypeID FROM GAME_TYPE WHERE TypeName = 'Card'),
 (SELECT CountryID FROM COUNTRY WHERE CountryName = 'Australia')),

('Go Fish',
 'Classic children''s card game. Collect sets of four matching cards by asking other players for specific ranks.',
 'Ask another player for a rank you already hold. If they have it, they must give all of that rank. If not, they say Go Fish and you draw. Completed sets go face up. Most sets wins.',
 2, 6, 15,
 (SELECT GameTypeID FROM GAME_TYPE WHERE TypeName = 'Card'),
 (SELECT CountryID FROM COUNTRY WHERE CountryName = 'United Kingdom'));
GO


/* =====================================================================
   4. GAME_STORE LINKS  (run only AFTER Nashitat's GAME_STORE table exists)
   Based on the "Where to Buy" sections of the research document.
   Uno is intentionally left with no store (a game may exist without a store).
   Price is optional, so it is left NULL.
   ===================================================================== */
INSERT INTO GAME_STORE (GameID, StoreID)
SELECT g.GameID, s.StoreID
FROM (VALUES
    ('Clue','Target'),('Clue','Walmart'),('Clue','Meijer'),('Clue','Amazon'),
    ('Scrabble','Target'),('Scrabble','Walmart'),('Scrabble','Meijer'),('Scrabble','Barnes & Noble'),
    ('Monopoly','Target'),('Monopoly','Walmart'),('Monopoly','Meijer'),('Monopoly','Amazon'),
    ('Chess','Target'),('Chess','Walmart'),('Chess','Barnes & Noble'),('Chess','Amazon'),
    ('Codenames','Target'),('Codenames','Walmart'),('Codenames','Barnes & Noble'),('Codenames','Amazon'),
    ('The Game of Life','Target'),('The Game of Life','Walmart'),('The Game of Life','Meijer'),('The Game of Life','Amazon'),
    ('Battleship','Target'),('Battleship','Walmart'),('Battleship','Meijer'),('Battleship','Amazon'),('Battleship','Local Toy Store'),
    ('Connect 4','Target'),('Connect 4','Walmart'),('Connect 4','Meijer'),('Connect 4','Amazon'),('Connect 4','Local Toy Store'),
    ('Operation','Target'),('Operation','Walmart'),('Operation','Meijer'),('Operation','Amazon'),('Operation','Local Toy Store'),
    ('Sorry!','Target'),('Sorry!','Walmart'),('Sorry!','Amazon'),('Sorry!','Meijer'),('Sorry!','Local Toy Store'),
    ('Trouble','Target'),('Trouble','Walmart'),('Trouble','Amazon'),('Trouble','Meijer'),('Trouble','Local Toy Store'),
    ('Guess Who?','Target'),('Guess Who?','Walmart'),('Guess Who?','Amazon'),('Guess Who?','Meijer'),('Guess Who?','Local Toy Store'),
    ('Jenga','Target'),('Jenga','Walmart'),('Jenga','Amazon'),('Jenga','Meijer'),('Jenga','Local Toy Store'),
    ('Mancala','Target'),('Mancala','Walmart'),('Mancala','Amazon'),('Mancala','Barnes & Noble'),
    ('Sushi Go!','Target'),('Sushi Go!','Walmart'),('Sushi Go!','Amazon'),
    ('Go Fish','Target'),('Go Fish','Walmart'),('Go Fish','Amazon')
) AS v (GameName, StoreName)
JOIN GAME  g ON g.GameName  = v.GameName
JOIN STORE s ON s.StoreName = v.StoreName;
GO


/* =====================================================================
   5. INDEXES  (speed up the website's searches and joins)
   ===================================================================== */
CREATE INDEX IX_GAME_GameTypeID ON GAME (GameTypeID);
CREATE INDEX IX_GAME_CountryID  ON GAME (CountryID);
CREATE INDEX IX_GAME_Players    ON GAME (MinPlayers, MaxPlayers);
GO


/* =====================================================================
   6. VIEWS
   ===================================================================== */

-- Game catalog used by the "Browse Games" page (needs COUNTRY)
CREATE VIEW vw_GameCatalog AS
SELECT g.GameID, g.GameName, g.Description, g.MinPlayers, g.MaxPlayers,
       g.PlayTimeMinutes, t.TypeName, c.CountryName
FROM GAME g
JOIN GAME_TYPE t ON g.GameTypeID = t.GameTypeID
JOIN COUNTRY   c ON g.CountryID  = c.CountryID;
GO


/* =====================================================================
   7. STORED PROCEDURES  (the website calls these; they handle errors)
   ===================================================================== */

-- 7.1 Search / filter games (any parameter may be NULL to skip that filter)
CREATE PROCEDURE sp_SearchGames
    @SearchText VARCHAR(100) = NULL,
    @TypeName   VARCHAR(50)  = NULL,
    @Players    INT          = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT GameID, GameName, Description, MinPlayers, MaxPlayers, PlayTimeMinutes, TypeName, CountryName
    FROM vw_GameCatalog
    WHERE (@SearchText IS NULL OR GameName LIKE '%' + @SearchText + '%')
      AND (@TypeName   IS NULL OR TypeName = @TypeName)
      AND (@Players    IS NULL OR @Players BETWEEN MinPlayers AND MaxPlayers)
    ORDER BY GameName;
END;
GO

-- 7.2 Add a new game (INSERT from the website, with error handling)
CREATE PROCEDURE sp_AddGame
    @GameName        VARCHAR(100),
    @Description     VARCHAR(1000) = NULL,
    @Rules           VARCHAR(2000) = NULL,
    @MinPlayers      INT,
    @MaxPlayers      INT,
    @PlayTimeMinutes INT           = NULL,
    @TypeName        VARCHAR(50),
    @CountryName     VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @TypeID INT, @CountryID INT;
        SELECT @TypeID    = GameTypeID FROM GAME_TYPE WHERE TypeName    = @TypeName;
        SELECT @CountryID = CountryID  FROM COUNTRY   WHERE CountryName = @CountryName;

        IF @TypeID IS NULL
            THROW 50001, 'Game type does not exist.', 1;
        IF @CountryID IS NULL
            THROW 50002, 'Country does not exist.', 1;

        INSERT INTO GAME (GameName, Description, Rules, MinPlayers, MaxPlayers, PlayTimeMinutes, GameTypeID, CountryID)
        VALUES (@GameName, @Description, @Rules, @MinPlayers, @MaxPlayers, @PlayTimeMinutes, @TypeID, @CountryID);

        SELECT SCOPE_IDENTITY() AS NewGameID;
    END TRY
    BEGIN CATCH
        -- Duplicate name (2627) or CHECK violation (547) are reported by the constraint itself
        THROW;
    END CATCH
END;
GO

-- 7.3 Update a game's description
CREATE PROCEDURE sp_UpdateGameDescription
    @GameID      INT,
    @Description VARCHAR(1000)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        UPDATE GAME SET Description = @Description WHERE GameID = @GameID;
        IF @@ROWCOUNT = 0
            THROW 50003, 'No game found with that GameID.', 1;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

-- 7.4 Add a store
CREATE PROCEDURE sp_AddStore
    @StoreName VARCHAR(100),
    @Website   VARCHAR(255) = NULL,
    @Location  VARCHAR(150) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        INSERT INTO STORE (StoreName, Website, Location) VALUES (@StoreName, @Website, @Location);
        SELECT SCOPE_IDENTITY() AS NewStoreID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

-- Example calls
EXEC sp_SearchGames @SearchText = 'cl';
EXEC sp_SearchGames @TypeName = 'Card';
EXEC sp_SearchGames @Players = 5;
GO


/* =====================================================================
   8. REPORTING QUERIES
   ===================================================================== */

-- Q1. Browse all games with their type
SELECT g.GameName, t.TypeName, g.MinPlayers, g.MaxPlayers, g.PlayTimeMinutes
FROM GAME g
JOIN GAME_TYPE t ON g.GameTypeID = t.GameTypeID
ORDER BY g.GameName;

-- Q2. Search games by name
SELECT GameID, GameName, Description
FROM GAME
WHERE GameName LIKE '%cl%';

-- Q3. Games that fit a group of 5 players
SELECT GameName, MinPlayers, MaxPlayers
FROM GAME
WHERE 5 BETWEEN MinPlayers AND MaxPlayers
ORDER BY GameName;

-- Q4. Number of games per type (includes types with no games)
SELECT t.TypeName, COUNT(g.GameID) AS NumGames
FROM GAME_TYPE t
LEFT JOIN GAME g ON t.GameTypeID = g.GameTypeID
GROUP BY t.TypeName
ORDER BY NumGames DESC;

-- Q5. Quick games (30 minutes or less), shortest first
SELECT GameName, PlayTimeMinutes
FROM GAME
WHERE PlayTimeMinutes <= 30
ORDER BY PlayTimeMinutes, GameName;

-- Q6. Two-player-only games
SELECT GameName, TypeName
FROM vw_GameCatalog
WHERE MinPlayers = 2 AND MaxPlayers = 2;

-- Q7. Average play time and player range by game type
SELECT t.TypeName,
       COUNT(g.GameID)         AS NumGames,
       AVG(g.PlayTimeMinutes)  AS AvgPlayTime,
       MIN(g.MinPlayers)       AS FewestPlayers,
       MAX(g.MaxPlayers)       AS MostPlayers
FROM GAME_TYPE t
JOIN GAME g ON t.GameTypeID = g.GameTypeID
GROUP BY t.TypeName
HAVING COUNT(g.GameID) >= 2
ORDER BY AvgPlayTime;

-- Q8. Game types that have no games yet
SELECT t.TypeName
FROM GAME_TYPE t
WHERE NOT EXISTS (SELECT 1 FROM GAME g WHERE g.GameTypeID = t.GameTypeID);

-- Q9. Games by country of origin (needs COUNTRY)
SELECT c.CountryName, COUNT(*) AS NumGames
FROM GAME g
JOIN COUNTRY c ON g.CountryID = c.CountryID
GROUP BY c.CountryName
ORDER BY NumGames DESC;

-- ---- Queries below need GAME_STORE (Nashitat) ----

-- Q10. Stores that sell a given game
SELECT s.StoreName, s.Website, gs.Price
FROM GAME g
JOIN GAME_STORE gs ON g.GameID  = gs.GameID
JOIN STORE s       ON gs.StoreID = s.StoreID
WHERE g.GameName = 'Clue';

-- Q11. Number of games each store sells (includes stores with none)
SELECT s.StoreName, COUNT(gs.GameID) AS NumGames
FROM STORE s
LEFT JOIN GAME_STORE gs ON s.StoreID = gs.StoreID
GROUP BY s.StoreName
ORDER BY NumGames DESC;

-- Q12. Games not sold at any store
SELECT g.GameName
FROM GAME g
LEFT JOIN GAME_STORE gs ON g.GameID = gs.GameID
WHERE gs.GameID IS NULL;

-- Q13. Games sold at Target AND Barnes & Noble
SELECT g.GameName
FROM GAME g
JOIN GAME_STORE gs ON g.GameID = gs.GameID
JOIN STORE s       ON gs.StoreID = s.StoreID
WHERE s.StoreName IN ('Target', 'Barnes & Noble')
GROUP BY g.GameName
HAVING COUNT(DISTINCT s.StoreID) = 2;

-- Q14. Card games with where to buy them
SELECT g.GameName, s.StoreName
FROM GAME g
JOIN GAME_TYPE t   ON g.GameTypeID = t.GameTypeID
JOIN GAME_STORE gs ON g.GameID = gs.GameID
JOIN STORE s       ON gs.StoreID = s.StoreID
WHERE t.TypeName = 'Card'
ORDER BY g.GameName, s.StoreName;
GO
