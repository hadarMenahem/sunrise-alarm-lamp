// =====================================================================
//  SUNRISE ALARM LAMP - "TOWER" ENCLOSURE  (v3, measured electronics)
//  All sizes in mm. Change a number below, press F5 (preview) or F6
//  (render), then File > Export > STL.
//
//  "Left" and "right" in this file always mean AS SEEN FROM THE FRONT
//  (the side with the screen). "Rear" is the back wall.
//
//  Choose which part to show / export:
//    "fit_test" black  - PRINT FIRST: one clip + a small tray-slot sample
//    "ir_test"  black  - PRINT FIRST: small square with the IR pocket
//    "panel"    black  - PRINT FIRST: front panel (LCD + IR receiver)
//    "clips"    black  - the 4 clips that hold the perfboard
//    "tray"     black  - bottom plate that carries the electronics
//    "shell"    black  - the walls of the base
//    "deck"     black  - top plate of the base, holds core + diffuser
//    "core"     WHITE  - tube the LED strip winds around
//    "diffuser" WHITE  - thin outer tube (print in vase mode)
//    "cap"      any    - vented lid on top
//    "assembly" / "exploded" / "inside" - pictures only, do not print
// =====================================================================
part = "assembly";

// ---------- 1. PRINT FIT (tune these to your printer) ----------------
fit        = 0.3;   // gap for parts that slide together
slot_fit   = 0.1;   // gap around the clip tongues (smaller = tighter).
                    // Pick it with the fit test: slots with 1, 2, 3 dots
                    // are 0.05, 0.10, 0.15.
$fn        = 96;    // roundness of circles
eps        = 0.01;

// ---------- 2. LED STRIP ---------------------------------------------
strip_len   = 3000; // length of strip wound on the core (cut to 3 m)
strip_w     = 8;    // strip width
strip_clear = 0.5;  // extra room so the strip drops in easily
ridge_w     = 2.0;  // guide ridge between two turns (height along tube)
ridge_h     = 0.6;  // how far the ridge sticks out

// ---------- 3. CORE (white) ------------------------------------------
core_od     = 100;  // outside diameter
core_wall   = 0.8;  // 2 lines of a 0.4 nozzle; the spiral ridge stiffens it
core_margin = 5;    // plain band at top and bottom
wire_slot   = [12, 10];  // [width, height] slot at the core's BOTTOM where
                         // the strip's wires go into the base
wire_angle  = 90;   // where the wires go down: 90 = toward the rear
deck_gap_w  = 20;   // gap in the deck's inner ring, lined up with the slot

// ---------- 4. DIFFUSER (white, vase mode) ---------------------------
diff_gap    = 20;   // air gap between strip and diffuser (blends light)
diff_wall   = 0.6;  // = the line width you set in Cura for vase mode

// ---------- 5. ELECTRONICS (measured 5 Dec 2026) ---------------------
board_size   = [90, 70];  // perfboard [left-right, front-back]
board_pcb_t  = 1.6;       // perfboard thickness
below_board  = 9;         // tallest thing under the board (wires, joints)
above_board  = 60;        // tallest thing above it (RTC 48 + jumper plugs)
board_rear_gap = 30;      // free space behind the board for wires to bend

loop_side    = 1;    // red wire loop on the LEFT (-1) or RIGHT (+1) edge
loop_bulge   = 4;    // how far the loop sticks out of that edge

usb_corner      = -1;  // USB measured from the LEFT (-1) or RIGHT (+1)
                       // rear corner of the board
usb_from_corner = 29;  // USB centre, measured from that corner
usb_reach       = 17;  // how far the USB plug sticks out past the board
usb_slot_w      = 16;  // rear slot width (USB-C cable plug + 12 V cable)
usb_slot_top    = 25;  // slot reaches this far above the board's top

