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

    