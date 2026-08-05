/*
Enclosure for the digjoy (digital joystick) projection
Copyright (C) 2026  John Tsiombikas <nuclear@mutantstargoat.com>

This is a free CAD design: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

This design is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with this design.  If not, see <https://www.gnu.org/licenses/>.

NOTE: "corresponding source code" in this case, is whatever the author
of any derivatives used themselves for the modification. For modified
versions of the OpenSCAD file, the OpenSCAD text is the source code,
but if someone takes the STL into blender and modifies it there, then
"source code" is the blender file, and it's deemed sufficient to
redistribute that.
*/

// --- Options you can safely tweak --------------------------------------
bevel = 8;			// outside case bevel radius
thick = 3;			// wall thickness
num_bn = 4;			// number of buttons (keep it even)
mntbolt_d = 3.5;	// hole dia. for mounting the stick (3.5 for M3 bolts)
// -----------------------------------------------------------------------

// the rest are measurements, derived values, and voodoo. experiment carefully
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

pcb_xoffs = 15;
pcb_conn_xoffs = 9.75;

// misc measurements
inner_height = 32;	// total inside clearence (should be safe to tweak slightly)
cable_hole_d = 9.5;
db9_w = 21;
db15_w = 30;
db_h = 11;
conn_gap = 17.5;
standoff_offs = 4;
standoff_h = 21;
standoff_d = 7;
pcb_offs = 6;
standoff_yoffs = pcb_offs + 3;

case_h = 120;
case_w = jsrod_xoffs + bn_x0 + num_bn / 2 * bn_offs;
case_tall = inner_height + thick * 3;

// global origin is at the joystick pole

// rounded cube of consistent size regardless of bevel radius
module rndcube(xsz, ysz, zsz, rad)
{
	translate([rad, rad, rad])
	minkowski() {
		cube([xsz - rad * 2, ysz - rad * 2, zsz - rad * 2]);
		sphere(r=rad, $fn=60);
	}
}

// D-sub connector hole of a variable width
module dsub(width)
{
	rad = 3;

	translate([rad, -5, -rad / 2])
	hull() {
		for(i=[0:1]) {
			translate([i * (width - rad * 2), 0, 0]) {
				rotate([-90, 0, 0])
				cylinder(50, r=rad, $fn=25);

				rotate([-90, 0, 0])
				translate([-1.5 * (i * 2 - 1), -(db_h - rad * 2), 0])
				cylinder(50, r=rad, $fn=25);
			}
		}
	}
}

// standoff with M2.5 hole for mounting the PCB
module standoff()
{
	rotate([180, 0, 0])
	difference() {
		cylinder(h=standoff_h, d1=standoff_d * 1.6, d2=standoff_d, $fn=40);

		cylinder(h=standoff_h + 1, d=2.4, $fn=25);
	}
}

// bottom plate that slides in the slot. Waste of filament
module bottom()
{
	minkowski() {
		cube([case_w-bevel*2, case_h-thick-bevel*2, thick * 1.5]);
		cylinder(0.0001, r=bevel, $fn=80);
	}
}

// the whole enclosure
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
				cylinder(case_tall, d=mntbolt_d, $fn=40);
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

		// connector holes
		translate([-xoffs + pcb_xoffs + pcb_conn_xoffs, 0, cable_hole_d/2 + case_tall - db_h - thick - standoff_h + standoff_offs]) {
			translate([conn_gap + db15_w, 0, 0])
			dsub(db9_w);
			dsub(db15_w);
		}
	}

	// standoffs
	translate([pcb_xoffs + 3, -case_h/2 + thick + standoff_yoffs, case_tall - thick + 0.01]) {
		standoff();
		translate([82, 0, 0]) standoff();
		translate([82, 18, 0]) standoff();
		//translate([0, 18, 0]) standoff();
	}

	// registration pins
	for(i=[0:1]) {
		s = i * 2 - 1;
		translate([(jsplate_w/2 - mnthole_xoffs) * s, 0, inner_height + thick * 2 + 0.2])
		rotate([180, 0, 0])
		cylinder(thick, d1=mnthole_d*0.9, d2=mnthole_d*0.8, $fn=40);
	}
}

// a slab corresponding to the top slab of the enclosure without any walls
module top_plate()
{
	translate([-jsrod_xoffs-1, -case_h/2-1, inner_height + thick * 2 - 0.1])
	cube([case_w + 2, case_h + 2, thick * 2]);
}


// --- choose what to print -----------------------------------------

topbox();

/* this commented-out intersection is useful for test-printing the PCB
   mounting and connector slots portion of the case */
/*
intersection() {
	topbox();

	translate([pcb_xoffs, -case_h/2-2, -1])
	difference() {
		cube([90, 35, case_tall + 2]);
		translate([-1, 18, 4])
		cube([82, 20, 40]);
	}
}
*/


/* bottom plate that slots into the rails at the bottom to cap the case
   waste of filament, just cut it out of something...
 */
//bottom();

/* these two lines can be used to separate the top slab of the case for
   test-printing it, or printing it and the rest separately and gluing them
   together if you prefer for some reason
*/
//intersection() {topbox();top_plate();}
//difference() {topbox();	top_plate(); }