// ---------- 6. BASE ---------------------------------------------------
base_w      = 156;  // base is a rounded square, this is its side
base_r      = 14;   // corner radius
wall        = 1.6;  // wall thickness of the shell (4 lines of 0.4)
top_clear   = 3;    // air between the tallest part and the deck
lip_t       = 0.8;  // thin rim around the deck
boss_d      = 8;    // corner screw posts
screw_pilot = 2.6;  // hole an M3 screw cuts its own thread into
screw_clear = 3.4;  // hole an M3 screw passes through
tray_t      = 2.5;  // tray thickness
deck_t      = 2.5;  // deck thickness
deck_hole   = 80;   // big hole in the deck: air + strip wires
ring_t      = 2;    // thickness of the locating rings
core_ring_h = 4;    // ring that the core slips over
diff_rim_h  = 5;    // rim that the diffuser sits inside
cap_t       = 1.7;  // cap plate thickness

air_w       = 24;   // width of each side air inlet
air_h       = 4;    // straight part; the pointed roof adds air_w/2
air_y       = 30;   // inlets sit at +/- this distance from the middle

// ---------- 7. FRONT PANEL -------------------------------------------
panel_w     = 124;  // panel width
panel_ovl   = 5;    // how much the panel overlaps behind the front wall
panel_t     = 2.4;  // panel thickness
sill_h      = 8;    // height of the wall strip under the front opening

// LCD 1602 + I2C backpack - standard sizes, CHECK on the printed panel
lcd_pcb     = [80, 36];      // circuit board size
lcd_holes   = [75, 31];      // distance between mounting-hole centres
lcd_hole_d  = 3.2;           // mounting hole diameter
lcd_bezel   = [71, 24];      // the black window frame around the screen
lcd_bezel_off = [0, 0];      // frame offset from the board centre
lcd_bezel_h = 7.0;  // how far the frame stands above the board
lcd_pop     = 1.0;  // how far the screen sticks out of the panel
lcd_win_fit = 0.3;  // gap around the frame
lcd_depth   = 22;   // front of screen to back of backpack
lcd_plug_side = 1;  // jumper plugs leave the backpack on the LEFT (-1)
                    // or RIGHT (+1) end; the IR goes on the other side
lcd_plug_room = 20; // free space kept on the plug side
lcd_shift   = 10;   // LCD moved this far toward the plug side

// IR receiver module - from photos + ruler, CHECK with the "ir_test" print.
// The module sits FLAT behind the panel, receiver side facing the room,
// pins pointing UP. Push it straight in from behind: the receiver goes
// into the window and two springy tabs snap over the board's back.
ir_board    = [15, 18];  // board [width, length along the pins]
ir_board_t  = 1.6;  // board thickness
ir_stick    = 8;    // how far the receiver sticks out from the board's face
                    // (measured: about 8 mm)
ir_recess   = 0.5;  // receiver tip stays this far behind the panel's front
ir_lens     = [-2, 7];   // receiver centre, looking at the receiver side with
                         // the pins DOWN: [left (-) / right (+) of the board's
                         // middle, distance from the TOP edge (no pins)]
ir_win      = [12, 12];  // OPEN window [w, h]. It is centred on the board and
                         // lined up with the middle of the LCD window; big
                         // enough for the tilted receiver
ir_win_r    = 2.5;  // window corner radius
ir_tab      = 8;    // width of each snap tab
ir_tab_t    = 1.2;  // tab thickness (thinner = softer snap)
ir_hook     = 0.7;  // how far each tab's hook reaches over the board
ir_clr      = 0.4;  // room around the board in the pocket
ir_grip     = 0.8;  // how far the pocket's rails reach over the board edges

// ---------- 8. TRAY + CLIPS ------------------------------------------
board_lift  = below_board + 2;  // gap under the board
grid_pitch  = 15;   // distance between slots in the tray
grid_x      = [-45, 45];   // slot area, left-right
grid_y      = [-30, 45];   // slot area, front-back
tongue_w    = 4;    // clip tongue size (goes into a tray slot)
clip_len    = 8;    // clip width along the board edge
front_clip_x = 30;  // the 2 front clips sit at +/- this
fence_t     = 1.6;  // thickness of the springy finger that holds the board
slit_w      = 1.0;  // slit that lets the finger bend away from the ledge
ledge_w     = 3.0;  // how far the ledge reaches under the board
lip_len     = 1.3;  // how far the hook reaches over the board's top
lip_gap     = 0.15; // play between the board's top and the hook
loop_clip_from_front = 12;  // loop-side clip: this far from the front corner

