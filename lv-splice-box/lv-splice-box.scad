// Low-voltage splice box  --  buried, open-bottom valve-box style
//
// An irrigation-valve-box style enclosure for outdoor low-voltage (landscape
// lighting) 12 ga wire splices. It is NOT waterproof; it shields the splices
// from roots and dirt.
//
//  * BODY  -- an open-bottom tube. The bottom (buried) edge has arched SLOTS
//             that cables feed in under, and the legs between the slots taper
//             to POINTS so the box can be pressed into the soil. It prints
//             UPSIDE DOWN (points up), so the points need no supports.
//  * LID   -- SCREWS onto the body (coarse jar-lid thread). In its center is a
//             fixed 1/2" threaded PORT.
//  * PIPE  -- screws into the port to carry the ONE spliced-in wire up to a
//             light fixture (instead of letting it run up through bare dirt).
//  * PLUG  -- caps the port when no pipe is used.
//
// MULTIPLE SIZES: change `inner_dia` and `body_h`. The number/size of slots is
// configurable too (`n_slots`, `slot_w`). The center PORT is a FIXED size and
// never changes, so one pipe and one plug fit every box size. (The lid-to-body
// thread does scale with the box, so lids are size-specific.)
//
// The center port is a straight-cut 1/2"-14 NPT nominal thread (NOT tapered):
// our pipe/plug thread fully; a real 1/2" male PVC conduit adapter threads a
// few turns and wedges hand-tight (fine for an unpressurized riser).
//
// Each part renders already oriented for printing:
//   openscad -D 'part="body"' -o body.stl lv-splice-box.scad
//   openscad -D 'part="lid"'  -o lid.stl  lv-splice-box.scad
//   openscad -D 'part="plug"' -o plug.stl lv-splice-box.scad
//   openscad -D 'part="pipe"' -o pipe.stl lv-splice-box.scad
// part="all" shows the assembly (preview only).
//
// All dimensions in millimetres.

$fn = 128;

/* ---------- What to render ---------- */
part = "all";           // "all", "body", "lid", "plug", "pipe"

/* ---------- Box size (change these per size) ---------- */
inner_dia = 120;        // inner chamber diameter
body_h    = 90;         // total body height
wall      = 3;          // wall thickness

/* ---------- Bottom slots + points ---------- */
n_slots      = 4;       // number of arched cable slots (and legs)
slot_w       = 45;      // slot width (chord, mm)
arch_straight= 14;      // straight height below the arched (semicircle) top
taper_h      = 16;      // height over which the legs taper to a point
tip_flat     = 0.3;     // half-width of the flat left at the point (printability)
slot_offset  = 45;      // angular offset of the slot pattern (deg)

/* ---------- Lid-to-body thread (scales with box) ---------- */
lid_pitch     = 5;      // coarse thread pitch
lid_thr_depth = 2.2;    // thread ridge depth (radial)
lid_thr_h     = 16;     // thread height on the body
lid_clr       = 0.5;    // radial clearance on the female (lid) thread
cap_wall      = 3;      // lid skirt wall (outside the thread)
cap_skirt_h   = 19;     // lid skirt height
lid_t         = 4;      // lid top-disc thickness
n_grip        = 16;     // grip ribs around the lid
grip_r        = 1.6;

/* ---------- FIXED center port thread (1/2"-14 NPT nominal, straight) ---------- */
thr_pitch = 1.814;      // 25.4/14 tpi
thr_dmaj  = 21.3;       // major dia (~0.840")
thr_dmin  = 18.9;       // minor dia
thr_len   = 12;         // pipe/plug thread engagement length
thr_clr   = 0.35;       // radial clearance on the female (port) thread
thr_seg   = 40;         // facets per thread turn (smoothness vs render time)

/* ---------- Center port boss (fixed) ---------- */
boss_wall   = 3.4;
boss_od     = thr_dmaj + 2*boss_wall;   // ~28.1
port_boss_h = 14;                       // boss depth (hangs into the box)

/* ---------- Pipe riser (screws into the port) ---------- */
pipe_bore     = 15;     // inner bore (feeds one 12 ga wire up)
pipe_riser    = 60;     // plain tube length above the collar
pipe_collar_t = 5;      // grip/stop collar

/* ---------- Plug (caps the port) ---------- */
plug_head_t = 5;

/* ---------- Derived ---------- */
ri = inner_dia/2;
ro = ri + wall;
H  = body_h;
rm = (ri + ro)/2;

/* ================= Thread primitive ================= *
 * A straight thread: one triangular ridge swept up as a helix by hulling
 * successive radial cross-sections, optionally around a core cylinder.
 *   core=true  -> solid male rod (pipe/plug) or full tapping tool (port)
 *   core=false -> ridges only, to add onto / carve an existing wall
 * Used as a solid for male parts and as a subtraction tool to tap females. */
module _tooth(poly, ang, z) {
    rotate([0, 0, ang]) translate([0, 0, z]) rotate([90, 0, 0])
        linear_extrude(0.02, center=true) polygon(poly);
}
module male_thread(dmaj, dmin, pitch, length, clr=0, lead=true, core=true) {
    rmaj  = dmaj/2 + clr;
    rmin  = dmin/2 + clr;
    rin   = rmin - 0.4;               // sink the tooth root so ridge + core fuse
    crest = pitch*0.14;
    root  = pitch*0.88;
    poly  = [[rin,-root/2],[rmaj,-crest/2],[rmaj,crest/2],[rin,root/2]];
    n     = ceil((length/pitch)*thr_seg);
    difference() {
        union() {
            if (core) cylinder(h=length, r=rmin);
            for (i=[0:n-1]) hull() {
                _tooth(poly, 360*i/thr_seg,     pitch*i/thr_seg);
                _tooth(poly, 360*(i+1)/thr_seg, pitch*(i+1)/thr_seg);
            }
        }
        if (lead) {
            translate([0,0,-0.01]) _tipcut(rmin, rmaj);
            translate([0,0,length+0.01]) mirror([0,0,1]) _tipcut(rmin, rmaj);
        }
    }
}
module _tipcut(rmin, rmaj) {
    difference() {
        cylinder(h=1.6, r=rmaj+1);
        cylinder(h=1.6, r1=rmin-0.1, r2=rmaj+0.6);
    }
}
module tube(r1, r2, h) {
    difference() {
        cylinder(h=h, r=r2);
        translate([0,0,-1]) cylinder(h=h+2, r=r1);
    }
}

