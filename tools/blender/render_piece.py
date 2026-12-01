"""Render a 3D piece (mesh) to a transparent PNG using an orthographic camera.

Usage (Blender):
  blender --background scene.blend --python render_piece.py -- \
      --object "WallBrick" --out "wall_brick.png" --size 128 256

The script sets up an orthographic camera at 30 deg elevation / 45 deg azimuth,
renders with transparent background, and writes a metadata JSON next to the PNG.
"""
import argparse
import json
import math
import os
import sys

import bpy


def parse_args():
    argv = sys.argv
    if "--" in argv:
        argv = argv[argv.index("--") + 1:]
    else:
        argv = []
    p = argparse.ArgumentParser()
    p.add_argument("--object", required=True)
    p.add_argument("--out", required=True)
    p.add_argument("--size", nargs=2, type=int, default=[128, 256])
    p.add_argument("--padding", type=int, default=4)
    return p.parse_args(argv)


def setup_camera():
    # Orthographic camera at 30 deg elevation, 45 deg azimuth.
    cam_data = bpy.data.cameras.new("IsoCam")
    cam_data.type = "ORTHO"
    cam_data.ortho_scale = 2.0
    cam_obj = bpy.data.objects.new("IsoCam", cam_data)
    bpy.context.scene.collection.objects.link(cam_obj)
    bpy.context.scene.camera = cam_obj

    elev = math.radians(30.0)
    azim = math.radians(45.0)
    dist = 10.0
    x = dist * math.cos(elev) * math.cos(azim)
    y = dist * math.cos(elev) * math.sin(azim)
    z = dist * math.sin(elev)
    cam_obj.location = (x, y, z)
    # Point at origin.
    direction = (0 - x, 0 - y, 0 - z)
    rot = direction.to_track_quat("-Z", "Y")
    cam_obj.rotation_euler = rot.to_euler()
    return cam_obj


def setup_render(size, out_path):
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE"
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"
    scene.render.film_transparent = True
    scene.render.resolution_x = size[0]
    scene.render.resolution_y = size[1]
    scene.render.resolution_percentage = 100
    scene.render.filepath = out_path


def main():
    args = parse_args()
    obj = bpy.data.objects.get(args.object)
    if obj is None:
        raise SystemExit("Object not found: %s" % args.object)

    # Hide everything except the target object.
    for o in bpy.context.scene.objects:
        o.hide_render = (o != obj)

    setup_camera()
    setup_render(args.size, args.out)
    bpy.ops.render.render(write_still=True)

    # Write metadata.
    meta = {
        "object": args.object,
        "size": list(args.size),
        "camera": {"elevation_deg": 30, "azimuth_deg": 45, "projection": "orthographic"},
        "pivot": "bottom_center",
    }
    meta_path = os.path.splitext(args.out)[0] + ".json"
    with open(meta_path, "w") as f:
        json.dump(meta, f, indent=2)
    print("Rendered %s -> %s" % (args.object, args.out))


if __name__ == "__main__":
    main()
