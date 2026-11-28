from flask import Flask, jsonify, request
from db import get_connection

app = Flask(__name__)


# Allow frontend access

@app.after_request
def allow_frontend(response):
    response.headers["Access-Control-Allow-Origin"] = "http://127.0.0.1:5500"
    response.headers["Access-Control-Allow-Headers"] = "Content-Type"
    response.headers["Access-Control-Allow-Methods"] = "GET, POST, DELETE, OPTIONS"
    return response


# Convert game data to a dictionary

def row_to_game(row):
    return {
        "id": row[0],
        "name": row[1],
        "description": row[2],
        "players": row[3],
        "playTime": row[4],
        "category": row[5],
        "image": row[6],
        "rules": row[7],
        "country": row[8]
    }
@app.route("/")

# Check if backend is running

def home():
    return "Board Game backend is working!"

@app.route("/api/games")
def get_games():
    conn = None

    try:
        conn = get_connection()
        cursor = conn.cursor()
        cursor.execute("""
    SELECT
        g.GAME_ID,
        g.GameName,
        g.Description,
        g.Players,
        g.PlayTimeMinutes,
        gt.TypeName,
        g.ImageFile,
        g.Rules,
        c.COUNTRY_NAME
    FROM GAME g
    LEFT JOIN GAME_TYPE gt
        ON g.GameTypeID = gt.GameTypeID
    LEFT JOIN COUNTRY c
        ON g.COUNTRY_ID = c.COUNTRY_ID
    ORDER BY g.GameName
""")


        games = [row_to_game(row) for row in cursor.fetchall()]

        cursor.execute("""
            SELECT gs.GAME_ID, s.StoreName, s.Location, s.Website
            FROM GAME_STORE gs
            JOIN STORE s ON gs.StoreID = s.StoreID
        """)
        stores_by_game = {}

        for row in cursor.fetchall():
            stores_by_game.setdefault(row[0], []).append({
                "store": row[1],
                "location": row[2],
                "website": row[3]
            })


        for game in games:
            game["stores"] = stores_by_game.get(game["id"], [])

        return jsonify({"games": games})
    except Exception as e:
            return jsonify({"error": str(e)}), 500

    finally:
            if conn is not None:
                conn.close()


# Search for games

@app.route("/api/games/search")

def search_games():
    name = request.args.get("name", "").strip()
    conn = None

    try:
        conn = get_connection()
        cursor = conn.cursor()

        cursor.execute("""
            SELECT
                g.GAME_ID,
                g.GameName,
                g.Description,
                g.Players,
                g.PlayTimeMinutes,
                gt.TypeName,
                g.ImageFile,
                g.Rules,
                c.COUNTRY_NAME
            FROM GAME g
            LEFT JOIN GAME_TYPE gt
                ON g.GameTypeID = gt.GameTypeID
            LEFT JOIN COUNTRY c
                ON g.COUNTRY_ID = c.COUNTRY_ID
            WHERE g.GameName LIKE %s
            ORDER BY g.GameName
        """, (f"%{name}%",))

        games = [row_to_game(row) for row in cursor.fetchall()]

        return jsonify({"games": games})

    except Exception as e:
        return jsonify({"error": str(e)}), 500

    finally:
        if conn is not None:
            conn.close()


# Check database connection

@app.route("/api/status")

def status():
    try:
        conn = get_connection()
        conn.close()

        return jsonify({
            "status": "running",
            "database": "connected"
        })

    except Exception as e:
        return jsonify({
            "status": "running",
            "database": "connection failed",
            "error": str(e)
        }), 500