// =====================================================================
//  Calculated values - no need to edit below this line
// =====================================================================
pitch    = strip_w + strip_clear + ridge_w;            // rise per turn
turns    = ceil(strip_len / (PI * (core_od + 1)));     // turns needed
core_h   = (turns + 1) * pitch + 2 * core_margin;
core_id  = core_od - 2 * core_wall;
diff_id  = core_od + 2 * diff_gap;
diff_od  = diff_id + 2 * diff_wall;
rim_od   = diff_od + 2 * fit + 2 * ring_t;
inner_w  = base_w - 2 * wall;
board_top = board_lift + board_pcb_t;                  // above tray top
shell_h  = ceil(board_top + above_board + top_clear + deck_t);
board_pos = [0, inner_w/2 - board_rear_gap - board_size[1]/2];
usb_x    = board_pos[0] + usb_corner * (board_size[0]/2 - usb_from_corner);
open_w   = panel_w - 2 * panel_ovl;
panel_h  = shell_h - deck_t - 0.4;
lcd_cx   = lcd_plug_side * lcd_shift;
lcd_cy   = panel_h / 2;
lcd_post = lcd_bezel_h - lcd_pop - panel_t;            // standoff height
ir_in    = ir_board + [2 * ir_clr, 2 * ir_clr];        // pocket inside
ir_wt    = 1.2;                                        // pocket wall
ir_stand = max(1, ir_stick - panel_t - ir_recess);     // board-to-panel gap
ir_depth = ir_stand + ir_board_t + 0.3 + 1.2;          // pocket depth
ir_cx    = lcd_cx - lcd_plug_side * (lcd_pcb[0]/2 + 4 + ir_in[0]/2 + ir_tab_t);
ir_win_cy = lcd_cy + lcd_bezel_off[1];                 // same height as LCD
// pins point UP in the lamp, so the receiver end of the board is at the
// bottom; place the pocket so the receiver lands in the window's middle
ir_cy    = ir_win_cy + ir_in[1]/2 - ir_lens[1];
ir_lens_xy = [ir_cx - ir_lens[0], ir_win_cy];
boss_c   = base_w / 2 - base_r + (base_r - wall - boss_d / 2 + 0.6) / sqrt(2);
boss_pos = [for (sx = [-1, 1], sy = [-1, 1]) [sx * boss_c, sy * boss_c]];

echo(str("Strip: ", turns, " turns, rise per turn ", pitch, " mm"));
echo(str("Core and diffuser height: ", core_h, " mm"));
echo(str("Base height: ", tray_t + shell_h, " mm.  Total lamp height: ",
         tray_t + shell_h + core_h + cap_t, " mm"));
echo(str("Space above tallest part: ", shell_h - deck_t - board_top - above_board, " mm"));
echo(str("USB / rear slot centre: x = ", usb_x, " mm"));
assert(panel_w/2 + fit + 3 < boss_c - boss_d/2 - 0.5, "panel too wide for the corner posts");
assert(abs(usb_x) + usb_slot_w/2 < inner_w/2 - base_r, "rear slot runs into a corner");

// ---------- helpers ---------------------------------------------------
module rsq(w, r) { offset(r) square(w - 2 * r, center = true); }
module ring(od, t, h) {
    difference() {
        cylinder(d = od, h = h);
        translate([0, 0, -eps]) cylinder(d = od - 2 * t, h = h + 2 * eps);
    }
}
// opening with a pointed roof: prints without support
module tent(w, h) { polygon([[-w/2, -eps], [w/2, -eps], [w/2, h], [0, h + w/2], [-w/2, h]]); }
module arc_slot(r, w, a0, a1, n = 16) {
    polygon(concat(
        [for (i = [0:n]) (r + w/2) * [cos(a0 + (a1 - a0) * i / n), sin(a0 + (a1 - a0) * i / n)]],
        [for (i = [n:-1:0]) (r - w/2) * [cos(a0 + (a1 - a0) * i / n), sin(a0 + (a1 - a0) * i / n)]]));
}

