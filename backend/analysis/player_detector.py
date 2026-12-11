
from ultralytics import YOLO
import cv2
import os

# Load pretrained YOLO model
model = YOLO("yolo11n.pt")


def detect_players(video_path):
    """
    Detect people in a football video
    and save an annotated output video.
    """

    if not os.path.exists(video_path):
        return {
            "status": "error",
            "message": "Video file not found."
        }

    cap = cv2.VideoCapture(video_path)

    if not cap.isOpened():
        return {
            "status": "error",
            "message": "Unable to open video."
        }

    fps = cap.get(cv2.CAP_PROP_FPS)
    width = int(cap.get(cv2.CAP_PROP_FRAME_WIDTH))
    height = int(cap.get(cv2.CAP_PROP_FRAME_HEIGHT))

    output_folder = "processed"
    os.makedirs(output_folder, exist_ok=True)

    output_path = os.path.join(
        output_folder,
        "detected_players.mp4"
    )

    fourcc = cv2.VideoWriter_fourcc(*"mp4v")

    writer = cv2.VideoWriter(
        output_path,
        fourcc,
        fps if fps > 0 else 25,
        (width, height)
    )

    total_detections = 0
    frames_processed = 0

    while True:
        success, frame = cap.read()

        if not success:
            break

        results = model(
            frame,
            classes=[0],
            conf=0.35,
            verbose=False
        )

        for result in results:
            boxes = result.boxes

            if boxes is not None:
                total_detections += len(boxes)

            annotated_frame = result.plot()
            writer.write(annotated_frame)

        frames_processed += 1

    cap.release()
    writer.release()

    return {
        "status": "success",
        "frames_processed": frames_processed,
        "total_detections": total_detections,
        "output_video": output_path
    }
