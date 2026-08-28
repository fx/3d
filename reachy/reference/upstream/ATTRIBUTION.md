# Upstream part meshes

These STLs are unmodified copies of Reachy Mini hardware design files from

  https://github.com/pollen-robotics/reachy_mini
  src/reachy_mini/descriptions/reachy_mini/mjcf/assets/

They are stored in git-LFS upstream; `../../tools/fetch_reference.py` pulls the
real blobs through the LFS batch API and will recreate this directory.

## Licence

The upstream repository states:

> This project is licensed under the Apache 2.0 License.
> Hardware design files are licensed under Creative Commons BY-SA-NC.

These files are hardware design files, so **CC BY-SA-NC** applies to them and to
derivatives of them: attribute Pollen Robotics, share alike, non-commercial.
Nothing else in this repository is covered by that.

The models in `reachy/` are dimensioned against these meshes but contain no
upstream geometry — `head-helmet.scad` is parametric and imports nothing.

## Files

| file | used for |
|---|---|
| `head_front_3dprint.stl` | head outer shell (decimated to 20 970 tris upstream) |
| `head_back_3dprint.stl` | head outer shell (decimated) |
| `head_mic_3dprint.stl` | head outer shell, mic strip |
| `neck_reference_3dprint.stl` | head plate, the four M2.5 mounting pins |
| `antenna_holder_l_3dprint.stl` | antenna exit boss, left |
| `antenna_holder_r_3dprint.stl` | antenna exit boss, right |
| `antenna.stl` | antenna arm, for the swept envelope |
| `antenna_body_3dprint.stl` | antenna base |
| `antenna_interface_3dprint.stl` | antenna base |
| `dc15_a01_horn_dummy.stl` | motor horn, antenna base and Stewart legs |
| `body_foot_3dprint.stl` | static base, r <= 63 |
| `body_turning_3dprint.stl` | static base upper collar, r <= 51.5 |
| `body_down_3dprint.stl` | turning assembly, lower barrel |
| `body_top_3dprint.stl` | turning assembly, upper barrel (decimated) |
| `stewart_tricap_3dprint.stl` | turning assembly, motor cage |
| `stewart_main_plate_3dprint.stl` | turning assembly, motor plate |
| `5w_speaker.stl` | speaker envelope |
| `bearing_85x110x13.stl` | yaw bearing |
