
from flask import Blueprint, request, jsonify, current_app
from werkzeug.security import (
    generate_password_hash,
    check_password_hash
)
import sqlite3

from database import get_db_connection


# Create authentication blueprint
auth_bp = Blueprint("auth", __name__)


# ==========================================
# USER REGISTRATION API
# ==========================================

@auth_bp.route("/register", methods=["POST"])
def register():

    data = request.get_json(silent=True) or {}

    name = data.get("name")
    email = data.get("email")
    password = data.get("password")

    # Validate input types
    if not all(
        isinstance(value, str)
        for value in (name, email, password)
    ):
        return jsonify({
            "status": "error",
            "message": "All fields are required."
        }), 400

    name = name.strip()
    email = email.strip().lower()

    # Check required fields
    if not name or not email or not password:
        return jsonify({
            "status": "error",
            "message": "All fields are required."
        }), 400

    # Validate email format (basic check)
    if "@" not in email or "." not in email.split("@")[-1]:
        return jsonify({
            "status": "error",
            "message": "Enter a valid email address."
        }), 400

    # Validate password length
    if len(password) < 8:
        return jsonify({
            "status": "error",
            "message": "Password must contain at least 8 characters."
        }), 400

    # Hash password
    password_hash = generate_password_hash(password)

    connection = get_db_connection()

    try:

        connection.execute(
            """
            INSERT INTO users (
                name,
                email,
                password_hash
            )
            VALUES (?, ?, ?)
            """,
            (name, email, password_hash)
        )

        connection.commit()

        return jsonify({
            "status": "success",
            "message": "Registration successful!"
        }), 201

    except sqlite3.IntegrityError:

        return jsonify({
            "status": "error",
            "message": "Email already registered."
        }), 409

    except sqlite3.Error:

        current_app.logger.exception(
            "Registration database error"
        )

        return jsonify({
            "status": "error",
            "message": "Registration failed."
        }), 500

    finally:
        connection.close()


# ==========================================
# USER LOGIN API
# ==========================================

@auth_bp.route("/login", methods=["POST"])
def login():

    data = request.get_json(silent=True) or {}

    email = data.get("email")
    password = data.get("password")

    # Validate input types
    if not isinstance(email, str) or not isinstance(password, str):
        return jsonify({
            "status": "error",
            "message": "Email and password are required."
        }), 400

    email = email.strip().lower()

    if not email or not password:
        return jsonify({
            "status": "error",
            "message": "Email and password are required."
        }), 400

    connection = get_db_connection()

    try:

        user = connection.execute(
            """
            SELECT
                id,
                name,
                email,
                password_hash
            FROM users
            WHERE email = ?
            """,
            (email,)
        ).fetchone()

        # Verify user and password
        if user is None or not check_password_hash(
            user["password_hash"],
            password
        ):

            return jsonify({
                "status": "error",
                "message": "Invalid email or password."
            }), 401

        return jsonify({
            "status": "success",
            "message": "Login successful!",
            "user": {
                "id": user["id"],
                "name": user["name"],
                "email": user["email"]
            }
        }), 200

    except sqlite3.Error:

        current_app.logger.exception(
            "Login database error"
        )

        return jsonify({
            "status": "error",
            "message": "Login failed."
        }), 500

    finally:
        connection.close()
