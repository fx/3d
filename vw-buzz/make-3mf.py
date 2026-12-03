#!/usr/bin/env python3
"""Pack the body and inlay meshes into one BambuStudio/OrcaSlicer project 3MF.

One object, two parts, filament 1 and 2 pre-assigned.

  openscad -D 'part="body"' -o /tmp/body.stl vw-buzz-nose-flat.scad
  openscad -D 'part="logo"' -o /tmp/logo.stl vw-buzz-nose-flat.scad
  ./make-3mf.py /tmp/body.stl /tmp/logo.stl vw-buzz-nose-flat.3mf
"""

import re
import sys
import zipfile

PLATE_CENTER = (128, 128)  # 256 x 256 bed


def read_stl(path):
    text = open(path).read()
    raw = [tuple(round(float(c), 4) for c in m)
           for m in re.findall(r"vertex\s+(\S+)\s+(\S+)\s+(\S+)", text)]
    index, verts, tris = {}, [], []
    for i in range(0, len(raw), 3):
        tri = []
        for v in raw[i:i + 3]:
            if v not in index:
                index[v] = len(verts)
                verts.append(v)
            tri.append(index[v])
        if len(set(tri)) == 3:
            tris.append(tri)
    return verts, tris


def mesh_xml(verts, tris):
    v = "".join(f'<vertex x="{x}" y="{y}" z="{z}"/>' for x, y, z in verts)
    t = "".join(f'<triangle v1="{a}" v2="{b}" v3="{c}"/>' for a, b, c in tris)
    return f"<mesh><vertices>{v}</vertices><triangles>{t}</triangles></mesh>"


def build(parts, out):
    """parts: list of (name, stl_path, extruder)."""
    objects, config_parts = [], []
    for oid, (name, path, extruder) in enumerate(parts, start=1):
        verts, tris = read_stl(path)
        objects.append(f'<object id="{oid}" type="model">{mesh_xml(verts, tris)}</object>')
        config_parts.append(
            f'<part id="{oid}" subtype="normal_part">'
            f'<metadata key="name" value="{name}"/>'
            f'<metadata key="extruder" value="{extruder}"/>'
            f'<mesh_stat edges_fixed="0" degenerate_facets="0" facets_removed="0"'
            f' facets_reversed="0" backwards_edges="0"/></part>')
        print(f"{name}: {len(verts)} vertices, {len(tris)} triangles -> filament {extruder}")

    asm = len(parts) + 1
    components = "".join(
        f'<component objectid="{i}" transform="1 0 0 0 1 0 0 0 1 0 0 0"/>'
        for i in range(1, asm))
    x, y = PLATE_CENTER
    model = (
        '<?xml version="1.0" encoding="UTF-8"?>'
        '<model unit="millimeter" xml:lang="en-US"'
        ' xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02">'
        '<metadata name="Application">openscad + make-3mf.py</metadata>'
        f'<resources>{"".join(objects)}'
        f'<object id="{asm}" type="model"><components>{components}</components></object>'
        '</resources>'
        f'<build><item objectid="{asm}" transform="1 0 0 0 1 0 0 0 1 {x} {y} 0"'
        ' printable="1"/></build></model>')

    settings = (
        '<?xml version="1.0" encoding="UTF-8"?>'
        f'<config><object id="{asm}">'
        '<metadata key="name" value="vw-buzz-nose-flat"/>'
        '<metadata key="extruder" value="1"/>'
        f'{"".join(config_parts)}</object>'
        '<plate><metadata key="plater_id" value="1"/><model_instance>'
        f'<metadata key="object_id" value="{asm}"/>'
        '<metadata key="instance_id" value="0"/>'
        '</model_instance></plate></config>')

    content_types = (
        '<?xml version="1.0" encoding="UTF-8"?>'
        '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
        '<Default Extension="rels"'
        ' ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
        '<Default Extension="model"'
        ' ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml"/>'
        '</Types>')

    rels = (
        '<?xml version="1.0" encoding="UTF-8"?>'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Target="/3D/3dmodel.model" Id="rel-1"'
        ' Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>'
        '</Relationships>')

    with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr("[Content_Types].xml", content_types)
        z.writestr("_rels/.rels", rels)
        z.writestr("3D/3dmodel.model", model)
        z.writestr("Metadata/model_settings.config", settings)


if __name__ == "__main__":
    body, logo, out = sys.argv[1:4]
    build([("body", body, 1), ("logo", logo, 2)], out)
    print("wrote", out)
