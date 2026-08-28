"""Frames and mesh helpers for the Reachy Mini reference geometry.

Every transform here is transcribed from pollen-robotics/reachy_mini,
src/reachy_mini/descriptions/reachy_mini/mjcf/reachy_mini.xml, at the home
pose (all joints zero). MuJoCo quaternions are (w, x, y, z) and positions are
metres; everything this module produces is in millimetres.

Two frames are used throughout:

  WORLD  the MJCF world frame. +Z up, origin at the base of body_foot.
         The yaw_body axis is world +Z through x = y = 0.

  HEAD   the local frame of the neck_reference_3dprint mesh, which is also
         the frame head_front / head_back / head_mic are expressed in.
         +X robot left-right, +Y towards the back, +Z up, origin at the
         centre of the head shell. At the home pose it is world-aligned and
         sits at world (0, -5, 202.07).
"""
import struct
import numpy as np

# --------------------------------------------------------------------- meshes


def load_stl(path, scale=1.0):
    """Return an (n, 3, 3) triangle array. Handles binary and ASCII STL."""
    d = open(path, "rb").read()
    if d[:5] == b"solid" and b"facet normal" in d[:2000]:
        vs = [tuple(map(float, l.split()[1:4]))
              for l in d.decode(errors="ignore").splitlines()
              if l.strip().startswith("vertex")]
        return np.array(vs).reshape(-1, 3, 3) * scale
    n = struct.unpack("<I", d[80:84])[0]
    T = np.zeros((n, 3, 3))
    for i in range(n):
        o = 84 + i * 50 + 12
        T[i] = np.frombuffer(d[o:o + 36], dtype="<f4").reshape(3, 3)
    return T * scale


def save_stl(path, T, header=b"reachy reference"):
    with open(path, "wb") as f:
        f.write(header.ljust(80, b"\0"))
        f.write(struct.pack("<I", len(T)))
        for t in T:
            n = np.cross(t[1] - t[0], t[2] - t[0])
            nn = np.linalg.norm(n)
            n = n / nn if nn else n
            f.write(struct.pack("<3f", *n))
            for v in t:
                f.write(struct.pack("<3f", *v))
            f.write(b"\0\0")


def sample_triangles(T, spacing=0.7):
    """Barycentric samples over every triangle, roughly one per `spacing` mm.

    The upstream visual meshes are decimated to ~1 vertex per 5 mm, so binning
    vertices alone badly under-samples any grid finer than that.
    """
    e1, e2 = T[:, 1] - T[:, 0], T[:, 2] - T[:, 0]
    area = np.linalg.norm(np.cross(e1, e2), axis=1) / 2
    n = np.clip(np.ceil(np.sqrt(area) / spacing).astype(int), 1, 24)
    out = []
    for k in np.unique(n):
        sel = n == k
        u, v = np.meshgrid((np.arange(k) + 0.5) / k, (np.arange(k) + 0.5) / k)
        u, v = u.ravel(), v.ravel()
        keep = u + v <= 1.0
        u, v = u[keep], v[keep]
        out.append((T[sel, 0][:, None, :]
                    + e1[sel][:, None, :] * u[None, :, None]
                    + e2[sel][:, None, :] * v[None, :, None]).reshape(-1, 3))
    return np.vstack(out)


def revolve(profile, segments=96):
    """Solid of revolution of a closed (r, z) polygon about +Z. Returns tris."""
    P = np.asarray(profile, float)
    ang = np.linspace(0, 2 * np.pi, segments, endpoint=False)
    c, s = np.cos(ang), np.sin(ang)
    tris = []
    for i in range(len(P)):
        (r0, z0), (r1, z1) = P[i], P[(i + 1) % len(P)]
        if r0 == 0 and r1 == 0:
            continue
        for j in range(segments):
            k = (j + 1) % segments
            a = np.array([r0 * c[j], r0 * s[j], z0])
            b = np.array([r0 * c[k], r0 * s[k], z0])
            d = np.array([r1 * c[k], r1 * s[k], z1])
            e = np.array([r1 * c[j], r1 * s[j], z1])
            if r0 == 0:
                tris.append([a, d, e])
            elif r1 == 0:
                tris.append([a, b, d])
            else:
                tris += [[a, b, d], [a, d, e]]
    return np.array(tris)


