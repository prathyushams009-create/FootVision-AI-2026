
from flask import Flask, jsonify
from flask_cors import CORS
import sqlite3

from database import get_db_connection
from routes.auth_routes import auth_bp
from routes.video_routes import video_bp


# ==========================================
# CREATE FLASK APPLICATION
# ==========================================

app = Flask(__name__)

# Allow Flutter to communicate with Flask
CORS(app)


# ==========================================
# REGISTER API BLUEPRINTS
# ==========================================

app.register_blueprint(
    auth_bp,
    url_prefix="/api"
)
app.register_blueprint(
    video_bp,
    url_prefix="/api"
)

# ==========================================
# HOME API
# ==========================================

@app.route("/", methods=["GET"])
def home():

    return jsonify({
        "status": "success",
        "message": "FootVision AI backend is running!"
    }), 200


# ==========================================
# DATABASE HEALTH CHECK API
# ==========================================

@app.route("/api/health", methods=["GET"])
def health():

    connection = None

    try:

        connection = get_db_connection()

        connection.execute("SELECT 1")

        return jsonify({
            "status": "success",
            "message": "FootVision AI backend and database are working!"
        }), 200

    except sqlite3.Error:

        app.logger.exception(
            "Database health check failed"
        )

        return jsonify({
            "status": "error",
            "message": "Database connection failed."
        }), 500

    finally:

        if connection is not None:
            connection.close()


# ==========================================
# RUN FLASK SERVER
# ==========================================

if __name__ == "__main__":

    app.run(
        host="127.0.0.1",
        port=5000,
        debug=True
    )
