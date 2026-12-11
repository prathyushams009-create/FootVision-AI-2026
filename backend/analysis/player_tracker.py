
import os
from ultralytics import YOLO

model = YOLO("yolo11n.pt")


def track_players(video_path):
    if not os.path.exists(video_path):
        return {
            "status": "error",
            "message": "Video file not found."
        }

    backend_folder = os.path.dirname(
        os.path.dirname(os.path.abspath(__file__))
    )

    output_folder = os.path.join(
        backend_folder, "processed", "tracking"
    )

    os.makedirs(output_folder, exist_ok=True)

    unique_ids = set()
    frames_processed = 0

    results = model.track(
        source=video_path,
        tracker="bytetrack.yaml",
        classes=[0],
        conf=0.35,
        stream=True,
        save=True,
        project=output_folder,
        name="run",
        exist_ok=True,
        verbose=False
    )

    for result in results:
        frames_processed += 1

        if result.boxes is not None and result.boxes.id is not None:
            player_ids = result.boxes.id.int().cpu().tolist()
            unique_ids.update(player_ids)

    return {
        "status": "success",
        "frames_processed": frames_processed,
        "unique_players_tracked": len(unique_ids),
        "player_ids": sorted(unique_ids),
        "output_folder": os.path.join(output_folder, "run")
    }
