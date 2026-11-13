from flask import Flask, jsonify, request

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
    return jsonify({
        "status": "running",
        "database": "not connected yet"
    })


if __name__ == "__main__":
    app.run(debug=True)