// =====================================================================
//  SHELL - the walls of the base. Prints upright, no supports.
// =====================================================================
module shell() {
    yf = -base_w / 2 + wall;                 // inside face of front wall
    difference() {
        union() {
            linear_extrude(shell_h) difference() {
                rsq(base_w, base_r);
                offset(-wall) rsq(base_w, base_r);
            }
            // corner posts: tray screws in from below, deck from above
            for (p = boss_pos) translate(p) cylinder(d = boss_d, h = shell_h - deck_t);
            // two L-shaped guides: the front panel slides down between
            // them and the front wall
            for (sx = [-1, 1]) scale([sx, 1, 1]) {
                translate([panel_w/2 + fit, yf - eps, 0])
                    cube([3, panel_t + fit + 2, shell_h - deck_t]);
                translate([panel_w/2 - 3, yf + panel_t + fit, 0])
                    cube([3 + fit + 3, 2, shell_h - deck_t]);
            }
        }
        // step at the top that the deck drops into
        translate([0, 0, shell_h - deck_t]) linear_extrude(deck_t + eps)
            offset(-lip_t) rsq(base_w, base_r);
        // opening for the front panel (open to the top)
        translate([-open_w/2, -base_w/2 - 1, sill_h]) cube([open_w, wall + 2, shell_h]);
        // screw pilot holes, both ends of each post
        for (p = boss_pos) translate(p) {
            translate([0, 0, -eps]) cylinder(d = screw_pilot, h = 12);
            translate([0, 0, shell_h - deck_t - 12]) cylinder(d = screw_pilot, h = 12 + eps);
        }
        // air inlets, left and right
        for (sx = [-1, 1], sy = [-1, 1])
            translate([sx * (base_w/2 - wall/2), sy * air_y, 0])
                rotate([90, 0, 90]) linear_extrude(wall + 2, center = true) tent(air_w, air_h);
        // rear slot, lined up with the Nano's USB: the 12 V cable leaves
        // at the bottom, a USB cable can plug in higher up
        translate([usb_x, base_w/2 - wall/2, 0])
            rotate([90, 0, 0]) linear_extrude(wall + 2, center = true)
                tent(usb_slot_w, board_top + usb_slot_top);
    }
}

// =====================================================================
//  TRAY - bottom plate. The shell stands on it. The grid of plus-shaped
//  slots takes the clips, so boards can move without reprinting.
// =====================================================================
module plus_slot() {
    a = tongue_w + 2 * slot_fit;
    b = clip_len + 2 * slot_fit;
    square([a, b], center = true);
    square([b, a], center = true);
}
// small bridge to zip-tie the 12 V cable to, so a tug on the cable
// pulls on the tray and not on the screw terminals
module tie_anchor() {
    difference() {
        translate([-6, -3, 0]) cube([12, 6, 6]);
        translate([-3, -4, -eps]) cube([6, 8, 3.5]);
    }
}
module tray() {
    lx = inner_w / 2 - fit;                  // locators hug the walls
    difference() {
        union() {
            linear_extrude(tray_t) rsq(base_w, base_r);
            // low blocks that keep the shell centred on the tray
            for (sx = [-1, 1]) translate([sx * (lx - 1), 0, tray_t + 1.5]) cube([2, 14, 3], center = true);
            for (sx = [-1, 1]) translate([sx * 40, lx - 1, tray_t + 1.5]) cube([14, 2, 3], center = true);
            translate([usb_x - usb_corner * 14, inner_w/2 - 9, tray_t - eps]) tie_anchor();
        }
        translate([0, 0, -eps]) linear_extrude(tray_t + 2 * eps)
            for (x = [grid_x[0]:grid_pitch:grid_x[1]], y = [grid_y[0]:grid_pitch:grid_y[1]])
                translate([x, y]) plus_slot();
        for (p = boss_pos) translate(p) {
            translate([0, 0, -eps]) cylinder(d = screw_clear, h = tray_t + 1);
            translate([0, 0, -eps]) cylinder(d1 = 6.6, d2 = screw_clear, h = 1.7);
        }
    }
}

