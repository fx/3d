#!/usr/bin/env python3
"""Repack a single-filament mesh into a BambuStudio project, patching settings.

Takes a project saved out of BambuStudio as the template so that every profile
key, printer id and layer range is BambuStudio's own, then swaps in a new mesh,
drops the second filament part and the prime tower, and applies the overrides
this print needs.

  openscad -D 'part="body"' -o /tmp/body.stl vw-buzz-nose-bowl.scad
  ./make-bambu-3mf.py template.3mf /tmp/body.stl vw-buzz-nose-bowl-cutout.3mf
"""

import json
import re
import sys
import uuid
import zipfile

NAME = "vw-buzz-nose-bowl"
PLATE_CENTER = (128, 128)

# Overrides applied on top of whatever the template carries. See the comments
# for why each one is here; the rest of the profile is left untouched.
OVERRIDES = {
    # four loops of 0.42 must fit the 1.68 mm shell exactly, or the slicer
    # falls back to three plus gap fill and the corbel maths stops holding
    "inner_wall_line_width": "0.42",
    # first layer is a 1.68 mm wide ring, do not leave adhesion to a heuristic
    "brim_type": "outer_only",
    "brim_width": "8",
    # single filament: no purge, no tower, and the corner is free for the brim
    "enable_prime_tower": "0",
}

# Per-filament values; lists are padded to the template's filament count.
PER_FILAMENT = {
    "bridge_speed": "25",            # the cap at the apex closes on this
    "overhang_totally_speed": "10",  # template had filament 2 three times faster
    "outer_wall_speed": "100",       # visible surface at 0.08 mm layers
    "slow_down_layer_time": "12",    # top layers are tiny
}


def read_stl(path):
    raw = [tuple(round(float(c), 4) for c in m)
           for m in re.findall(r"vertex\s+(\S+)\s+(\S+)\s+(\S+)", open(path).read())]
    index, verts, tris = {}, [], []
    for i in range(0, len(raw), 3):
        tri = [index.setdefault(v, len(index)) for v in raw[i:i + 3]]
        for v in raw[i:i + 3]:
            if index[v] == len(verts):
                verts.append(v)
        if len(set(tri)) == 3:
            tris.append(tri)
    return verts, tris


def object_model(verts, tris, oid):
    v = "".join(f'<vertex x="{x}" y="{y}" z="{z}"/>' for x, y, z in verts)
    t = "".join(f'<triangle v1="{a}" v2="{b}" v3="{c}"/>' for a, b, c in tris)
    return (
        '<?xml version="1.0" encoding="UTF-8"?>'
        '<model unit="millimeter" xml:lang="en-US"'
        ' xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02"'
        ' xmlns:BambuStudio="http://schemas.bambulab.com/package/2021"'
        ' xmlns:p="http://schemas.microsoft.com/3dmanufacturing/production/2015/06"'
        ' requiredextensions="p">'
        '<metadata name="BambuStudio:3mfVersion">1</metadata>'
        f'<resources><object id="1" p:UUID="{oid}" type="model">'
        f'<mesh><vertices>{v}</vertices><triangles>{t}</triangles></mesh>'
        '</object></resources><build/></model>')


def root_model(oid, comp_uuid, build_uuid, item_uuid):
    x, y = PLATE_CENTER
    return (
        '<?xml version="1.0" encoding="UTF-8"?>'
        '<model unit="millimeter" xml:lang="en-US"'
        ' xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02"'
        ' xmlns:BambuStudio="http://schemas.bambulab.com/package/2021"'
        ' xmlns:p="http://schemas.microsoft.com/3dmanufacturing/production/2015/06"'
        ' requiredextensions="p">'
        '<metadata name="Application">openscad + make-bambu-3mf.py</metadata>'
        '<metadata name="BambuStudio:3mfVersion">1</metadata>'
        f'<resources><object id="3" p:UUID="{oid}" type="model"><components>'
        f'<component p:path="/3D/Objects/object_1.model" objectid="1"'
        f' p:UUID="{comp_uuid}" transform="1 0 0 0 1 0 0 0 1 0 0 0"/>'
        '</components></object></resources>'
        f'<build p:UUID="{build_uuid}">'
        f'<item objectid="3" p:UUID="{item_uuid}"'
        f' transform="1 0 0 0 1 0 0 0 1 {x} {y} 0" printable="1"/>'
        '</build></model>')


