// user variables
user_socket_diameters = [10, 15, 17, 19, 21, 23]; // measured diameter of the sockets
user_drive_sizes = [.250, .250, .375, .375, .375, .500]; // drive size of individual sockets, one value makes them all the same
socket_clearance = 1.5; // added to diameter
overall_height = 10; // overall height of the organizer
spacing_offset = 0; // use this for sockets that are wider than the base of the socket
glue_together = 0; // removes the rounded edge from one end to be able to glue to another one

// constants
floor_depth = 2;

// create node lengths
socket_node_lens = [ for (i = [0 : 1 : len(user_socket_diameters) - 1])
  user_socket_diameters[i] + spacing_offset + 2
];

// create socket radii
socket_hole_radii = [ for (i = [0 : 1 : len(user_socket_diameters) - 1])
  (user_socket_diameters[i] + socket_clearance) / 2
];

// convert drive sizes
socket_nubs = len(user_drive_sizes) != 1 ? 
	[ for (i = [0 : 1 : len(user_drive_sizes) - 1])
  		(user_drive_sizes[i] * 25.4)
	]
	:
	[ for (i = [0 : 1 : len(socket_node_lens) - 1])
  		(user_drive_sizes[0] * 25.4)
	];

// create body function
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

// sum all node lengths
function add2(v) = [for(p=v) 1]*v;

// sum n values of node lengths
function sum_first(v, n) =
    n <= 0 ? 0 : v[n-1] + sum_first(v, n-1);

// find max value
function index_max(l) = search(max(l), l)[0];

overall_len = add2(socket_node_lens);
echo(overall_len);
overall_width = user_socket_diameters[index_max(user_socket_diameters)] + 6;
socket_hole_depth = overall_height - floor_depth;

$fs = 0.15;

// create overall holder
difference() {
    createbody(length = overall_len, width = overall_width, height = overall_height, radius = 3, one_end = glue_together);
    for (i = [0:len(socket_node_lens) - 1]) {
        // create holes
        translate(v = [((socket_node_lens[i] / 2) + sum_first(socket_node_lens, i)), (overall_width / 2), floor_depth])  
            cylinder(h = socket_hole_depth + 1, r = socket_hole_radii[i]);
    }
}

for (i = [0:len(socket_node_lens) - 1]) {
    // add nubs
    translate(v = [((socket_node_lens[i] / 2) + sum_first(socket_node_lens, i)), (overall_width / 2), (floor_depth + (socket_hole_depth / 2) - 2)])
        cube([socket_nubs[i], socket_nubs[i], socket_hole_depth], center = true);
    translate(v = [((socket_node_lens[i] / 2) + sum_first(socket_node_lens, i)), (overall_width / 2), (floor_depth + (socket_hole_depth) - 2.001)])
        rotate([0, 0, 45])
        cylinder(h = 2, r1 = socket_nubs[i] - (socket_nubs[i] / 3), r2 = socket_nubs[i] / 3.5, $fn = 4);
}