def quat_mat(q):
    w, x, y, z = q
    return np.array([
        [1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
        [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
        [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])


def X(pos_m, quat_wxyz):
    """MJCF pos/quat -> 4x4, translation converted to millimetres."""
    M = np.eye(4)
    M[:3, :3] = quat_mat(np.array(quat_wxyz, float))
    M[:3, 3] = np.array(pos_m, float) * 1000.0
    return M


def apply(M, P):
    return P @ M[:3, :3].T + M[:3, 3]


def apply_tris(M, T):
    return apply(M, T.reshape(-1, 3)).reshape(-1, 3, 3)


# ------------------------------------------------------- kinematics, home pose

# worldbody -> body_foot_3dprint (welded, identity)
T_FOOT = np.eye(4)
# body_foot_3dprint -> body_down_3dprint (the yaw_body hinge, range +-160 deg)
T_DOWN = X((-2.45997e-07, 0, 0.0348), (0.707107, 0, 0, -0.707107))
# body_down -> ... -> xl_330: the head hangs off Stewart leg 6 in the MJCF tree
T_HORN6 = X((0.0328112, 0.0304906, 0.0418333),
            (0.353553, -0.353553, -0.612372, 0.612372))
T_ROD6 = X((0.04, 0, 0.007), (0.0566689, 0.865869, 0.496711, -0.018366))
T_XL330 = X((-0.085, 0, 0), (0, 1, 0, 0))
# xl_330 -> HEAD (the neck_reference_3dprint geom frame)
T_NECK = X((-0.0535717, -0.0190178, 0.0256147),
           (0.664652, 0.38283, -0.641585, -0.00682952))

T_HEAD_IN_DOWN = T_HORN6 @ T_ROD6 @ T_XL330 @ T_NECK
T_HEAD_IN_WORLD = T_FOOT @ T_DOWN @ T_HEAD_IN_DOWN

# Parts whose mesh frame is HEAD itself.
HEAD_PARTS = ["head_front_3dprint", "head_back_3dprint", "head_mic_3dprint"]
# Parts on xl_330 with their own geom transform.
HEAD_EXTRA = {
    "antenna_holder_l_3dprint": X((-0.0536682, -0.0188765, 0.0257182),
                                  (0.664652, 0.38283, -0.641585, -0.00682952)),
    "antenna_holder_r_3dprint": X((-0.0536682, -0.0188765, 0.0257182),
                                  (0.664652, 0.38283, -0.641585, -0.00682952)),
}
# Antenna hinges, on xl_330. Each rotates about its own local +Z, unlimited.
ANT_HINGES = {
    "right": X((-0.0948524, 0.0197779, -0.00445785),
               (0.652996, 0.376401, 0.603671, -0.259807)),
    "left": X((-0.0764135, -0.0324475, 0.0840224),
              (0.266359, 0.455758, 0.848455, -0.0382396)),
}
# One antenna assembly, in its hinge frame.
ANT_SUBPARTS = [
    ("antenna", X((0, -0.0588, -0.0103), (1, 0, 0, 0))),
    ("dc15_a01_horn_dummy", X((0, 0, 0.0065), (0.707107, -0.707107, 0, 0))),
    ("antenna_interface_3dprint", X((0, 0, 0), (0, 0, 0.707107, -0.707107))),
    ("antenna_body_3dprint", X((0, 0, -0.0028), (0, 0, 0.707107, -0.707107))),
]

# Body geoms. STATIC ones are welded to the world; ROTATING ones turn with
# yaw_body, so a co-rotating skin bolts to these and a static shell must
# clear their swept envelope.
BODY_STATIC = {                                   # on body_foot_3dprint
    "body_foot_3dprint": T_FOOT @ X((-2.45997e-07, 0, 0.2298),
                                    (0.707107, 0, 0, 0.707107)),
    "body_turning_3dprint": T_FOOT @ X((-2.45997e-07, 0, 0.2298),
                                       (0.707107, 0, 0, 0.707107)),
}
BODY_ROTATING = {                                 # on body_down_3dprint
    "body_down_3dprint": T_DOWN @ X((0, 0, 0.195), (0, 0, 0, 1)),
    "body_top_3dprint": T_DOWN @ X((0, 0, 0.195), (0, 0, 0, 1)),
    "stewart_tricap_3dprint": T_DOWN @ X((0, 0, 0.195), (0, 0, 0, 1)),
    "stewart_main_plate_3dprint": T_DOWN @ X((0, 0, 0.195), (0, 0, 0, 1)),
    "5w_speaker": T_DOWN @ X((0, -0.005, 0.0535833), (0, 0, 0.707107, 0.707107)),
    "bearing_85x110x13": T_DOWN @ X((0, 0, -0.0115), (0.5, 0.5, 0.5, 0.5)),
}

# Measured envelope of one antenna swept through a full turn, in its hinge
# frame: beyond the base boss the arm is a thin disc.
ANT_ARM_Z = (-15.0, -5.6)
ANT_ARM_R = 168.7
ANT_BASE_R = 12.0
ANT_BASE_Z = (-16.0, 5.6)

# Superellipsoid fitted to the assembled head shell, in HEAD (mm).
HEAD_FIT = dict(a=75.7, b=46.9, c=47.4, n=6)


def superellipsoid_f(P, a, b, c, n):
    return ((np.abs(P[:, 0]) / a) ** n + (np.abs(P[:, 1]) / b) ** n
            + (np.abs(P[:, 2]) / c) ** n)
