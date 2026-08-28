#!/usr/bin/env python3
"""Pack several STLs into one Bambu-Studio-ready 3MF, one filament per part.

A multi-colour logo cannot be a single mesh -- the black inlay has to exist as
its own volume. What we can avoid is handing the slicer two loose files: this
writes ONE 3mf holding both volumes as parts of a single object, with the
filament already assigned, so it opens ready to slice.

Geometry is emitted FLIPPED (rotated 180 degrees about X, dropped onto z=0), so
the cap lands top-face-down on the plate the way it has to print.

    python3 make-3mf.py plex.3mf plex-body.stl:1 plex-legend.stl:2

The number after the colon is the filament slot. The structure follows the
layout Bambu Studio itself writes (see any project 3mf in this repo): meshes in
3D/3dmodel.model, a component object grouping them, and Metadata/model_settings
.config naming each part and its extruder.
"""

import os
import sys
import zipfile

PLATE_CENTRE = (128.0, 128.0)   # X1C 256 x 256 bed


def read_stl(path):
    """ASCII STL -> list of (v0, v1, v2)."""
    tris, cur = [], []
    with open(path) as f:
        for line in f:
            line = line.strip()
            if line.startswith("vertex"):
                cur.append(tuple(float(v) for v in line.split()[1:4]))
                if len(cur) == 3:
                    tris.append(tuple(cur))
                    cur = []
    if not tris:
        raise SystemExit("%s: no triangles (binary STL?)" % path)
    return tris


def flip(tris):
    """Rotate 180 about X and sit on z=0. Proper rotation, so winding is kept."""
    flipped = [tuple((x, -y, -z) for x, y, z in t) for t in tris]
    zmin = min(v[2] for t in flipped for v in t)
    return [tuple((x, y, z - zmin) for x, y, z in t) for t in flipped]


def signed_volume(tris):
    return sum((a[0] * (b[1] * c[2] - b[2] * c[1])
                - a[1] * (b[0] * c[2] - b[2] * c[0])
                + a[2] * (b[0] * c[1] - b[1] * c[0])) / 6.0 for a, b, c in tris)


def mesh_xml(tris, obj_id):
    verts, index, out = [], {}, []
    for tri in tris:
        idx = []
        for v in tri:
            key = tuple(round(c, 6) for c in v)
            if key not in index:
                index[key] = len(verts)
                verts.append(key)
            idx.append(index[key])
        out.append(idx)
    lines = ['  <object id="%d" type="model">' % obj_id, "   <mesh>", "    <vertices>"]
    lines += ['     <vertex x="%g" y="%g" z="%g"/>' % v for v in verts]
    lines += ["    </vertices>", "    <triangles>"]
    lines += ['     <triangle v1="%d" v2="%d" v3="%d"/>' % tuple(t) for t in out]
    lines += ["    </triangles>", "   </mesh>", "  </object>"]
    return "\n".join(lines), len(out)


def build(target, parts):
    """parts: list of (name, triangles, extruder)."""
    group_id = len(parts) + 1
    meshes, faces = [], []
    for i, (_, tris, _) in enumerate(parts, start=1):
        xml, n = mesh_xml(tris, i)
        meshes.append(xml)
        faces.append(n)

    components = "\n".join(
        '    <component objectid="%d" transform="1 0 0 0 1 0 0 0 1 0 0 0"/>' % i
        for i in range(1, len(parts) + 1))

    model = """<?xml version="1.0" encoding="UTF-8"?>
<model unit="millimeter" xml:lang="en-US" xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02">
 <metadata name="Application">keycaps/make-3mf.py</metadata>
 <resources>
%s
  <object id="%d" type="model">
   <components>
%s
   </components>
  </object>
 </resources>
 <build>
  <item objectid="%d" transform="1 0 0 0 1 0 0 0 1 %g %g 0" printable="1"/>
 </build>
</model>
""" % ("\n".join(meshes), group_id, components, group_id,
       PLATE_CENTRE[0], PLATE_CENTRE[1])

    cfg = ['<?xml version="1.0" encoding="UTF-8"?>', "<config>",
           '  <object id="%d">' % group_id,
           '    <metadata key="name" value="%s"/>' % os.path.basename(target),
           '    <metadata key="extruder" value="%d"/>' % parts[0][2]]
    for i, (name, _, extruder) in enumerate(parts, start=1):
        cfg += ['    <part id="%d" subtype="normal_part">' % i,
                '      <metadata key="name" value="%s"/>' % name,
                '      <metadata key="matrix" value="1 0 0 0 0 1 0 0 0 0 1 0 0 0 0 1"/>',
                '      <metadata key="extruder" value="%d"/>' % extruder,
                '      <mesh_stat face_count="%d" edges_fixed="0" degenerate_facets="0" '
                'facets_removed="0" facets_reversed="0" backwards_edges="0"/>' % faces[i - 1],
                "    </part>"]
    cfg += ["  </object>", "</config>", ""]

    content_types = """<?xml version="1.0" encoding="UTF-8"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
 <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
 <Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml"/>
 <Default Extension="png" ContentType="image/png"/>
</Types>
"""
    rels = """<?xml version="1.0" encoding="UTF-8"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
 <Relationship Target="/3D/3dmodel.model" Id="rel-1" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>
</Relationships>
"""

    with zipfile.ZipFile(target, "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr("[Content_Types].xml", content_types)
        z.writestr("_rels/.rels", rels)
        z.writestr("3D/3dmodel.model", model)
        z.writestr("Metadata/model_settings.config", "\n".join(cfg))
    return faces


if __name__ == "__main__":
    if len(sys.argv) < 3:
        raise SystemExit(__doc__)
    target, specs = sys.argv[1], sys.argv[2:]
    parts = []
    for spec in specs:
        path, _, extruder = spec.partition(":")
        name = os.path.splitext(os.path.basename(path))[0]
        tris = flip(read_stl(path))
        vol = signed_volume(tris)
        if vol <= 0:
            raise SystemExit("%s: normals point inward (signed volume %.2f)" % (path, vol))
        parts.append((name, tris, int(extruder or 1)))
    faces = build(target, parts)
    print("%s  %s" % (target, ", ".join(
        "%s -> filament %d (%d faces)" % (p[0], p[2], f)
        for p, f in zip(parts, faces))))
