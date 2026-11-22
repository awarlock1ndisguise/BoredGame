from flask import Flask, jsonify, request
from db import get_connection

app = Flask(__name__)

@app.after_request
def allow_frontend(response):
    response.headers["Access-Control-Allow-Origin"] = "http://127.0.0.1:5500"
    return response

def row_to_game(row):
    # Column order must match the SELECT in get_games
    return {
        "id": row[0],
        "name": row[1],
        "description": row[2],
        "players": row[3],
        "playTime": row[4],
        "category": row[5],
        "image": row[6]
    }

@app.route("/")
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
                g.ImageFile
            FROM GAME g
            LEFT JOIN GAME_TYPE gt
                ON g.GameTypeID = gt.GameTypeID
            ORDER BY g.GameName
        """)

        games = [row_to_game(row) for row in cursor.fetchall()]

        return jsonify({"games": games})

    except Exception as e:
        return jsonify({"error": str(e)}), 500

    finally:
        if conn is not None:
            conn.close()



@app.route("/api/games/search")
def search_games():
    name = request.args.get("name", "").strip()

    conn = None

    try:
        conn = get_connection()
        cursor = conn.cursor()

        cursor.execute(
            "EXEC sp_SearchGames @SearchText=%s",
            (name,)
        )

        games = []

        # sp_SearchGames: GAME_ID, GameName, Description, Players,
        #                 PlayTimeMinutes, TypeName, COUNTRY_NAME, ImageFile
        for row in cursor.fetchall():
            games.append({
                "id": row[0],
                "name": row[1],
                "description": row[2],
                "players": row[3],
                "playTime": row[4],
                "category": row[5],
                "image": row[7]
            })

        return jsonify({"games": games})

    except Exception as e:
        return jsonify({"error": str(e)}), 500

    finally:
        if conn is not None:
            conn.close()
            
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

#Sign in checks with sql row
@app.route("/api/loginDropdown/", methods=['POST'])
def login():
    data = request.get_json()
    username = data.get('username','')
    password = data.get('password', '')

    if not username or not password:
        return jsonify({"success": False, "message":"Please enter correct usename and password"}), 400

    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute(
        "SELECT USERNAME FROM USERS WHERE LOWER(USERNAME) = LOWER(?) AND LOWER(PASSWORD_HASH)= LOWER(?)",
        (username, password)
    )

    user_row = cursor.fetchone()
    conn.close()

    if user_row:
        return jsonify({
            "success": True,
            "username": user_row[0]
        }), 200
    else:
        return jsonify({
            "success" : False,
            "message": "INVALID USERNAME OR PASSWORD"
        }), 401

# Filter the game section 
#this is with theo's current change file that only has the game tables
@app.route('/api/games', methods=['GET'])
def get_all_games():
    conn = get_db_connection() 
    cursor = conn.cursor()

    cursor.execute("""
        SELECT 
            v.GAME_ID,
            v.GameName,
            v.Description,
            g.Rules,
            v.Players,
            v.PlayTimeMinutes,
            v.TypeName,
            v.COUNTRY_NAME
        FROM vw_GameCatalog v
        JOIN GAME g ON v.GAME_ID = g.GAME_ID
        ORDER BY v.GameName
    """)

    rows = cursor.fetchall()
    conn.close()

    games = []
    for row in rows:
        games.append({
            "id": row.GAME_ID,
            "name": row.GameName,
            "description": row.Description,
            "rules": row.Rules,
            "players": row.Players,
            "duration": row.PlayTimeMinutes,
            "type": row.TypeName,
            "country": row.COUNTRY_NAME
        })

    return jsonify(games), 200 
@app.route("/api/favorites/<int:user_id>", methods=["GET"])
def get_favorites(user_id):
    try:
        conn = get_connection()
        cursor = conn.cursor()

        cursor.execute("""
            SELECT g.GameID, g.GameName, g.Description
            FROM FAVORITES f
            JOIN GAME g ON f.GAME_ID = g.GameID
            WHERE f.USER_ID = ?
        """, (user_id,))

        games = []

        for row in cursor.fetchall():
            games.append({
                "id": row.GameID,
                "name": row.GameName,
                "description": row.Description
            })

        conn.close()
        return jsonify({"favorites": games})

    except Exception as e:
        return jsonify({"error": str(e)}), 500
    

## ADD NEW GAME INTO SQL 

@app.route('/api/games', methods=['POST'])
def add_game():
    data = request.get_json()

    name = (data.get("name") or "").strip()
    players = (data.get("players") or "").strip()       
    duration = (data.get("duration") or "").strip()     
    game_type = (data.get("type") or "").strip()        
    country = (data.get("country") or "Unknown").strip()
    description = (data.get("description") or "").strip()
    rules = (data.get("rules") or "").strip()

    if not all([name, players, duration, game_type, description, rules]):
        return jsonify({"error": "All fields are required"}), 400

    conn = get_db_connection()
    cursor = conn.cursor()

    try:
        # 1. Look up TYPE_ID from Game Type table
        cursor.execute("SELECT TYPE_ID FROM GAME_TYPE WHERE TypeName = ?", (game_type,))
        type_row = cursor.fetchone()
        if not type_row:
            cursor.execute("INSERT INTO GAME_TYPE (TypeName) OUTPUT INSERTED.TYPE_ID VALUES (?)", (game_type,))
            type_id = cursor.fetchone()[0]
        else:
            type_id = type_row[0]

        # 2. Look up COUNTRY_ID from Country table
        cursor.execute("SELECT COUNTRY_ID FROM COUNTRY WHERE COUNTRY_NAME = ?", (country,))
        country_row = cursor.fetchone()
        if not country_row:
            cursor.execute("INSERT INTO COUNTRY (COUNTRY_NAME) OUTPUT INSERTED.COUNTRY_ID VALUES (?)", (country,))
            country_id = cursor.fetchone()[0]
        else:
            country_id = country_row[0]

        # 3. Insert the new game into GAME 
        cursor.execute("""
            INSERT INTO GAME (GameName, Description, Rules, Players, PlayTimeMinutes, TYPE_ID, COUNTRY_ID)
            VALUES (?, ?, ?, ?, ?, ?, ?)
        """, (name, description, rules, players, duration, type_id, country_id))

        conn.commit()
        return jsonify({"message": "Game added successfully"}), 201

    except Exception as e:
        conn.rollback()
        return jsonify({"error": str(e)}), 500

    finally:
        conn.close()


## the comment. review

@app.route('/api/games/<int:game_id>/comments', methods=['GET'])
def get_comments(game_id):
    conn = get_db_connection()
    cursor = conn.cursor()

    cursor.execute("""
        SELECT REVIEW_ID, RATING
        FROM REVIEW
        WHERE GAME_ID = ?
        ORDER BY REVIEW_ID DESC
    """, (game_id,))

    rows = cursor.fetchall()
    conn.close()

    return jsonify([
        {
            "id": row.REVIEW_ID,
            "text": row.RATING
        }
        for row in rows
    ])
## Insert it in teh table 

@app.route('/api/games/<int:game_id>/comments', methods=['POST'])
def add_comment(game_id):
    data = request.get_json()
    text = (data.get("text") or "").strip()
    user_id = data.get("user_id", 1)  

    if not text:
        return jsonify({"error": "Comment cannot be empty"}), 400

    conn = get_db_connection()
    cursor = conn.cursor()

    cursor.execute("""
        INSERT INTO REVIEW (USER_ID, GAME_ID, RATING)
        VALUES (?, ?, ?)
    """, (user_id, game_id, text))

    conn.commit()
    conn.close()

    return jsonify({"message": "Comment added"}), 201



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
            WHERE USER_ID = ? AND GAME_ID = ?
        """, (user_id, game_id))

        if cursor.fetchone():
            return jsonify({"message": "Game is already in Favorites"}), 409

        cursor.execute("""
            INSERT INTO FAVORITES (USER_ID, GAME_ID)
            VALUES (?, ?)
        """, (user_id, game_id))

        conn.commit()

        return jsonify({"message": "Game added to Favorites!"}), 201

    except Exception:
        return jsonify({"error": "Could not save favorite"}), 500

    finally:
        if conn is not None:
            conn.close()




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
            WHERE USER_ID = ? AND GAME_ID = ?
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




if __name__ == "__main__":
    app.run(debug=True)

    