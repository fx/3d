// Cap-level fit test  --  round 3.
//
// Round 2's pucks lied. A puck prints its boss on layers that contain nothing
// else, so the tower runs hot and the slot comes out undersized = artificially
// tight. In a real cap the boss prints alongside an 18 mm perimeter, comes out
// at true size, and B10 (socket 1.353 / 1.213) falls straight off. So this round
// tests full caps -- same geometry, same print context as the thing we ship.
//
// Five samples, engraved on the top face:
//
//   10  05  00  -5   socket_slop, skirted cap, BOX arms
//   N1                same as 10 but NO SKIRT (the app-cap shape)
//
// N1 is the control: if it grips like the round-2 puck did while 10 does not,
// the difference is the enclosed boss cooling badly inside the skirt, not the
// socket size.
//
// Negative slop cuts the socket below BOX nominal (at -0.05: 1.336 / 1.196),
// which is the size the *printed* part needs, not the size the stem is.
//
// Print exactly like a keycap: engraved face DOWN on the plate, no supports.
//
//   openscad -o cap-fit-test.stl cap-fit-test.scad

include <keycap.scad>;
part = "none";

$fn = 128;

slops   = [0.10, 0.05, 0.00, -0.05];
gap     = 3;
label_d = 0.6;
label_z = 3.6;

module label(txt) {
  translate([0, 0, cap_h - label_d])
    linear_extrude(label_d + 0.01)
      text(txt, size = label_z, font = "Liberation Sans:style=Bold",
           halign = "center", valign = "center");
}

module sample(s, txt) {
  difference() {
    union() {
      cap_shell();
      translate([0, 0, cap_h - roof - stem_throw]) stem(stem_od, s, ARM_BOX);
    }
    label(txt);
  }
}

// Same plate + boss as a skirtless cap, lifted so every sample sits on the bed
// at the same height and prints face-down together.
module sample_noskirt(s, txt) {
  difference() {
    union() {
      translate([0, 0, cap_h - roof]) linear_extrude(roof) rsq(cap_w, cap_d, corner_r);
      translate([0, 0, cap_h - roof - stem_throw]) stem(stem_od, s, ARM_BOX);
    }
    label(txt);
  }
}

pitch_x = cap_w + gap;
n = len(slops) + 1;

for (i = [0 : len(slops) - 1])
  translate([i * pitch_x - (n - 1) * pitch_x / 2, 0, 0])
    sample(slops[i], str(slops[i] < 0 ? "-" : "",
                         slops[i] < 0.1 && slops[i] >= 0 ? "0" : "",
                         round(abs(slops[i]) * 100)));

translate([len(slops) * pitch_x - (n - 1) * pitch_x / 2, 0, 0])
  sample_noskirt(0.10, "N1");
