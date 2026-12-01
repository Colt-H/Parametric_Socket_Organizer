// user variables
socket_diameter = 13; // measured diameter of the sockets
socket_clearance = 1.5; // added to diameter
number_of_sockets = 5;
overall_height = 10; // overall height of the organizer
spacing_offset = 0; // use this for sockets that are wider than the base of the socket
drive_size = .245;
glue_together = 1; // removes the rounded edge from one end to be able to glue to another one

// constants
floor_depth = 2;
socket_nub = drive_size * 25.4; // convert from standard to metric

// calculated variables
overall_width = socket_diameter + 6;
socket_node_len = socket_diameter + spacing_offset + 2;
socket_hole_radius = (socket_diameter + socket_clearance) / 2;
socket_hole_depth = overall_height - floor_depth;

// parameter verification
assert(socket_diameter > socket_nub, "Socket diameter is too small for drive size.");
assert(socket_node_len * number_of_sockets <= 225, "Organizer longer than standard build plate.");
assert((socket_node_len / 2) + (socket_node_len) > (socket_diameter + socket_clearance), "Socket spacing smaller than sockets, increase spacing offset.");
assert((socket_hole_radius * 2) >= socket_diameter, "Socket hole too small, increase socket clearance.");
assert(socket_hole_depth > 0, "Socket hole invalid, increase overall height.");
assert(drive_size < 1, "Socket drive size should be entered in SAE units.");

$fs = 0.15;

module createbody(length = 50, width = 10, height = 5, radius = 2, one_end = 0) {
	hull() {
    	translate([radius, radius, 0])
    	cylinder(h = height, r = radius);
    	translate([radius, (width - radius), 0])
    	cylinder(h = height, r = radius);
    	if (one_end == 0){
    	    translate([length - radius, radius, 0])
    	    cylinder(h = height, r = radius);
    	    translate([length - radius, (width - radius), 0])
    	    cylinder(h = height, r = radius);
    	}
	}

	if (one_end == 1) {
	    translate([radius,0,0])
	    cube([length - radius, width, height]);
	}
}

// create overall holder
difference() {
    createbody(length = socket_node_len * number_of_sockets, width = overall_width, height = overall_height, radius = 3, one_end = glue_together);
    for (i = [0:1:number_of_sockets - 1]) {
        // create holes
        translate(v = [((socket_node_len / 2) + (socket_node_len * i)), (overall_width / 2), floor_depth])  
            cylinder(h = socket_hole_depth + 1, r = socket_hole_radius);
    }
}

for (i = [0:1:number_of_sockets - 1]) {
    // add nubs
    translate(v = [((socket_node_len * i) + (socket_node_len / 2)), (overall_width / 2), (floor_depth + (socket_hole_depth / 2) - 2)])
        cube([socket_nub, socket_nub, socket_hole_depth], center = true);
    translate(v = [((socket_node_len * i) + (socket_node_len / 2)), (overall_width / 2), (floor_depth + (socket_hole_depth) - 2.001)])
        rotate([0, 0, 45])
        cylinder(h = 2, r1 = socket_nub - (socket_nub / 3), r2 = socket_nub / 3.5, $fn = 4);
}