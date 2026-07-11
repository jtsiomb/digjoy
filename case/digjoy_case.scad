bevel = 10;
thick = 3;

num_bn = 4;

jsplate_w = 95;
jsplate_h = 53.5;

// diameter of the center hole for the joystick rod
jsrod_xoffs = thick + bevel + jsplate_w / 2;
jsrod_d = 16;

// mounting slots at the 4 corners of the joystick plate
mntslot_xgap = 2.2;
mntslot_ygap = 3.7;
mntslot_w = 7.6;
mntslot_h = 5.3;
mntslot_slot = mntslot_w - mntslot_h;
mntslot_xoffs = mntslot_xgap + mntslot_h / 2 + mntslot_slot / 2;
mntslot_yoffs = mntslot_ygap + mntslot_h / 2;

// mounting/registration holes left/right of the stick
mnthole_d = 5.8;
mnthole_xoffs = mntslot_xgap + mnthole_d / 2;

bn_d = 25;
bn_top_d = 27;
bn_offs = bn_top_d * 1.2;
bn_x0 = jsplate_w * 0.75 + bn_d / 2;

// misc measurements
inner_height = 38;
cable_hole_d = 5;

case_h = 120;
case_w = jsrod_xoffs + bn_x0 + num_bn / 2 * bn_offs;
case_tall = inner_height + thick * 3;

// origin at the joystick pole

module rndcube(xsz, ysz, zsz, rad)
{
	translate([rad, rad, rad])
	minkowski() {
		cube([xsz - rad * 2, ysz - rad * 2, zsz - rad * 2]);
		sphere(r=rad, $fn=60);
	}
}

module bottom()
{
	minkowski() {
		cube([case_w-bevel*2, case_h-thick-bevel*2, thick * 1.5]);
		cylinder(0.0001, r=bevel, $fn=80);
	}
}

module topbox()
{
	xoffs = -jsrod_xoffs;
	yoffs = -case_h / 2;

	translate([xoffs, yoffs, 0])
	difference() {
		translate([0, 0, -bevel])
		rndcube(case_w, case_h, case_tall + bevel, bevel);
		
		translate([thick, thick, -thick - bevel])
		rndcube(case_w - thick * 2, case_h - thick * 2, case_tall + bevel, bevel);
		
		translate([-1, -1, 0])
		scale([1, 1, -1])
		cube([case_w + 2, case_h + 2, bevel * 2]);
		
		translate([-xoffs, -yoffs, 0]) {
			// joystick hole
			cylinder(case_tall*2, d=jsrod_d, $fn=80);
			
			// mounting holes
			xoffs = jsplate_w/2 - mntslot_xoffs;
			yoffs = jsplate_h/2 - mntslot_yoffs;
			for(i=[0:3]) {
				x = (i % 2) * 2 - 1;
				y = (floor(i / 2) % 2) * 2 - 1;
				scale([x, y, 1])
				translate([xoffs, yoffs, 1])
				cylinder(case_tall, d=mntslot_h, $fn=40);
			}
			
			// buttons
			for(i=[0:1]) {
				y = (i * 2 - 1) * bn_offs / 2;
				for(j=[0:num_bn/2-1]) {
					x = bn_x0 + j * bn_offs;
					translate([x, y, bevel])
					cylinder(case_tall, d=bn_d, $fn=60);
				}
			}
			
			// bottom slot
			translate([-jsrod_xoffs + thick/2 + bevel, -case_h/2 + thick/2 + bevel, thick])
			bottom();
		}
		
		// cable hole
		hull() {
			for(i=[0:1]) {
				translate([case_w / 2, -5, i * bevel])
				rotate([-90, 0, 0])
				cylinder(case_h * 2, d=cable_hole_d, $fn=25);
			}
		}
	}
	
	// registration pins
	for(i=[0:1]) {
		s = i * 2 - 1;
		translate([(jsplate_w/2 - mnthole_xoffs) * s, 0, inner_height + thick * 2 + 0.2])
		rotate([180, 0, 0])
		cylinder(thick, d1=mnthole_d*0.9, d2=mnthole_d*0.8, $fn=40);
	}
}

module top_plate()
{
	translate([-jsrod_xoffs-1, -case_h/2-1, inner_height + thick * 2 - 0.1])
	cube([case_w + 2, case_h + 2, thick * 2]);
}

topbox();

//bottom();

//intersection() {topbox();top_plate();}

//difference() {topbox();	top_plate(); }
