// Cover for a wall socket with two antenna sockets and one network socket.
// A 4 x 2 mm magnet on the back holds it to the socket's steel screw.
// Two loose guides in the antenna sockets keep it straight.
//
// Needs BOSL2: https://github.com/BelfrySCAD/BOSL2
// Drawn as it prints: front face down, no supports, 3 walls, 25 % infill, PLA.
// All sizes are in mm. "Above the middle" means as the socket hangs on the wall.

include <BOSL2/std.scad>

/* [Output] */
part = "cover"; // [cover:Full cover, fit_test:Small fit test, both:Both side by side]

/* [Recess, measured at its floor] */
// Estimated from photos, to about half a millimeter
recess_width  = 59.5; // [45:0.1:75]
recess_height = 59.5; // [45:0.1:75]

/* [Plate] */
plate_thickness = 4.2;    // [4.2:0.1:6]
// Gap to the recess on each side
plate_gap       = 0.75; // [0.3:0.05:2]

/* [Antenna socket guides] */
// Distance between the two antenna sockets, center to center
socket_spacing = 19.2; // [16:0.1:22]
// Antenna sockets above the middle
socket_up      = 13.6; // [5:0.1:20]
// Socket with a hole in its middle
left_guide_d   = 9.2;  // [8.5:0.05:9.6]
// Socket with a pin in its middle
right_guide_d  = 7.9;  // [7:0.05:8.6]
guide_length   = 4.5;  // [2:0.1:7]

/* [Magnet] */
// Screw above the middle
screw_up     = 4.9; // [0:0.1:9]
// Pocket diameter: magnet plus clearance
pocket_d     = 4.4; // [3.9:0.05:4.5]
// Deeper than the magnet, so the screw can push it to the right depth
pocket_depth = 3.2; // [2:0.1:4]

/* [Hidden] */
$fn = 96;
eps = 0.01;

// Plate shape
plate_flare   = 2.4; // how much wider the front is than the back
front_chamfer = 0.6; // also hides the spread of the first layer
front_corner  = 1.5;
back_corner   = 1;

// Guide shape
guide_wall     = 1.4;
guide_collar   = 0.6; // wider root, for strength
guide_tip_in   = 0.6; // pointed way in
guide_tip_long = 0.8;

// Fingernail notch in the bottom edge
nail_width     = 16;
nail_slot_deep = 1.8; // how far it cuts into the front edge, from the back edge's line
nail_hook_deep = 5;   // pocket behind the front, for the nail to pull on
nail_lip       = 1.4; // front thickness left over that pocket

// Derived sizes
back_size  = [recess_width, recess_height] - 2 * plate_gap * [1, 1];
front_size = back_size + plate_flare * [1, 1];
bottom_y   = back_size.y / 2; // the wall's "down" is +Y here

assert(plate_thickness - pocket_depth >= 1,
       "The magnet pocket leaves less than 1 mm of front. Use a thicker plate or a shallower pocket.");

// Turns a place on the wall (right, up) into one on the print bed.
function on_wall(right, up) = [right, -up];


// ---------- Parts ----------

module plate() {
    flare_at_chamfer = plate_flare * front_chamfer / plate_thickness;
    skin([
        rect(front_size - 2 * front_chamfer * [1, 1], rounding = front_corner - front_chamfer, $fn = 64),
        rect(front_size - flare_at_chamfer * [1, 1],  rounding = front_corner, $fn = 64),
        rect(back_size,                               rounding = back_corner,  $fn = 64)
    ], z = [0, front_chamfer, plate_thickness], slices = 0);
}

// A short, stiff tube that stands on the back of the plate.
module guide(d) {
    r = d / 2;
    up(plate_thickness)
        rotate_extrude()
            polygon([
                [r - guide_wall,   -1],
                [r + guide_collar, -1],
                [r + guide_collar, 0],
                [r,                guide_collar],
                [r,                guide_length - guide_tip_long],
                [r - guide_tip_in, guide_length],
                [r - guide_wall,   guide_length]
            ]);
}

module guides() {
    move(on_wall(-socket_spacing / 2, socket_up)) guide(left_guide_d);
    move(on_wall( socket_spacing / 2, socket_up)) guide(right_guide_d);
}

module magnet_pocket() {
    move(on_wall(0, screw_up))
        up(plate_thickness - pocket_depth)
            cyl(d = pocket_d, h = pocket_depth + eps, anchor = BOTTOM);
}

module nail_notch() {
    past_edge = plate_flare; // far enough to clear the flared front

    // Slot through the front edge
    translate([0, bottom_y - nail_slot_deep, -eps])
        cuboid([nail_width, nail_slot_deep + past_edge, plate_thickness + 2 * eps],
               rounding = 1, edges = [FRONT + LEFT, FRONT + RIGHT], anchor = BOTTOM + FRONT);

    // Pocket behind the front
    translate([0, bottom_y - nail_hook_deep, nail_lip])
        cuboid([nail_width, nail_hook_deep + past_edge, plate_thickness],
               rounding = 1, edges = [FRONT + LEFT, FRONT + RIGHT], anchor = BOTTOM + FRONT);
}

module cover() {
    difference() {
        union() {
            plate();
            guides();
        }
        magnet_pocket();
        nail_notch();
    }
}

// Just the guides and the magnet pocket, to check the fit in a few minutes.
module fit_test() {
    tall = plate_thickness + guide_length + 1;
    intersection() {
        difference() {
            union() {
                plate();
                guides();
            }
            magnet_pocket();
        }
        down(eps) linear_extrude(tall) {
            move(on_wall(0, socket_up))
                rect([socket_spacing + 14, 13], rounding = 2);
            move(on_wall(0, screw_up + 2.5))
                rect([12, 14], rounding = 2);
        }
    }
}


// ---------- Output ----------

if (part == "cover") {
    cover();
} else if (part == "fit_test") {
    fit_test();
} else {
    cover();
    right(front_size.x / 2 + socket_spacing / 2 + 15) fit_test();
}
