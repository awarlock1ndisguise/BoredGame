USE BoredGames;
GO

INSERT INTO COUNTRY (COUNTRY_NAME)
VALUES ('United Kingdom');

INSERT INTO COUNTRY (COUNTRY_NAME)
VALUES ('United States');

INSERT INTO COUNTRY (COUNTRY_NAME)
VALUES ('India');

INSERT INTO COUNTRY (COUNTRY_NAME)
VALUES ('Czech Republic');

INSERT INTO COUNTRY (COUNTRY_NAME)
VALUES ('Egypt');

INSERT INTO COUNTRY (COUNTRY_NAME)
VALUES ('Australia');
GO



CREATE TABLE GAME_TYPE (
    GameTypeID INT IDENTITY(1,1) PRIMARY KEY,
    TypeName VARCHAR(50) NOT NULL UNIQUE
);
GO


CREATE TABLE STORE (
    StoreID INT IDENTITY(1,1) PRIMARY KEY,
    StoreName VARCHAR(100) NOT NULL UNIQUE,
    Website VARCHAR(255),
    Location VARCHAR(150)
);
GO


CREATE TABLE GAME (
    GAME_ID INT IDENTITY(1,1) PRIMARY KEY,
    GameName VARCHAR(100) NOT NULL UNIQUE,
    Description VARCHAR(1000),
    Rules VARCHAR(2000),
    Players VARCHAR(20) NOT NULL,
    PlayTimeMinutes INT,
    GameTypeID INT NOT NULL,
    COUNTRY_ID INT NOT NULL,
    ImageFile VARCHAR(255) NULL,

    CONSTRAINT FK_GAME_GAME_TYPE
        FOREIGN KEY (GameTypeID)
        REFERENCES GAME_TYPE (GameTypeID),

    CONSTRAINT FK_GAME_COUNTRY
        FOREIGN KEY (COUNTRY_ID)
        REFERENCES COUNTRY (COUNTRY_ID),

    CONSTRAINT CK_GAME_PlayTime
        CHECK (PlayTimeMinutes IS NULL OR PlayTimeMinutes > 0)
);
GO


INSERT INTO GAME_TYPE (TypeName) VALUES ('Strategy');
INSERT INTO GAME_TYPE (TypeName) VALUES ('Party');
INSERT INTO GAME_TYPE (TypeName) VALUES ('Card');
INSERT INTO GAME_TYPE (TypeName) VALUES ('Cooperative');
INSERT INTO GAME_TYPE (TypeName) VALUES ('Trivia');
INSERT INTO GAME_TYPE (TypeName) VALUES ('Mystery');
INSERT INTO GAME_TYPE (TypeName) VALUES ('Family');
INSERT INTO GAME_TYPE (TypeName) VALUES ('Dexterity');
GO


INSERT INTO STORE (StoreName, Website, Location)
VALUES ('Target', 'https://www.target.com', 'Sterling Heights, MI');

INSERT INTO STORE (StoreName, Website, Location)
VALUES ('Walmart', 'https://www.walmart.com', 'Sterling Heights, MI');

INSERT INTO STORE (StoreName, Website, Location)
VALUES ('Meijer', 'https://www.meijer.com', 'Sterling Heights, MI');

INSERT INTO STORE (StoreName, Website, Location)
VALUES ('Amazon', 'https://www.amazon.com', 'Online');

INSERT INTO STORE (StoreName, Website, Location)
VALUES ('Barnes & Noble', 'https://www.barnesandnoble.com', 'Sterling Heights, MI');

INSERT INTO STORE (StoreName, Website, Location)
VALUES ('Local Toy Store', NULL, 'Detroit, MI');

INSERT INTO STORE (StoreName, Website, Location)
VALUES ('Corner Game Cafe', NULL, 'Royal Oak, MI');
GO


INSERT INTO GAME
(GameName, Description, Rules, Players, PlayTimeMinutes, GameTypeID, COUNTRY_ID)
VALUES (
'Clue',
'Murder mystery deduction game. Players work out who committed the murder, with what weapon, and in which room.',
'Suggestions must involve the room the player is in. Keep your cards secret. Show only one matching card when answering a suggestion. A wrong final accusation can prevent that player from winning.',
'3-6', 45,
(SELECT GameTypeID FROM GAME_TYPE WHERE TypeName = 'Mystery'),
(SELECT COUNTRY_ID FROM COUNTRY WHERE COUNTRY_NAME = 'United Kingdom')
);