# Sign in checks with sql row
@app.route("/api/login", methods=["POST"])
def login():
    data = request.get_json(silent=True) or {}

    username = data.get("username", "")
    password = data.get("password", "")

    if not username or not password:
        return jsonify({
            "success": False,
            "message": "Please enter username and password"
        }), 400

    conn = None

    try:
        conn = get_connection()
        cursor = conn.cursor()

        cursor.execute("""
            SELECT USER_ID, USERNAME
            FROM USERS
            WHERE LOWER(USERNAME) = LOWER(%s)
              AND LOWER(PASSWORD_HASH) = LOWER(%s)
        """, (username, password))

        user_row = cursor.fetchone()

        if user_row:
            return jsonify({
                "success": True,
                "user_id": user_row[0],
                "username": user_row[1]
            }), 200

        return jsonify({
            "success": False,
            "message": "INVALID USERNAME OR PASSWORD"
        }), 401

    except Exception as e:
        return jsonify({"error": str(e)}), 500

    finally:
        if conn is not None:
            conn.close()


# Get favorite games

@app.route("/api/favorites/<int:user_id>", methods=["GET"])

def get_favorites(user_id):
    conn = None

    try:
        conn = get_connection()
        cursor = conn.cursor()

        cursor.execute("""
            SELECT
                g.GAME_ID,
                g.GameName,
                g.Description
            FROM FAVORITES f
            JOIN GAME g
                ON f.GAME_ID = g.GAME_ID
            WHERE f.USER_ID = %s
        """, (user_id,))

        games = []

        for row in cursor.fetchall():
            games.append({
                "id": row[0],
                "name": row[1],
                "description": row[2]
            })

        return jsonify({"favorites": games})

    except Exception as e:
        return jsonify({"error": str(e)}), 500

    finally:
        if conn is not None:
            conn.close()


# Add a new game

@app.route("/api/games", methods=["POST"])

def add_game():
    data = request.get_json(silent=True) or {}

    name = str(data.get("name") or "").strip()
    players = str(data.get("players") or "").strip()
    duration = str(data.get("duration") or "").strip()
    game_type = str(data.get("type") or "").strip()
    country = str(data.get("country") or "Unknown").strip()
    description = str(data.get("description") or "").strip()
    rules = str(data.get("rules") or "").strip()

    if not all([name, players, duration, game_type, description, rules]):
        return jsonify({"error": "All fields are required"}), 400


    # Convert player range into two numbers
    try:
        parts = players.split("-")
        if len(parts) not in (1, 2):
            raise ValueError()
        min_players = int(parts[0])
        max_players = int(parts[-1])

        if min_players < 1 or max_players < min_players:
            raise ValueError()
    except ValueError:
        return jsonify({"error": "Invalid player range"}), 400

    # Convert duration option into minutes
    duration_map = {
        "0-30": 30,
        "31-60": 60,
        "61+": 61
    }

    play_time = duration_map.get(duration)

    if play_time is None:
        return jsonify({"error": "Invalid duration"}), 400

    conn = None

    try:
        conn = get_connection()
        cursor = conn.cursor()

    # Find the game type
        cursor.execute(
            "SELECT GameTypeID FROM GAME_TYPE WHERE TypeName = %s",
            (game_type,)
        )
        type_row = cursor.fetchone()

        if not type_row:
            return jsonify({"error": "Game type not found"}), 400

        type_id = type_row[0]

    # Find or add the country
        cursor.execute(
            "SELECT COUNTRY_ID FROM COUNTRY WHERE COUNTRY_NAME = %s",
            (country,)
        )
        country_row = cursor.fetchone()

        if country_row:
            country_id = country_row[0]
        else:
            cursor.execute(
                "INSERT INTO COUNTRY (COUNTRY_NAME) OUTPUT INSERTED.COUNTRY_ID VALUES (%s)",
                (country,)
            )
            country_id = cursor.fetchone()[0]

            # Save the game
        cursor.execute("""
            INSERT INTO GAME (
                GameName, Description, Rules,
                Players,
                PlayTimeMinutes, GameTypeID, COUNTRY_ID
            )
            VALUES (%s, %s, %s, %s, %s, %s, %s)
        """, (
            name, description, rules,
            players,
                        play_time, type_id, country_id
        ))

        conn.commit()

        return jsonify({"message": "Game added successfully"}), 201

    except Exception as e:
        if conn is not None:
            conn.rollback()
        return jsonify({"error": str(e)}), 500

    finally:
        if conn is not None:
            conn.close()