def model_settings(face_count, filaments):
    x, y = PLATE_CENTER
    maps = " ".join(["1"] * filaments)
    return (
        '<?xml version="1.0" encoding="UTF-8"?>'
        '<config><object id="3">'
        f'<metadata key="name" value="{NAME}"/>'
        '<metadata key="extruder" value="1"/>'
        f'<metadata face_count="{face_count}"/>'
        f'<part id="1" subtype="normal_part" uuid="{uuid.uuid4()}">'
        '<metadata key="name" value="body"/>'
        '<metadata key="matrix" value="1 0 0 0 0 1 0 0 0 0 1 0 0 0 0 1"/>'
        '<metadata key="extruder" value="1"/>'
        f'<mesh_stat face_count="{face_count}" edges_fixed="0"'
        ' degenerate_facets="0" facets_removed="0" facets_reversed="0"'
        ' backwards_edges="0"/></part></object>'
        '<plate><metadata key="plater_id" value="1"/>'
        '<metadata key="plater_name" value=""/>'
        '<metadata key="locked" value="false"/>'
        '<metadata key="filament_map_mode" value="Auto For Flush"/>'
        '<metadata key="filament_maps" value="' + maps + '"/>'
        '<model_instance><metadata key="object_id" value="3"/>'
        '<metadata key="instance_id" value="0"/>'
        '</model_instance></plate>'
        '<assemble>'
        f'<assemble_item object_id="3" instance_id="0"'
        f' transform="1 0 0 0 1 0 0 0 1 {x} {y} 0" offset="0 0 0"/>'
        '<assemble_item object_id="3" volume_id="0"'
        ' transform="1 0 0 0 1 0 0 0 1 0 0 0"/>'
        '</assemble></config>')


def patch_settings(raw):
    cfg = json.loads(raw)
    for k, v in OVERRIDES.items():
        print(f"  {k}: {cfg.get(k)} -> {v}")
        cfg[k] = v
    for k, v in PER_FILAMENT.items():
        old = cfg.get(k)
        if isinstance(old, list):
            print(f"  {k}: {old} -> {[v] * len(old)}")
            cfg[k] = [v] * len(old)
    return json.dumps(cfg, indent=4, sort_keys=True)


def main(template, stl, out):
    verts, tris = read_stl(stl)
    print(f"mesh: {len(verts)} vertices, {len(tris)} triangles")
    print("settings:")

    src = zipfile.ZipFile(template)
    settings = patch_settings(src.read("Metadata/project_settings.config"))
    keep = {"Metadata/layer_config_ranges.xml",
            "Metadata/cut_information.xml",
            "Metadata/filament_sequence.json",
            "3D/_rels/3dmodel.model.rels"}

    with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr("[Content_Types].xml", src.read("[Content_Types].xml"))
        # thumbnails are dropped, so their relationships go too
        z.writestr("_rels/.rels",
                   '<?xml version="1.0" encoding="UTF-8"?>'
                   '<Relationships xmlns="http://schemas.openxmlformats.org/'
                   'package/2006/relationships">'
                   '<Relationship Target="/3D/3dmodel.model" Id="rel-1"'
                   ' Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/'
                   '3dmodel"/></Relationships>')
        for name in keep:
            if name in src.namelist():
                z.writestr(name, src.read(name))
        z.writestr("3D/3dmodel.model", root_model(
            uuid.uuid4(), uuid.uuid4(), uuid.uuid4(), uuid.uuid4()))
        z.writestr("3D/Objects/object_1.model",
                   object_model(verts, tris, uuid.uuid4()))
        z.writestr("Metadata/model_settings.config",
                   model_settings(len(tris), len(json.loads(settings)["filament_type"])))
        z.writestr("Metadata/project_settings.config", settings)
    print("wrote", out)


if __name__ == "__main__":
    main(*sys.argv[1:4])
