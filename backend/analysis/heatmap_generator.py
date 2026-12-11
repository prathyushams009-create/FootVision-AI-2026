
import os
import cv2
import numpy as np


def generate_heatmap(movement_data, player_id=None, video_width=720, video_height=1280):
    if not movement_data:
        return {
            "status": "error",
            "message": "No movement data available."
        }

    width = max(1, int(video_width))
    height = max(1, int(video_height))

    heatmap = np.zeros((height, width), dtype=np.float32)

    if player_id is not None:
        players_to_process = (
            {player_id: movement_data[player_id]}
            if player_id in movement_data
            else {}
        )
    else:
        players_to_process = movement_data

    if not players_to_process:
        return {
            "status": "error",
            "message": "Player movement data not found."
        }

    for positions in players_to_process.values():
        for position in positions:
            x = int(position["normalized_x"] * (width - 1))
            y = int(position["normalized_y"] * (height - 1))

            x = max(0, min(x, width - 1))
            y = max(0, min(y, height - 1))

            cv2.circle(heatmap, (x, y), 25, 1, -1)

    heatmap = cv2.GaussianBlur(heatmap, (0, 0), 25)

    if heatmap.max() > 0:
        heatmap = (
            heatmap / heatmap.max() * 255
        ).astype(np.uint8)

    colored_heatmap = cv2.applyColorMap(
        heatmap,
        cv2.COLORMAP_JET
    )

    output_folder = "processed/heatmaps"
    os.makedirs(output_folder, exist_ok=True)

    filename = (
        f"player_{player_id}_heatmap.jpg"
        if player_id is not None
        else "team_heatmap.jpg"
    )

    output_path = os.path.join(output_folder, filename)

    success = cv2.imwrite(output_path, colored_heatmap)

    if not success:
        return {
            "status": "error",
            "message": "Unable to save heatmap."
        }

    return {
        "status": "success",
        "output_image": output_path,
        "players_included": len(players_to_process),
        "width": width,
        "height": height
    }