// =====================================================================
//  CLIPS - hold the perfboard by its edges: 2 on the front edge, 1 on
//  each side. None on the rear edge (USB + wires) and none in the
//  middle of the loop edge. Each clip's tongue plugs into a tray slot;
//  the file shapes each clip so its tongue lands on a slot.
// =====================================================================
function nearest(v) = round(v / grid_pitch) * grid_pitch;
// grid line at or just outside an edge (tongue never far under the board)
function out_pos(e) = ceil((e - 1) / grid_pitch) * grid_pitch;   // + edge
function out_neg(e) = floor((e + 1) / grid_pitch) * grid_pitch;  // - edge

// d = how far the tongue sits inward from the board edge.
// The finger (fence) is a spring: a slit separates it from the ledge,
// so it can bend outward. Press the board down onto the sloped top of the
// hook, the finger bends out, and the hook snaps over the board's edge.
module clip_profile(d) {
    top  = board_lift + board_pcb_t + lip_gap;     // underside of the hook
    ul   = -(slit_w + ledge_w);                    // inner end of the ledge
    u0   = min(ul, -d - tongue_w/2 - 1);
    u1   = max(fence_t, -d + tongue_w/2 + 1);
    translate([-d - tongue_w/2, -tray_t]) square([tongue_w, tray_t + eps]);  // tongue
    translate([u0, 0]) square([u1 - u0, 3]);                               // foot
    translate([ul, 0]) square([ledge_w, board_lift]);                      // ledge
    square([fence_t, top + 0.6 + lip_len]);                                // finger
    polygon([[eps, top], [-lip_len, top], [-lip_len, top + 0.6],           // hook with
             [eps, top + 0.6 + lip_len]]);                                 // sloped top
}
module clip(d) { linear_extrude(clip_len) clip_profile(d); }

exr = board_pos[0] + board_size[0] / 2 + 0.3;   // right edge (+ gap)
exl = board_pos[0] - board_size[0] / 2 - 0.3;   // left edge
eyf = board_pos[1] - board_size[1] / 2 - 0.3;   // front edge
d_right = exr - out_pos(exr);
d_left  = out_neg(exl) - exl;
d_front = out_neg(eyf) - eyf;
y_loop  = nearest(eyf + loop_clip_from_front);  // loop side: near the front
y_other = nearest(board_pos[1]);                // other side: middle
y_right = loop_side > 0 ? y_loop : y_other;
y_left  = loop_side > 0 ? y_other : y_loop;

module clips_plate() {       // all four clips laid flat for printing
    for (i = [0:1]) translate([i * 22, 0, 0]) clip(d_front);
    translate([0, 24, 0]) clip(d_left);
    translate([22, 24, 0]) clip(d_right);
}
module clips_placed() {      // clips as they sit on the tray (pictures)
    translate([exr, y_right, tray_t]) rotate([90, 0, 0]) translate([0, 0, -clip_len/2]) clip(d_right);
    translate([exl, y_left, tray_t]) scale([-1, 1, 1]) rotate([90, 0, 0]) translate([0, 0, -clip_len/2]) clip(d_left);
    for (sx = [-1, 1])
        translate([sx * front_clip_x, eyf, tray_t]) scale([1, -1, 1])
            rotate([90, 0, 90]) translate([0, 0, -clip_len/2]) clip(d_front);
}

// FIT TEST: one clip + a strip of tray with three slots of different fit
// (1 dot = 0.05, 2 dots = 0.10, 3 dots = 0.15). Use the slot that holds
// the tongue firmly without forcing, and set slot_fit to its number.
module plus_slot_fit(f) {
    a = tongue_w + 2 * f;
    b = clip_len + 2 * f;
    square([a, b], center = true);
    square([b, a], center = true);
}
module fit_test() {
    clip(d_front);
    translate([26, -10, 0]) difference() {
        cube([66, 22, tray_t]);
        for (i = [0:2]) {
            translate([11 + i * 22, 9, -eps]) linear_extrude(tray_t + 2 * eps)
                plus_slot_fit(0.05 * (i + 1));
            for (k = [0:i]) translate([11 + i * 22 - i * 1.5 + k * 3, 19, tray_t - 0.6])
                cylinder(d = 1.6, h = 1, $fn = 16);
        }
    }
}

