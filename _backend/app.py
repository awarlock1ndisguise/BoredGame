from flask import Flask, jsonify, request
from db import get_connection
from favorites import favorites_bp

app = Flask(__name__)
app.register_blueprint(favorites_bp)

@app.after_request
def allow_frontend(response):
    response.headers["Access-Control-Allow-Origin"] = "http://127.0.0.1:5500"
    return response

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
                g.MinPlayers,
                g.MaxPlayers,
                g.PlayTimeMinutes,
                gt.TypeName
            FROM GAME g
            LEFT JOIN GAME_TYPE gt
                ON g.GameTypeID = gt.GameTypeID
            ORDER BY g.GameName
        """)

        games = []

        for row in cursor.fetchall():
            games.append({
                "id": row[0],
                "name": row[1],
                "description": row[2],
                "minPlayers": row[3],
                "maxPlayers": row[4],
                "playTime": row[5],
                "category": row[6]
            })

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

        for row in cursor.fetchall():
            games.append({
                "id": row[0],
                "name": row[1],
                "description": row[2],
                "minPlayers": row[3],
                "maxPlayers": row[4],
                "playTime": row[5],
                "category": row[6]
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

    conn = get_db_connection()
    cursor = conn.cursor()

    cursor.execute(
        "SELECT USERNAME FROM USERS WHERE LOWER(USERNAME) = LOWER(?) AND LOWER(PASSWORD_HASH)= LOWER(?)"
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


if __name__ == "__main__":
    app.run(debug=True)