INSERT INTO GAME
(GameName, Description, Rules, Players, PlayTimeMinutes, GameTypeID, COUNTRY_ID)
VALUES (
'Scrabble',
'Word building game where players use letter tiles to create words on a crossword-style board.',
'Each player starts with seven tiles. The first word must cross the center. Words must connect to existing words. Blank tiles are worth zero. Highest score wins.',
'2-4', 90,
(SELECT GameTypeID FROM GAME_TYPE WHERE TypeName = 'Strategy'),
(SELECT COUNTRY_ID FROM COUNTRY WHERE COUNTRY_NAME = 'United States')
);

INSERT INTO GAME
(GameName, Description, Rules, Players, PlayTimeMinutes, GameTypeID, COUNTRY_ID)
VALUES (
'Monopoly',
'Property trading game where players buy properties, collect rent, build houses and hotels, and bankrupt opponents.',
'Collect money when passing Go. Pay rent on opponents'' properties. Properties can be traded or mortgaged. Build houses evenly within a color group. Last solvent player wins.',
'2-8', 120,
(SELECT GameTypeID FROM GAME_TYPE WHERE TypeName = 'Strategy'),
(SELECT COUNTRY_ID FROM COUNTRY WHERE COUNTRY_NAME = 'United States')
);


INSERT INTO GAME
(GameName, Description, Rules, Players, PlayTimeMinutes, GameTypeID, COUNTRY_ID)
VALUES (
'Chess',
'One of the world''s best known strategy games. Two players command opposing armies and try to checkmate the enemy king.',
'White moves first. The king cannot move into check. Knights can jump over pieces. Special moves include castling, promotion, and en passant.',
'2', 60,
(SELECT GameTypeID FROM GAME_TYPE WHERE TypeName = 'Strategy'),
(SELECT COUNTRY_ID FROM COUNTRY WHERE COUNTRY_NAME = 'India')
);



INSERT INTO GAME
(GameName, Description, Rules, Players, PlayTimeMinutes, GameTypeID, COUNTRY_ID)
VALUES (
'Codenames',
'Team-based word association game. Spymasters give one-word clues to help their team find its secret agents.',
'Spymaster gives a one-word clue and a number. Guessing an opponent card helps the opponent, a neutral card ends the turn, and the assassin loses the game. First team to find all its agents wins.',
'4-8', 15,
(SELECT GameTypeID FROM GAME_TYPE WHERE TypeName = 'Party'),
(SELECT COUNTRY_ID FROM COUNTRY WHERE COUNTRY_NAME = 'Czech Republic')
);

INSERT INTO GAME
(GameName, Description, Rules, Players, PlayTimeMinutes, GameTypeID, COUNTRY_ID)
VALUES (
'The Game of Life',
'Family board game simulating life decisions such as education, careers, homes, marriage, children, and retirement.',
'Spin the wheel and move that many spaces. Follow the instructions on the space you land on. Pay or collect money when required. The player with the most money at retirement wins.',
'2-4', 60,
(SELECT GameTypeID FROM GAME_TYPE WHERE TypeName = 'Family'),
(SELECT COUNTRY_ID FROM COUNTRY WHERE COUNTRY_NAME = 'United States')
);


INSERT INTO GAME
(GameName, Description, Rules, Players, PlayTimeMinutes, GameTypeID, COUNTRY_ID)
VALUES (
'Battleship',
'Two-player guessing and strategy game. Players secretly place ships and try to find and sink the opponent''s fleet.',
'Place ships following the placement rules. Call one coordinate per turn. The opponent announces hit or miss. A ship sinks when all its spaces are hit. First to sink the whole fleet wins.',
'2', 30,
(SELECT GameTypeID FROM GAME_TYPE WHERE TypeName = 'Strategy'),
(SELECT COUNTRY_ID FROM COUNTRY WHERE COUNTRY_NAME = 'United States')
);