// =====================================================================
//  FRONT PANEL - prints lying flat, front face on the bed.
//  X = left/right (as seen from the front), Y = up,
//  Z = from the front face inwards.
// =====================================================================
module panel() {
    bw = lcd_bezel + [2 * lcd_win_fit, 2 * lcd_win_fit];
    difference() {
        union() {
            translate([-panel_w/2, 0, 0]) cube([panel_w, panel_h, panel_t]);
            // four posts with pegs: the LCD board pushes onto them
            for (sx = [-1, 1], sy = [-1, 1])
                translate([lcd_cx + sx * lcd_holes[0]/2, lcd_cy + sy * lcd_holes[1]/2, panel_t - eps]) {
                    cylinder(d = 5.5, h = lcd_post);
                    cylinder(d = lcd_hole_d - 0.3, h = lcd_post + 3);
                }
            ir_holder();
        }
        // window: the LCD frame pokes through
        translate([lcd_cx + lcd_bezel_off[0] - bw[0]/2, lcd_cy + lcd_bezel_off[1] - bw[1]/2, -1])
            cube([bw[0], bw[1], panel_t + 2]);
        ir_window();
    }
}

// IR HOLDER: four small corner blocks hold the board away from the panel
// (room for the 8 mm receiver), a low wall underneath sets its height,
// and two springy tabs with sloped hooks snap over the board's back edges.
// Push the board straight in; to remove it, spread the two tabs.
module ir_holder() {
    hx   = ir_in[0] / 2;
    hy   = ir_in[1] / 2;
    rail = ir_clr + ir_grip;                          // blocks reach over the edge
    zb   = ir_stand + ir_board_t + 0.15;              // underside of the hooks
    hk   = ir_clr + ir_hook;
    zt   = zb + 0.3 + hk * 1.2;                       // top of the tabs
    translate([ir_cx, ir_cy, panel_t - eps]) {
        translate([-hx - ir_tab_t, -hy - ir_wt, 0]) cube([ir_in[0] + 2 * ir_tab_t, ir_wt + eps, zb]);
        for (sx = [-1, 1]) scale([sx, 1, 1]) {
            for (y0 = [-hy, hy - 3]) translate([hx - rail, y0, 0]) cube([rail + eps, 3, ir_stand]);
            rotate([90, 0, 0]) linear_extrude(ir_tab, center = true) {
                translate([hx, 0]) square([ir_tab_t, zt]);
                polygon([[hx + eps, zb], [hx - hk, zb], [hx - hk, zb + 0.3], [hx + eps, zt]]);
            }
        }
    }
}
// OPEN window over the receiver (infrared cannot pass through PLA)
module ir_window() {
    translate([ir_cx, ir_win_cy, -eps]) linear_extrude(panel_t + 2 * eps)
        offset(ir_win_r) square(ir_win - [2 * ir_win_r, 2 * ir_win_r], center = true);
}
// IR TEST: just the pocket and window on a small square (about 10 min)
module ir_test() {
    translate([-ir_cx, -ir_cy, 0]) difference() {
        union() {
            translate([ir_cx - 16, ir_cy - 17, 0]) cube([32, 32, panel_t]);
            ir_holder();
        }
        ir_window();
    }
}

