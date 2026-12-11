
import os
import cv2
from ultralytics import YOLO


model = YOLO("yolo11n.pt")


def extract_player_movement(video_path):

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

    movement_data = {}
    frame_number = 0

    while True:
        success, frame = cap.read()

        if not success:
            break

        results = model.track(
            frame,
            persist=True,
            tracker="bytetrack.yaml",
            classes=[0],
            conf=0.35,
            verbose=False
        )

        for result in results:

            if result.boxes is None:
                continue

            if result.boxes.id is None:
                continue

            boxes = result.boxes.xyxy.cpu().tolist()
            player_ids = result.boxes.id.int().cpu().tolist()

            for box, player_id in zip(boxes, player_ids):

                x1, y1, x2, y2 = box

                center_x = (x1 + x2) / 2
                center_y = y2

                if player_id not in movement_data:
                    movement_data[player_id] = []

                movement_data[player_id].append({
                    "frame": frame_number,
                    "time_seconds": round(
                        frame_number / fps, 2
                    ) if fps > 0 else 0,
                    "x": round(center_x, 2),
                    "y": round(center_y, 2),
                    "normalized_x": round(
                        center_x / width, 4
                    ) if width > 0 else 0,
                    "normalized_y": round(
                        center_y / height, 4
                    ) if height > 0 else 0
                })

        frame_number += 1

    cap.release()

    return {
        "status": "success",
        "frames_processed": frame_number,
        "players_detected": len(movement_data),
        "movement_data": movement_data
    }