# Comments

@app.route("/api/games/<int:game_id>/comments", methods=["GET"])

def get_comments(game_id):
    conn = None

    try:
        conn = get_connection()
        cursor = conn.cursor()

        cursor.execute("""
            SELECT REVIEW_ID, COMMENT_TEXT
            FROM REVIEW
            WHERE GAME_ID = %s
            ORDER BY REVIEW_ID DESC
        """, (game_id,))

        rows = cursor.fetchall()

        comments = [
            {
                "id": row[0],
                "text": row[1]
            }
            for row in rows
        ]

        return jsonify(comments), 200

    except Exception as e:
        return jsonify({"error": str(e)}), 500

    finally:
        if conn is not None:
            conn.close()


# Add a comment

@app.route("/api/games/<int:game_id>/comments", methods=["POST"])
def add_comment(game_id):
    data = request.get_json(silent=True) or {}

    text = (data.get("text") or "").strip()
    user_id = data.get("user_id", 2)

    if not text:
        return jsonify({"error": "Comment cannot be empty"}), 400

    conn = None

    try:
        conn = get_connection()
        cursor = conn.cursor()

        cursor.execute("""
            INSERT INTO REVIEW (USER_ID, GAME_ID, COMMENT_TEXT)
            VALUES (%s, %s, %s)
        """, (user_id, game_id, text))

        conn.commit()

        return jsonify({"message": "Comment added"}), 201

    except Exception as e:
        if conn is not None:
            conn.rollback()
        return jsonify({"error": str(e)}), 500

    finally:
        if conn is not None:
            conn.close()


# Add a game to favorites

@app.route("/api/favorites", methods=["POST"])
def add_favorite():
    data = request.get_json(silent=True) or {}

    user_id = data.get("user_id")
    game_id = data.get("game_id")

    if not isinstance(user_id, int) or not isinstance(game_id, int):
        return jsonify({"error": "Valid user_id and game_id are required"}), 400

    conn = None

    try:
        conn = get_connection()
        cursor = conn.cursor()

        cursor.execute("""
            SELECT 1 FROM FAVORITES
            WHERE USER_ID = %s AND GAME_ID = %s
        """, (user_id, game_id))

        if cursor.fetchone():
            return jsonify({"message": "Game is already in Favorites"}), 409

        cursor.execute("""
            INSERT INTO FAVORITES (USER_ID, GAME_ID)
            VALUES (%s, %s)
        """, (user_id, game_id))

        conn.commit()

        return jsonify({"message": "Game added to Favorites!"}), 201

    except Exception:
        return jsonify({"error": "Could not save favorite"}), 500

    finally:
        if conn is not None:
            conn.close()


# Remove a game from favorites

@app.route("/api/favorites", methods=["DELETE"])
def remove_favorite():
    data = request.get_json(silent=True) or {}

    user_id = data.get("user_id")
    game_id = data.get("game_id")

    if not isinstance(user_id, int) or not isinstance(game_id, int):
        return jsonify({"error": "Valid user_id and game_id are required"}), 400

    conn = None

    try:
        conn = get_connection()
        cursor = conn.cursor()

        cursor.execute("""
            DELETE FROM FAVORITES
            WHERE USER_ID = %s AND GAME_ID = %s
        """, (user_id, game_id))

        if cursor.rowcount == 0:
            return jsonify({"message": "Favorite not found"}), 404

        conn.commit()

        return jsonify({"message": "Game removed from Favorites!"}), 200

    except Exception:
        return jsonify({"error": "Could not remove favorite"}), 500

    finally:
        if conn is not None:
            conn.close()


# Start the Flask server

if __name__ == "__main__":
    app.run(debug=True)