INSERT INTO GAME
(GameName, Description, Rules, Players, PlayTimeMinutes, GameTypeID, COUNTRY_ID)
VALUES (
'Connect 4',
'Quick two-player strategy game. Drop colored discs into a vertical grid to connect four in a row.',
'One disc per turn. Discs fall to the lowest open space. Four in a row horizontally, vertically, or diagonally wins. A full board with no winner is a draw.',
'2', 10,
(SELECT GameTypeID FROM GAME_TYPE WHERE TypeName = 'Strategy'),
(SELECT COUNTRY_ID FROM COUNTRY WHERE COUNTRY_NAME = 'United States')
);



INSERT INTO GAME
(GameName, Description, Rules, Players, PlayTimeMinutes, GameTypeID, COUNTRY_ID)
VALUES (
'Operation',
'Dexterity game where players act as doctors removing funny objects from a patient with tweezers.',
'Use the tweezers to remove objects without touching the metal edges. A buzz means you lose the turn. Successful operations earn money. Most money wins in competitive play.',
'1-6', 20,
(SELECT GameTypeID FROM GAME_TYPE WHERE TypeName = 'Dexterity'),
(SELECT COUNTRY_ID FROM COUNTRY WHERE COUNTRY_NAME = 'United States')
);



INSERT INTO GAME
(GameName, Description, Rules, Players, PlayTimeMinutes, GameTypeID, COUNTRY_ID)
VALUES (
'Sorry!',
'Race game where players move pawns around the board while sending opponents'' pawns back to Start.',
'Draw a card and follow its movement. Landing on an opponent sends that pawn back to Start. Follow the requirements for leaving Start. First to get all four pawns Home wins.',
'2-4', 45,
(SELECT GameTypeID FROM GAME_TYPE WHERE TypeName = 'Family'),
(SELECT COUNTRY_ID FROM COUNTRY WHERE COUNTRY_NAME = 'United Kingdom')
);


INSERT INTO GAME
(GameName, Description, Rules, Players, PlayTimeMinutes, GameTypeID, COUNTRY_ID)
VALUES (
'Trouble',
'Simple racing game famous for its Pop-O-Matic dice roller. Race four pieces around the board.',
'Press the Pop-O-Matic bubble and move the number shown. Some rolls let you enter the board. Landing on an opponent sends that piece back. First to get all four pieces Home wins.',
'2-4', 30,
(SELECT GameTypeID FROM GAME_TYPE WHERE TypeName = 'Family'),
(SELECT COUNTRY_ID FROM COUNTRY WHERE COUNTRY_NAME = 'United States')
);


INSERT INTO GAME
(GameName, Description, Rules, Players, PlayTimeMinutes, GameTypeID, COUNTRY_ID)
VALUES (
'Guess Who?',
'Two-player deduction game. Ask yes or no questions to figure out the opponent''s secret character.',
'Questions must be answerable with yes or no. Eliminate characters that do not match the answers. Do not see the opponent''s character. A correct final guess wins.',
'2', 15,
(SELECT GameTypeID FROM GAME_TYPE WHERE TypeName = 'Mystery'),
(SELECT COUNTRY_ID FROM COUNTRY WHERE COUNTRY_NAME = 'United Kingdom')
);


INSERT INTO GAME
(GameName, Description, Rules, Players, PlayTimeMinutes, GameTypeID, COUNTRY_ID)
VALUES (
'Jenga',
'Dexterity game where players remove wooden blocks from a tower and stack them on top without making it fall.',
'Build a tower of three blocks per level. Use one hand at a time. Remove one block per turn and place it on top. The player who makes the tower fall loses.',
'1-8', 20,
(SELECT GameTypeID FROM GAME_TYPE WHERE TypeName = 'Dexterity'),
(SELECT COUNTRY_ID FROM COUNTRY WHERE COUNTRY_NAME = 'United Kingdom')
);