/* ================= Body (open-bottom tube) ================= */
// 2D arch (tombstone) profile, width w, straight sides then a semicircle top.
module arch2d(w, straight) {
    union() {
        translate([-w/2, 0]) square([w, straight]);
        translate([0, straight]) circle(d=w, $fn=64);
    }
}
module body() {
    e = tip_flat;
    // wall cross-section, full above taper_h, tapering to a point at z=0
    prof = [ [ri,taper_h], [ri,H], [ro,H], [ro,taper_h], [rm+e,0], [rm-e,0] ];
    // slot cutter reaches past the inner wall even at the chord ends
    chord_in = sqrt(ri*ri - (slot_w/2)*(slot_w/2));
    y_out    = ro + 2;
    depth    = y_out - (chord_in - 3);
    arch_h   = arch_straight + slot_w/2;
    // clip flush at the top rim (z=H): the thread helix otherwise runs slightly
    // past it, which would keep the flipped body from printing flat.
    intersection() {
        cylinder(h=H, r=ro+lid_thr_depth+5);
        difference() {
            union() {
                rotate_extrude() polygon(prof);
                // external lid thread near the top rim (ridges fused onto the wall)
                translate([0,0,H-lid_thr_h])
                    male_thread(2*(ro+lid_thr_depth), 2*ro, lid_pitch, lid_thr_h, core=false);
            }
            // arched cable slots at the bottom edge
            for (i=[0:n_slots-1])
                rotate([0,0, i*360/n_slots + slot_offset])
                    translate([0, y_out, 0])
                        rotate([90,0,0])
                            linear_extrude(depth)
                                arch2d(slot_w, arch_h - slot_w/2);
        }
    }
}

/* ================= Lid (screws onto the body) ================= */
// Printed as-is: top disc on the bed, skirt threads + center boss point up.
module grip_ribs(Rout, z0, h) {
    for (i=[0:n_grip-1])
        rotate([0,0, i*360/n_grip]) translate([Rout,0,z0]) cylinder(h=h, r=grip_r);
}
module lid() {
    minor_f = 2*(ro + lid_clr);                       // female crest dia
    major_f = 2*(ro + lid_thr_depth + lid_clr);       // female valley dia
    Rout    = major_f/2 + cap_wall;
    difference() {
        union() {
            cylinder(h=lid_t, r=Rout);                              // top disc (outside face)
            translate([0,0,lid_t]) tube(minor_f/2, Rout, cap_skirt_h); // threaded skirt ring
            translate([0,0,lid_t]) cylinder(h=port_boss_h, r=boss_od/2); // center boss (into box)
            grip_ribs(Rout, lid_t, cap_skirt_h);
        }
        // carve female valleys into the skirt inner wall
        translate([0,0,lid_t-0.01])
            male_thread(major_f, minor_f, lid_pitch, cap_skirt_h+0.02, clr=0, core=false, lead=false);
        // tap the center port through the disc + boss
        translate([0,0,-0.01])
            male_thread(thr_dmaj, thr_dmin, thr_pitch, lid_t+port_boss_h+0.02, clr=thr_clr, core=true, lead=false);
    }
}

/* ================= Plug (caps the port) ================= */
// Head-down / thread-up = print ready. Turning slot in the exposed face.
module plug() {
    ov = 1;
    difference() {
        union() {
            cylinder(h=plug_head_t, r=(boss_od+3)/2);
            translate([0,0,plug_head_t-ov]) male_thread(thr_dmaj, thr_dmin, thr_pitch, thr_len);
        }
        translate([0,0,-0.01]) linear_extrude(2.2)
            square([(boss_od+3)*0.92, 6], center=true);
    }
}

/* ================= Pipe riser ================= */
module pipe() {
    ov = 1;
    difference() {
        union() {
            male_thread(thr_dmaj, thr_dmin, thr_pitch, thr_len);
            translate([0,0,thr_len-ov]) cylinder(h=pipe_collar_t+ov, r=(boss_od+3)/2);
            translate([0,0,thr_len+pipe_collar_t-ov]) cylinder(h=pipe_riser+ov, r=thr_dmaj/2);
        }
        translate([0,0,-1]) cylinder(h=thr_len+pipe_collar_t+pipe_riser+2, r=pipe_bore/2);
    }
}

/* ================= Dispatch ================= */
if (part == "body") {
    translate([0,0,H]) rotate([180,0,0]) body();     // points up for printing
} else if (part == "lid") {
    lid();                                            // print ready
} else if (part == "plug") {
    plug();
} else if (part == "pipe") {
    translate([0,0,thr_len+pipe_collar_t+pipe_riser]) rotate([180,0,0]) pipe();
} else if (part == "all") {
    body();
    translate([0,0, H + lid_t + 2]) rotate([180,0,0]) lid();   // lid screwed on top
    translate([ro + 55, 0, 0]) pipe();
    translate([ro + 55, 55, 0]) plug();
}
