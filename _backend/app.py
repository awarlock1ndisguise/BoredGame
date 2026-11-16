from flask import Flask, jsonify, request
from db import get_connection

app = Flask(__name__)

@app.after_request
def allow_frontend(response):
    response.headers["Access-Control-Allow-Origin"] = "http://localhost:8000"
    return response

@app.route("/")
def home():
    return "Board Game backend is working!"

@app.route("/api/games")
def get_games():
    return jsonify({
        "message": "Game retrieval route is working!",
        "games": []
    })

@app.route("/api/games/search")
def search_games():
    name = request.args.get("name", "").strip()

    if not name:
        return jsonify({
            "message": "Please enter a game name.",
            "games": []
        }), 400

    return jsonify({
        "search": name,
        "games": []
    })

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