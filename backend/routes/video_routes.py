
import os
import uuid
import cv2

from flask import Blueprint, request, jsonify, send_from_directory
from werkzeug.utils import secure_filename

from analysis.movement_analyzer import extract_player_movement
from analysis.heatmap_generator import generate_heatmap


video_bp = Blueprint("video", __name__)

BACKEND_FOLDER = os.path.dirname(
    os.path.dirname(os.path.abspath(__file__))
)

UPLOAD_FOLDER = os.path.join(BACKEND_FOLDER, "uploads")

HEATMAP_FOLDER = os.path.join(
    BACKEND_FOLDER, "processed", "heatmaps"
)

ALLOWED_EXTENSIONS = {"mp4", "mov", "avi", "mkv", "webm"}

MAX_VIDEO_SIZE = 500 * 1024 * 1024  # 500 MB


def allowed_file(filename):
    return (
        "." in filename
        and filename.rsplit(".", 1)[1].lower()
        in ALLOWED_EXTENSIONS
    )


# -----------------------------------------
# VIDEO UPLOAD API
# -----------------------------------------

@video_bp.route("/upload-video", methods=["POST"])
def upload_video():

    if "video" not in request.files:
        return jsonify({
            "status": "error",
            "message": "No video file was received."
        }), 400

    video = request.files["video"]

    if not video.filename:
        return jsonify({
            "status": "error",
            "message": "Please select a video."
        }), 400

    if not allowed_file(video.filename):
        return jsonify({
            "status": "error",
            "message": "Unsupported video format."
        }), 400

    os.makedirs(UPLOAD_FOLDER, exist_ok=True)

    original_name = secure_filename(video.filename)

    if not original_name or "." not in original_name:
        return jsonify({
            "status": "error",
            "message": "Invalid video filename."
        }), 400

    extension = original_name.rsplit(".", 1)[1].lower()

    saved_name = f"{uuid.uuid4().hex}.{extension}"

    save_path = os.path.join(UPLOAD_FOLDER, saved_name)

    try:
        video.save(save_path)

        file_size = os.path.getsize(save_path)

        if file_size > MAX_VIDEO_SIZE:
            os.remove(save_path)

            return jsonify({
                "status": "error",
                "message": "Video exceeds the 500 MB limit."
            }), 413

        if file_size == 0:
            os.remove(save_path)

            return jsonify({
                "status": "error",
                "message": "The uploaded video is empty."
            }), 400

        return jsonify({
            "status": "success",
            "message": "Video uploaded successfully!",
            "filename": original_name,
            "stored_filename": saved_name,
            "size_bytes": file_size
        }), 201

    except OSError:
        return jsonify({
            "status": "error",
            "message": "Unable to save the video."
        }), 500


# -----------------------------------------
# GENERATE TEAM HEATMAP API
# -----------------------------------------

@video_bp.route("/generate-heatmap", methods=["POST"])
def create_heatmap():

    data = request.get_json(silent=True) or {}

    video_filename = data.get("stored_filename")

    if not isinstance(video_filename, str) or not video_filename:
        return jsonify({
            "status": "error",
            "message": "Video filename is required."
        }), 400

    if os.path.basename(video_filename) != video_filename:
        return jsonify({
            "status": "error",
            "message": "Invalid video filename."
        }), 400

    if not allowed_file(video_filename):
        return jsonify({
            "status": "error",
            "message": "Unsupported video format."
        }), 400

    video_path = os.path.join(
        UPLOAD_FOLDER,
        video_filename
    )

    if not os.path.isfile(video_path):
        return jsonify({
            "status": "error",
            "message": "Uploaded video not found."
        }), 404

    cap = cv2.VideoCapture(video_path)

    if not cap.isOpened():
        return jsonify({
            "status": "error",
            "message": "Unable to open video."
        }), 400

    width = int(cap.get(cv2.CAP_PROP_FRAME_WIDTH))
    height = int(cap.get(cv2.CAP_PROP_FRAME_HEIGHT))

    cap.release()

    # Extract player movement
    movement_result = extract_player_movement(video_path)

    if movement_result.get("status") != "success":
        return jsonify({
            "status": "error",
            "message": "Player movement extraction failed."
        }), 500

    # Generate team heatmap
    os.makedirs(HEATMAP_FOLDER, exist_ok=True)

    heatmap_result = generate_heatmap(
        movement_result["movement_data"],
        video_width=width,
        video_height=height
    )

    if heatmap_result.get("status") != "success":
        return jsonify(heatmap_result), 500

    return jsonify({
        "status": "success",
        "message": "Team heatmap generated successfully!",
        "players_included": heatmap_result["players_included"],
        "width": heatmap_result["width"],
        "height": heatmap_result["height"],
        "heatmap_url": "/api/heatmap/team_heatmap.jpg"
    }), 200


# -----------------------------------------
# DISPLAY HEATMAP IMAGE API
# -----------------------------------------

@video_bp.route("/heatmap/<filename>", methods=["GET"])
def get_heatmap(filename):

    if filename != "team_heatmap.jpg":
        return jsonify({
            "status": "error",
            "message": "Heatmap not found."
        }), 404

    return send_from_directory(
        HEATMAP_FOLDER,
        filename
    )