INSERT INTO GAME
(GameName, Description, Rules, Players, PlayTimeMinutes, GameTypeID, COUNTRY_ID)
VALUES (
'Mancala',
'Family of ancient counting and strategy games played with stones or beads on a board of pits.',
'Pick one of your pits and sow its stones one at a time into following pits. Capturing rules depend on the version. The game ends when one side is empty. Most captured stones wins.',
'2', 30,
(SELECT GameTypeID FROM GAME_TYPE WHERE TypeName = 'Strategy'),
(SELECT COUNTRY_ID FROM COUNTRY WHERE COUNTRY_NAME = 'Egypt')
);


INSERT INTO GAME
(GameName, Description, Rules, Players, PlayTimeMinutes, GameTypeID, COUNTRY_ID)
VALUES (
'Uno',
'Fast-paced card game. Be the first to get rid of all the cards in your hand by matching color, number, or symbol.',
'Each player starts with 7 cards. Match the top discard by color, number, or symbol. If you cannot play, draw a card. Say UNO when you have one card left. Traditional games are won at 500 points.',
'2-10', 30,
(SELECT GameTypeID FROM GAME_TYPE WHERE TypeName = 'Card'),
(SELECT COUNTRY_ID FROM COUNTRY WHERE COUNTRY_NAME = 'United States')
);



INSERT INTO GAME
(GameName, Description, Rules, Players, PlayTimeMinutes, GameTypeID, COUNTRY_ID)
VALUES (
'Sushi Go!',
'Quick card drafting game. Collect different sushi cards for points and pass the rest of your hand along.',
'Everyone secretly picks one card, reveals at the same time, then passes the remaining hand. Different sushi cards score in different ways. Play multiple rounds. Highest total score wins.',
'2-5', 15,
(SELECT GameTypeID FROM GAME_TYPE WHERE TypeName = 'Card'),
(SELECT COUNTRY_ID FROM COUNTRY WHERE COUNTRY_NAME = 'Australia')
);



INSERT INTO GAME
(GameName, Description, Rules, Players, PlayTimeMinutes, GameTypeID, COUNTRY_ID)
VALUES (
'Go Fish',
'Classic children''s card game. Collect sets of four matching cards by asking other players for specific ranks.',
'Ask another player for a rank you already hold. If they have it, they must give all of that rank. If not, they say Go Fish and you draw. Completed sets go face up. Most sets wins.',
'2-6', 15,
(SELECT GameTypeID FROM GAME_TYPE WHERE TypeName = 'Card'),
(SELECT COUNTRY_ID FROM COUNTRY WHERE COUNTRY_NAME = 'United Kingdom')
);
GO



INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Clue'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Target'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Clue'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Walmart'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Clue'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Meijer'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Clue'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Amazon'), NULL);



INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Scrabble'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Target'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Scrabble'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Walmart'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Scrabble'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Meijer'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Scrabble'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Barnes & Noble'), NULL);



INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Monopoly'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Target'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Monopoly'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Walmart'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Monopoly'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Meijer'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Monopoly'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Amazon'), NULL);



INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Chess'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Target'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Chess'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Walmart'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Chess'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Barnes & Noble'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Chess'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Amazon'), NULL);



INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Codenames'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Target'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Codenames'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Walmart'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Codenames'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Barnes & Noble'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Codenames'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Amazon'), NULL);



INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'The Game of Life'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Target'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'The Game of Life'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Walmart'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'The Game of Life'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Meijer'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'The Game of Life'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Amazon'), NULL);



INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Battleship'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Target'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Battleship'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Walmart'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Battleship'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Meijer'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Battleship'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Amazon'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Battleship'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Local Toy Store'), NULL);



INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Connect 4'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Target'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Connect 4'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Walmart'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Connect 4'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Meijer'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Connect 4'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Amazon'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Connect 4'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Local Toy Store'), NULL);



INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Operation'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Target'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Operation'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Walmart'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Operation'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Meijer'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Operation'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Amazon'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Operation'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Local Toy Store'), NULL);



INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Sorry!'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Target'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Sorry!'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Walmart'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Sorry!'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Amazon'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Sorry!'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Meijer'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Sorry!'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Local Toy Store'), NULL);



INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Trouble'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Target'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Trouble'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Walmart'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Trouble'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Amazon'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Trouble'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Meijer'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Trouble'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Local Toy Store'), NULL);



INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Guess Who?'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Target'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Guess Who?'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Walmart'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Guess Who?'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Amazon'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Guess Who?'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Meijer'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Guess Who?'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Local Toy Store'), NULL);



INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Jenga'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Target'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Jenga'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Walmart'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Jenga'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Amazon'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Jenga'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Meijer'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Jenga'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Local Toy Store'), NULL);



INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Mancala'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Target'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Mancala'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Walmart'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Mancala'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Amazon'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Mancala'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Barnes & Noble'), NULL);




INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Sushi Go!'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Target'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Sushi Go!'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Walmart'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Sushi Go!'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Amazon'), NULL);



INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Go Fish'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Target'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Go Fish'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Walmart'), NULL);

INSERT INTO GAME_STORE (GAME_ID, StoreID, Price)
VALUES ((SELECT GAME_ID FROM GAME WHERE GameName = 'Go Fish'),
        (SELECT StoreID FROM STORE WHERE StoreName = 'Amazon'), NULL);
GO


CREATE INDEX IX_GAME_GameTypeID
ON GAME (GameTypeID);

CREATE INDEX IX_GAME_COUNTRY_ID
ON GAME (COUNTRY_ID);

CREATE INDEX IX_GAME_Players
ON GAME (Players);
GO


CREATE VIEW vw_GameCatalog AS
SELECT
    g.GAME_ID,
    g.GameName,
    g.Description,
    g.Players,
    g.PlayTimeMinutes,
    t.TypeName,
    c.COUNTRY_NAME
FROM GAME g
JOIN GAME_TYPE t
    ON g.GameTypeID = t.GameTypeID
JOIN COUNTRY c
    ON g.COUNTRY_ID = c.COUNTRY_ID;
GO



CREATE PROCEDURE sp_SearchGames
    @SearchText VARCHAR(100) = NULL,
    @TypeName VARCHAR(50) = NULL,
    @Players INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        GAME_ID,
        GameName,
        Description,
        Players,
        PlayTimeMinutes,
        TypeName,
        COUNTRY_NAME
    FROM vw_GameCatalog
    WHERE (@SearchText IS NULL OR GameName LIKE '%' + @SearchText + '%')
      AND (@TypeName IS NULL OR TypeName = @TypeName)
      AND (
          @Players IS NULL
          OR @Players BETWEEN
              TRY_CONVERT(INT, LEFT(Players, CHARINDEX('-', Players + '-') - 1))
              AND COALESCE(
                  TRY_CONVERT(INT, NULLIF(SUBSTRING(Players, CHARINDEX('-', Players + '-') + 1, 20), '')),
                  TRY_CONVERT(INT, Players)
              )
      )
    ORDER BY GameName;
END;
GO



CREATE PROCEDURE sp_AddGame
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
    FROM GAME_TYPE
    WHERE TypeName = @TypeName;

    SELECT @CountryID = COUNTRY_ID
    FROM COUNTRY
    WHERE COUNTRY_NAME = @Country_Name;

    IF @TypeID IS NULL
        THROW 50001, 'Game type does not exist.', 1;

    IF @CountryID IS NULL
        THROW 50002, 'Country does not exist.', 1;

    INSERT INTO GAME
    (GameName, Description, Rules, Players, PlayTimeMinutes, GameTypeID, COUNTRY_ID)
    VALUES
    (@GameName, @Description, @Rules, @Players, @PlayTimeMinutes, @TypeID, @CountryID);

    SELECT SCOPE_IDENTITY() AS New_Game_ID;
END;
GO


CREATE PROCEDURE sp_UpdateGameDescription
    @GAME_ID INT,
    @Description VARCHAR(1000)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE GAME
    SET Description = @Description
    WHERE GAME_ID = @GAME_ID;

    IF @@ROWCOUNT = 0
        THROW 50003, 'No game found with that GAME_ID.', 1;
END;
GO


/* ADD STORE PROCEDURE */

