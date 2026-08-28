#!/usr/bin/env python3
"""Fetch the upstream Reachy Mini part meshes and build the reference assemblies.

The upstream STLs live in git-LFS, so a plain raw.githubusercontent fetch only
returns pointer files. This pulls the real blobs through the LFS batch API (no
git-lfs binary needed), drops them in reference/upstream/, then writes the
reframed assemblies used by the skin models into reference/.

    python3 tools/fetch_reference.py

Upstream: pollen-robotics/reachy_mini,
src/reachy_mini/descriptions/reachy_mini/mjcf/assets/  (hardware files are
CC BY-SA-NC -- see reference/upstream/ATTRIBUTION.md).
"""
import json
import os
import sys
import urllib.request

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import reachy_frames as rf  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
UP = os.path.join(ROOT, "reference", "upstream")
REF = os.path.join(ROOT, "reference")

REPO = "pollen-robotics/reachy_mini"
ASSETS = ("https://raw.githubusercontent.com/" + REPO + "/main/src/reachy_mini/"
          "descriptions/reachy_mini/mjcf/assets/")
BATCH = "https://github.com/" + REPO + ".git/info/lfs/objects/batch"

PARTS = [
    # head
    "head_front_3dprint", "head_back_3dprint", "head_mic_3dprint",
    "neck_reference_3dprint",
    "antenna_holder_l_3dprint", "antenna_holder_r_3dprint",
    "antenna", "antenna_body_3dprint", "antenna_interface_3dprint",
    "dc15_a01_horn_dummy",
    # body
    "body_foot_3dprint", "body_turning_3dprint", "body_down_3dprint",
    "body_top_3dprint", "stewart_tricap_3dprint", "stewart_main_plate_3dprint",
    "5w_speaker", "bearing_85x110x13",
]


def fetch(names):
    os.makedirs(UP, exist_ok=True)
    todo, pointers = [], {}
    for n in names:
        p = os.path.join(UP, n + ".stl")
        if os.path.exists(p) and os.path.getsize(p) > 1000:
            continue
        raw = urllib.request.urlopen(ASSETS + n + ".stl").read().decode()
        oid = [l.split(":")[1] for l in raw.splitlines() if l.startswith("oid")][0]
        size = int([l.split(" ")[1] for l in raw.splitlines()
                    if l.startswith("size")][0])
        todo.append({"oid": oid, "size": size})
        pointers[oid] = p
    if not todo:
        print("upstream/ already complete")
        return
    req = urllib.request.Request(
        BATCH,
        data=json.dumps({"operation": "download", "transfers": ["basic"],
                         "objects": todo, "hash_algo": "sha256"}).encode(),
        headers={"Accept": "application/vnd.git-lfs+json",
                 "Content-Type": "application/vnd.git-lfs+json"})
    for o in json.load(urllib.request.urlopen(req))["objects"]:
        if "actions" not in o:
            print("  FAILED", pointers[o["oid"]], o.get("error"))
            continue
        a = o["actions"]["download"]
        blob = urllib.request.urlopen(
            urllib.request.Request(a["href"], headers=a.get("header", {}))).read()
        open(pointers[o["oid"]], "wb").write(blob)
        print("  got", os.path.basename(pointers[o["oid"]]), len(blob))


def up(name, scale=1000.0):
    return rf.load_stl(os.path.join(UP, name + ".stl"), scale)


def build():
    W = np.linalg.inv(rf.T_NECK)   # xl_330 -> HEAD

    # --- head, in HEAD ------------------------------------------------------
    shell = [up(n) for n in rf.HEAD_PARTS]
    for n, M in rf.HEAD_EXTRA.items():
        shell.append(rf.apply_tris(W @ M, up(n)))
    rf.save_stl(os.path.join(REF, "head_shell.stl"), np.concatenate(shell),
                b"reachy head shell, HEAD frame, mm")
    rf.save_stl(os.path.join(REF, "head_plate.stl"), up("neck_reference_3dprint"),
                b"reachy neck_reference plate, HEAD frame, mm")

    # --- antenna swept envelope (full turn), in HEAD -------------------------
    # Solid of revolution of the measured (r, z) envelope. Checking in the
    # 24-pose point cloud would cost 25 MB a side; this is the same volume.
    z0, z1 = rf.ANT_ARM_Z
    b0, b1 = rf.ANT_BASE_Z
    profile = [(0, b0), (rf.ANT_BASE_R, b0), (rf.ANT_BASE_R, z0),
               (rf.ANT_ARM_R, z0), (rf.ANT_ARM_R, z1), (rf.ANT_BASE_R, z1),
               (rf.ANT_BASE_R, b1), (0, b1)]
    for side, H in rf.ANT_HINGES.items():
        rf.save_stl(os.path.join(REF, f"antenna_envelope_{side}.stl"),
                    rf.apply_tris(W @ H, rf.revolve(profile)),
                    b"reachy antenna swept envelope, 360 deg, HEAD frame, mm")

    # --- body, in WORLD -----------------------------------------------------
    for out, group, note in (
            ("body_static.stl", rf.BODY_STATIC, b"welded to the world"),
            ("body_rotating.stl", rf.BODY_ROTATING, b"turns with yaw_body")):
        rf.save_stl(os.path.join(REF, out),
                    np.concatenate([rf.apply_tris(M, up(n))
                                    for n, M in group.items()]),
                    b"reachy " + note + b", WORLD frame, mm")

    print("wrote reference assemblies to", REF)
    print("  (head sits at world", rf.T_HEAD_IN_WORLD[:3, 3].round(2),
          "at the home pose; apply rf.T_HEAD_IN_WORLD to place it)")


if __name__ == "__main__":
    fetch(PARTS)
    build()