// =====================================================================
//  DECK - top plate of the base. Prints flat, rings facing up.
// =====================================================================
module deck() {
    difference() {
        union() {
            linear_extrude(deck_t) offset(-(lip_t + fit)) rsq(base_w, base_r);
            translate([0, 0, deck_t - eps]) ring(core_id - 2 * fit, ring_t, core_ring_h);
            translate([0, 0, deck_t - eps]) ring(rim_od, ring_t, diff_rim_h);
        }
        translate([0, 0, -1]) cylinder(d = deck_hole, h = deck_t + 2);
        // gap in the inner ring, lined up with the core's wire slot
        rotate(wire_angle) translate([core_id/2 - 6, -deck_gap_w/2, deck_t])
            cube([8, deck_gap_w, core_ring_h + 1]);
        for (p = boss_pos) translate(p) {
            translate([0, 0, -1]) cylinder(d = screw_clear, h = deck_t + 2);
            translate([0, 0, deck_t - 1.7 + eps]) cylinder(d1 = screw_clear, d2 = 6.6, h = 1.7);
        }
    }
}

// =====================================================================
//  CORE - the strip winds around it, guided by a spiral ridge.
//  Hollow, so warm air can rise through it like a chimney.
// =====================================================================
module ridge_profile() {
    a_tot = 360 * ridge_w / pitch;           // ridge height as an angle
    a_r   = 360 * ridge_h / pitch;           // 45-degree slopes
    r0 = core_od / 2 - 0.4;
    r1 = core_od / 2 + ridge_h;
    n  = 12;
    function rr(a) = a < a_r ? r0 + (r1 - r0) * a / a_r
                   : a > a_tot - a_r ? r0 + (r1 - r0) * (a_tot - a) / a_r : r1;
    polygon(concat(
        [for (i = [0:n]) rr(a_tot * i / n) * [cos(a_tot * i / n), sin(a_tot * i / n)]],
        [for (i = [n:-1:0]) (r0 - 0.3) * [cos(a_tot * i / n), sin(a_tot * i / n)]]));
}
module core() {
    hr = (turns + 1) * pitch;
    difference() {
        union() {
            ring(core_od, core_wall, core_h);
            translate([0, 0, core_margin])
                linear_extrude(height = hr, twist = -360 * hr / pitch, slices = (turns + 1) * 40, convexity = 10)
                    ridge_profile();
        }
        // slot at the bottom: the strip's wires go inside, then down
        rotate(wire_angle) translate([core_od/2 - core_wall - 2, -wire_slot[0]/2, -eps])
            cube([core_wall + ridge_h + 4, wire_slot[0], wire_slot[1]]);
    }
}

// =====================================================================
//  DIFFUSER - exported as a SOLID cylinder on purpose: vase mode
//  ("Spiralize Outer Contour") prints only its outer skin, one line
//  thick. Set Bottom Layers = 0 so it comes out as an open tube.
// =====================================================================
module diffuser() { ring(diff_od, diff_wall, core_h); }   // for pictures
module diffuser_print() { cylinder(d = diff_od, h = core_h); }

// =====================================================================
//  CAP - prints flat side down (as shown), then flips onto the lamp.
// =====================================================================
module cap() {
    difference() {
        union() {
            cylinder(d = rim_od, h = cap_t);
            translate([0, 0, cap_t - eps]) ring(core_id - 2 * fit, ring_t, core_ring_h);
            translate([0, 0, cap_t - eps]) ring(rim_od, ring_t, diff_rim_h);
        }
        translate([0, 0, -1]) linear_extrude(cap_t + 2)
            for (r = [10, 22, 34], k = [0:5]) rotate(k * 60 + r) arc_slot(r, 6, 0, 44);
    }
}