CREATE PROCEDURE sp_AddStore
    @StoreName VARCHAR(100),
    @Website VARCHAR(255) = NULL,
    @Location VARCHAR(150) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO STORE (StoreName, Website, Location)
    VALUES (@StoreName, @Website, @Location);

    SELECT SCOPE_IDENTITY() AS New_Store_ID;
END;
GO


/* EXAMPLE PROCEDURE CALLS */

EXEC sp_SearchGames @SearchText = 'cl';

EXEC sp_SearchGames @TypeName = 'Card';

EXEC sp_SearchGames @Players = 5;
GO


SELECT
    GAME_ID,
    GameName,
    Players,
    PlayTimeMinutes
FROM GAME
ORDER BY GameName;


SELECT GAME_ID, GameName, Description
FROM GAME
WHERE GameName LIKE '%cl%';


SELECT GameName, Players
FROM GAME
WHERE 5 BETWEEN
    TRY_CONVERT(INT, LEFT(Players, CHARINDEX('-', Players + '-') - 1))
    AND COALESCE(
        TRY_CONVERT(INT, SUBSTRING(Players, CHARINDEX('-', Players + '-') + 1, 20)),
        TRY_CONVERT(INT, Players)
    )
ORDER BY GameName;



SELECT
    t.TypeName,
    COUNT(g.GAME_ID) AS NumGames
FROM GAME_TYPE t
LEFT JOIN GAME g
    ON t.GameTypeID = g.GameTypeID
GROUP BY t.TypeName
ORDER BY NumGames DESC;



SELECT GameName, PlayTimeMinutes
FROM GAME
WHERE PlayTimeMinutes <= 30
ORDER BY PlayTimeMinutes, GameName;



SELECT GameName, Players
FROM vw_GameCatalog
WHERE Players = '2';



SELECT
    t.TypeName,
    COUNT(g.GAME_ID) AS NumGames,
    AVG(g.PlayTimeMinutes) AS AvgPlayTime
FROM GAME_TYPE t
JOIN GAME g
    ON t.GameTypeID = g.GameTypeID
GROUP BY t.TypeName
HAVING COUNT(g.GAME_ID) >= 2
ORDER BY AvgPlayTime;



SELECT t.TypeName
FROM GAME_TYPE t
WHERE NOT EXISTS (
    SELECT 1
    FROM GAME g
    WHERE g.GameTypeID = t.GameTypeID
);



SELECT
    c.COUNTRY_NAME,
    COUNT(*) AS NumGames
FROM GAME g
JOIN COUNTRY c
    ON g.COUNTRY_ID = c.COUNTRY_ID
GROUP BY c.COUNTRY_NAME
ORDER BY NumGames DESC;



SELECT
    s.StoreName,
    s.Website,
    gs.Price
FROM GAME g
JOIN GAME_STORE gs
    ON g.GAME_ID = gs.GAME_ID
JOIN STORE s
    ON gs.StoreID = s.StoreID
WHERE g.GameName = 'Clue';


SELECT
    s.StoreName,
    COUNT(gs.GAME_ID) AS NumGames
FROM STORE s
LEFT JOIN GAME_STORE gs
    ON s.StoreID = gs.StoreID
GROUP BY s.StoreName
ORDER BY NumGames DESC;


SELECT g.GameName
FROM GAME g
LEFT JOIN GAME_STORE gs
    ON g.GAME_ID = gs.GAME_ID
WHERE gs.GAME_ID IS NULL;


SELECT g.GameName
FROM GAME g
JOIN GAME_STORE gs
    ON g.GAME_ID = gs.GAME_ID
JOIN STORE s
    ON gs.StoreID = s.StoreID
WHERE s.StoreName IN ('Target', 'Barnes & Noble')
GROUP BY g.GameName
HAVING COUNT(DISTINCT s.StoreID) = 2;


SELECT
    g.GameName,
    s.StoreName
FROM GAME g
JOIN GAME_TYPE t
    ON g.GameTypeID = t.GameTypeID
JOIN GAME_STORE gs
    ON g.GAME_ID = gs.GAME_ID
JOIN STORE s
    ON gs.StoreID = s.StoreID
WHERE t.TypeName = 'Card'
ORDER BY g.GameName, s.StoreName;
GO
