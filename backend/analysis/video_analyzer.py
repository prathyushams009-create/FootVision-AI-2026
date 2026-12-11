
import cv2
import os


def analyze_video(video_path):
    """
    Extract basic information from an uploaded video.
    """

    if not os.path.exists(video_path):
        return {
            "status": "error",
            "message": "Video file not found."
        }

    video = cv2.VideoCapture(video_path)

    if not video.isOpened():
        return {
            "status": "error",
            "message": "Unable to open video."
        }

    fps = video.get(cv2.CAP_PROP_FPS)
    total_frames = int(
        video.get(cv2.CAP_PROP_FRAME_COUNT)
    )
    width = int(
        video.get(cv2.CAP_PROP_FRAME_WIDTH)
    )
    height = int(
        video.get(cv2.CAP_PROP_FRAME_HEIGHT)
    )

    duration = (
        total_frames / fps if fps > 0 else 0
    )

    video.release()

    return {
        "status": "success",
        "total_frames": total_frames,
        "fps": round(fps, 2),
        "width": width,
        "height": height,
        "duration_seconds": round(duration, 2)
    }