// =====================================================================
//  PICTURES (with see-through stand-ins for the electronics)
// =====================================================================
module electronics_dummy() {
    // perfboard + wire loop
    color([0.1, 0.4, 0.2]) translate([board_pos[0], board_pos[1], tray_t + board_lift])
        linear_extrude(board_pcb_t) square(board_size, center = true);
    color([0.8, 0.1, 0.1]) translate([board_pos[0] + loop_side * (board_size[0]/2 + loop_bulge/2), board_pos[1], tray_t + board_lift + 1])
        cube([loop_bulge, 20, 2], center = true);
    // space taken above and below the board
    color([1, 0.4, 0.2, 0.18]) translate([board_pos[0], board_pos[1], tray_t + board_top])
        linear_extrude(above_board) square(board_size - [4, 4], center = true);
    color([1, 0.4, 0.2, 0.18]) translate([board_pos[0], board_pos[1], tray_t + board_lift - below_board])
        linear_extrude(below_board) square(board_size - [8, 8], center = true);
    // USB plug + cable plug
    color([0.7, 0.7, 0.75]) translate([usb_x - 4.5, board_pos[1] + board_size[1]/2, tray_t + board_top + 10])
        cube([9, usb_reach, 3.5]);
    color([0.15, 0.15, 0.15]) translate([usb_x - 6.25, board_pos[1] + board_size[1]/2 + usb_reach - 6.5, tray_t + board_top + 8.5])
        cube([12.5, 22, 6.5]);
}
// LCD + backpack + plug room, and IR module (in panel coordinates)
module panel_dummy() {
    {
        color([0.1, 0.3, 0.6, 0.6]) translate([lcd_cx - lcd_pcb[0]/2, lcd_cy - lcd_pcb[1]/2, panel_t + lcd_post])
            cube([lcd_pcb[0], lcd_pcb[1], lcd_depth - lcd_pop - panel_t - lcd_post]);
        color([1, 0.4, 0.2, 0.25]) translate([lcd_cx + lcd_plug_side * (lcd_pcb[0]/2 + lcd_plug_room/2) - lcd_plug_room/2, lcd_cy - 6, panel_t + lcd_post + 8])
            cube([lcd_plug_room, 12, 10]);
        color([0.2, 0.5, 0.2, 0.8]) translate([ir_cx - ir_board[0]/2, ir_cy - ir_in[1]/2, panel_t + ir_stand])
            cube([ir_board[0], ir_board[1], ir_board_t]);
        color([0.8, 0.8, 0.85]) translate([ir_lens_xy[0] - 3, ir_lens_xy[1] - 3, panel_t - ir_stick + ir_stand + ir_recess])
            cube([6, 6, ir_stick - ir_recess - panel_t + panel_t]);
        color([0.1, 0.1, 0.1]) translate([ir_cx - 3.8, ir_cy + ir_in[1]/2 - ir_clr, panel_t + ir_stand - 3])
            cube([7.6, 16, 2.6]);
    }
}

module assembly(gap = 0, dummy = true, show_top = true) {
    z_shell = tray_t + gap;
    z_deck  = z_shell + shell_h - deck_t + gap;
    z_core  = z_deck + deck_t + gap;
    color([0.16, 0.16, 0.17]) tray();
    color([0.16, 0.16, 0.17]) translate([0, 0, gap * 0.4]) clips_placed();
    if (dummy) translate([0, 0, gap * 0.4]) electronics_dummy();
    color([0.2, 0.2, 0.22]) translate([0, 0, z_shell]) shell();
    translate([0, -base_w/2 + wall - gap * 1.2, z_shell + 0.2]) rotate([90, 0, 0]) mirror([0, 0, 1]) {
        color([0.3, 0.3, 0.33]) panel();
        if (dummy) panel_dummy();
    }
    if (show_top) {
        color([0.2, 0.2, 0.22]) translate([0, 0, z_deck]) deck();
        color([0.95, 0.94, 0.9]) translate([0, 0, z_core]) core();
        color([1, 1, 1, 0.3]) translate([0, 0, z_core + gap * 0.5]) diffuser();
        color([0.2, 0.2, 0.22]) translate([0, 0, z_core + core_h + cap_t + gap * 1.5]) mirror([0, 0, 1]) cap();
    }
}

if (part == "fit_test") fit_test();
if (part == "ir_test")  ir_test();
if (part == "panel")    panel();
if (part == "clips")    clips_plate();
if (part == "tray")     tray();
if (part == "shell")    shell();
if (part == "deck")     deck();
if (part == "core")     core();
if (part == "diffuser") diffuser_print();
if (part == "cap")      cap();
if (part == "assembly") assembly(0, false);
if (part == "exploded") assembly(35, true);
if (part == "inside")   assembly(0, true, false);   // base with the top removed
