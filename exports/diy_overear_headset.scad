// DIY over-ear headset prototype, dimensions in mm.
// Cups print back-down; baffles print face-down. No headband is included.
// PCB shape, jack positions and controls are estimates: measure the real parts.
// Override part_to_render at the command line, e.g. -D 'part_to_render="left_cup"'.

part_to_render = "all"; // all, left_cup, right_cup, baffle
quality = 72;
fit_clearance = 0.35; // clearance per side
min_wall = 2.2;
earcup_w = 110;
earcup_h = 126;
earcup_depth = 42;
rear_wall = 2.2;
edge_chamfer = 2;
print_gap = 12;

pad_groove_width = 3.5;
pad_groove_depth = 2.5;
pad_outer_land = 2.2;
baffle_plate = 4.7;
driver_w = 76;
driver_h = 92;
driver_depth = 13.4;
driver_clip_length = 5.5;
driver_clip_width = 2;
driver_clip_offset = 1.2;
driver_clip_depth = 12.8;
grille_diameter = 53;
grille_hole_diameter = 3;
grille_pitch = 5;

boss_diameter = 8;
boss_x = 32.7;
boss_y = 37.8;
boss_pilot = 2.7;
boss_pilot_depth = 8;
baffle_screw_clearance = 3.4;
baffle_screw_head_diameter = 6.2;
yoke_thickness = 4;
yoke_w = 12;
yoke_h = 14;
yoke_z = 19;
yoke_hole = 3.2;
wire_hole = 3.5;
wire_z = 17;

pcb_outer_diameter = 67.5; // approximate PCB layout; not a PCB-specific template
pcb_breadth = 40.1;
pcb_center_y = -15;
pcb_standoff_spacing = 30.6;
pcb_standoff_y = -25;
pcb_standoff_height = 2.5;
pcb_standoff_diameter = 5.5;
pcb_pilot = 1.8;
pcb_component_clearance = 6;
// Radial positions are provisional; angles are measured CCW from +X.
pcb_arc_top_angle = 155;
pcb_button_arc_distance = 1.5;
pcb_led_arc_distance = 13.6;
pcb_rocker_arc_distance = 32;
pcb_button_angle = pcb_arc_top_angle + pcb_button_arc_distance/(pcb_outer_diameter/2)*180/PI;
pcb_led_angle = pcb_arc_top_angle + pcb_led_arc_distance/(pcb_outer_diameter/2)*180/PI;
pcb_rocker_angle = pcb_arc_top_angle + pcb_rocker_arc_distance/(pcb_outer_diameter/2)*180/PI;
pcb_usb_angle = 235;
pcb_port_z = 8;
button_diameter = 5.2;
led_diameter = 2.5;
rocker_width = 16;
rocker_height = 6;
usb_width = 10.2;
usb_height = 5;
port_corner_radius = 1.3;

jack_x = 10;
jack_inner_w = 8.2;
jack_inner_h = 7.8;
jack_rear_clearance = 6;
jack_barrel_d = 6.2;
jack_center_z = 8;
backup_mic = true;
mic_x = -11;
mic_pocket_w = 5.8;
mic_pinhole = 2;
mic_z = 7;

battery_count = 1; // 1 or 2; verify protection, charge current, wiring and physical fit
battery_diameter = 20;
battery_length = 33;
battery_bore_d = 20.6;
battery_bore_l = 33.8;
battery_spacing = 24;
battery_wall = 2.2;
battery_rib_t = 1.5;
battery_lip = 0.6;
battery_ledge_height = 4;
battery_ledge_thickness = 0.8;

eps = 0.02;
cup_height = earcup_depth - baffle_plate;
driver_open_w = driver_w + 2 * fit_clearance;
driver_open_h = driver_h + 2 * fit_clearance;
baffle_w = earcup_w;
baffle_h = earcup_h;
pcb_pilot_depth = pcb_standoff_height + 1;
boss_points = [[-boss_x,-boss_y],[-boss_x,boss_y],[boss_x,-boss_y],[boss_x,boss_y]];

assert(part_to_render == "all" || part_to_render == "left_cup" ||
       part_to_render == "right_cup" || part_to_render == "baffle",
       "part_to_render must be all, left_cup, right_cup, or baffle");
assert(battery_count == 1 || battery_count == 2, "battery_count must be 1 or 2");
assert(earcup_w >= driver_open_w + 2 * (pad_groove_width + 2 * min_wall) &&
       earcup_h >= driver_open_h + 2 * (pad_groove_width + 2 * min_wall),
       "Cup is too small for the driver, groove and minimum walls");
assert(battery_bore_d >= battery_diameter && battery_bore_l >= battery_length,
       "Battery bore must clear the cell");
assert(baffle_plate - pad_groove_depth >= min_wall,
       "Baffle is too thin under the pad groove");
assert(rear_wall + pcb_standoff_height + pcb_component_clearance <
       earcup_depth - baffle_plate - driver_depth,
       "PCB component clearance collides with driver");
assert(rear_wall + battery_bore_d + 0.5 < earcup_depth - baffle_plate - driver_depth,
       "Battery collides with driver: increase earcup_depth");
assert((battery_count - 1) * battery_spacing / 2 + battery_bore_d / 2 + battery_wall <
       earcup_w / 2 - min_wall - 2, "Battery cradle is too wide");

$fn = quality;

module oval(w, h) {
    scale([w / 2, h / 2]) circle(r = 1);
}

// Offset in the XY plane gives a constant-width wall around the oval.
module outline(inset = 0) {
    offset(delta = -inset) oval(earcup_w, earcup_h);
}

module chamfered_body(height) {
    union() {
        hull() {
            linear_extrude(height = eps) outline(edge_chamfer);
            translate([0,0,edge_chamfer]) linear_extrude(height = eps) outline();
        }
        translate([0,0,edge_chamfer]) linear_extrude(height = height-edge_chamfer) outline();
    }
}

module radial_hole(angle, z, width, height, round_radius = 0) {
    // At the ellipse boundary, cutter axis points radially outwards.
    x = earcup_w / 2 * cos(angle);
    y = earcup_h / 2 * sin(angle);
    translate([x,y,z]) rotate([0,0,angle]) rotate([90,0,90])
        linear_extrude(height = 2 * (min_wall + 7), center = true)
            if (round_radius == 0) circle(d = width);
            else offset(r = round_radius)
                square([width - 2*round_radius, height - 2*round_radius], center = true);
}

module yoke_boss(side) {
    translate([side * (earcup_w/2 + yoke_thickness/2 - 0.5), 0, yoke_z])
        difference() {
            cube([yoke_thickness + 1, yoke_w, yoke_h], center = true);
            rotate([0,90,0]) cylinder(d = yoke_hole, h = yoke_thickness + 3, center = true);
        }
}

module shell_base() {
    difference() {
        union() {
            chamfered_body(cup_height);
            for (p = boss_points)
                translate([p[0],p[1],rear_wall-eps])
                    cylinder(d=boss_diameter, h=cup_height-rear_wall+eps);
            for (side=[-1,1]) yoke_boss(side);
        }
        translate([0,0,rear_wall]) linear_extrude(height=cup_height)
            difference() {
                outline(min_wall);
                for (p = boss_points)
                    translate(p) circle(d=boss_diameter);
            }
        for (p = boss_points)
            translate([p[0],p[1],cup_height-boss_pilot_depth])
                cylinder(d=boss_pilot, h=boss_pilot_depth+eps);
        radial_hole(90,wire_z,wire_hole,wire_hole);
    }
}

module pcb_mounts() {
    for (x = [-pcb_standoff_spacing/2,pcb_standoff_spacing/2])
        translate([x,pcb_standoff_y,rear_wall-eps])
            difference() {
                cylinder(d=pcb_standoff_diameter, h=pcb_standoff_height+eps);
                translate([0,0,pcb_standoff_height-pcb_pilot_depth])
                    cylinder(d=pcb_pilot,h=pcb_pilot_depth+eps);
            }
}

// Pocket opens into the cavity; lugs point inward. The front opening is radial.
module left_cup() {
    difference() {
        union() {
            shell_base();
            pcb_mounts();
            // Jack mounting block, deliberately open at the top.
            translate([jack_x,-earcup_h/2+min_wall, rear_wall])
                cube([jack_inner_w+2*min_wall, jack_rear_clearance+min_wall+4,
                      jack_center_z+jack_inner_h/2+min_wall-rear_wall],
                     center=false);
        }
        radial_hole(pcb_button_angle,pcb_port_z,button_diameter,button_diameter);
        radial_hole(pcb_led_angle,pcb_port_z,led_diameter,led_diameter);
        radial_hole(pcb_rocker_angle,pcb_port_z,rocker_width,rocker_height,port_corner_radius);
        radial_hole(pcb_usb_angle,pcb_port_z,usb_width,usb_height,port_corner_radius);
        // Rectangular open-top housing and solder-lug space.
        translate([jack_x+min_wall,-earcup_h/2+min_wall, jack_center_z-jack_inner_h/2])
            cube([jack_inner_w,jack_rear_clearance+min_wall+4+eps, jack_inner_h+min_wall+eps]);
        translate([jack_x+min_wall+jack_inner_w/2,-earcup_h/2-1,jack_center_z])
            rotate([-90,0,0]) cylinder(d=jack_barrel_d,h=12);
        if (backup_mic) {
            translate([mic_x-mic_pocket_w/2,-earcup_h/2+min_wall,mic_z-mic_pocket_w/2])
                cube([mic_pocket_w,5.8,mic_pocket_w]);
            translate([mic_x,-earcup_h/2-1,mic_z]) rotate([-90,0,0])
                cylinder(d=mic_pinhole,h=10);
        }
    }
}

module battery_cradle(x) {
    axis_z = rear_wall + battery_bore_d/2;
    cradle_len = battery_bore_l + 2*battery_rib_t;
    difference() {
        translate([x,-cradle_len/2,rear_wall-eps])
            cube([battery_bore_d+2*battery_wall,cradle_len,
                  battery_bore_d/2+battery_ledge_height+battery_ledge_thickness+eps],center=false);
        // This block is re-centered in X by the caller.
        translate([x+(battery_bore_d+2*battery_wall)/2,-battery_bore_l/2,axis_z])
            rotate([-90,0,0]) cylinder(d=battery_bore_d,h=battery_bore_l);
        translate([x+battery_wall,-battery_bore_l/2,axis_z])
            cube([battery_bore_d,battery_bore_l,battery_ledge_height+battery_ledge_thickness+eps]);
    }
}

module right_cup() {
    union() {
        shell_base();
        for (i=[0:battery_count-1]) {
            cx = (i-(battery_count-1)/2)*battery_spacing;
            battery_cradle(cx-(battery_bore_d+2*battery_wall)/2);
            // Short compliant ledges retain the cell without closing the channel.
            for (side=[-1,1], y=[-battery_bore_l/3,battery_bore_l/3])
                translate([cx+side*(battery_bore_d/2-battery_lip/2),y,
                           rear_wall+battery_bore_d/2+battery_ledge_height])
                    cube([battery_lip+battery_ledge_thickness, battery_rib_t,
                          battery_ledge_thickness],center=true);
        }
    }
}

module baffle() {
    difference() {
        union() {
            chamfered_body(baffle_plate);
            // Ring projects behind the face and locates the driver. It does not
            // hold the driver axially: add a removable retainer after fitting.
            translate([0,0,baffle_plate-eps]) linear_extrude(height=driver_depth+eps)
                difference() {
                    offset(delta=min_wall) oval(driver_open_w,driver_open_h);
                    oval(driver_open_w,driver_open_h);
                }
        }
        // Groove is on the outside face, which is against the build plate.
        translate([0,0,-eps]) linear_extrude(height=pad_groove_depth+eps)
            difference() {
                outline(pad_outer_land);
                outline(pad_outer_land+pad_groove_width);
            }
        for (p = boss_points) {
            translate([p[0],p[1],-eps]) cylinder(d=baffle_screw_clearance,h=baffle_plate+2*eps);
            translate([p[0],p[1],-eps]) cylinder(d=baffle_screw_head_diameter,h=1.4+eps);
        }
        // Small perforations stay inside the 53 mm acoustic area.
        for (x=[-grille_diameter/2:grille_pitch:grille_diameter/2],
             y=[-grille_diameter/2:grille_pitch:grille_diameter/2])
            if (sqrt(x*x+y*y) + grille_hole_diameter/2 <= grille_diameter/2)
                translate([x,y,-eps]) cylinder(d=grille_hole_diameter,h=baffle_plate+2*eps);
        // Approximate relief at the right side of the driver, adjust after measuring.
        translate([driver_open_w/2-driver_clip_offset,
                   -driver_clip_length/2,baffle_plate])
            cube([driver_clip_width,driver_clip_length,driver_clip_depth]);
    }
}

if (part_to_render == "left_cup") left_cup();
if (part_to_render == "right_cup") right_cup();
if (part_to_render == "baffle") baffle();
if (part_to_render == "all") {
    translate([-(earcup_w+print_gap)/2, (earcup_h+print_gap)/2,0]) left_cup();
    translate([ (earcup_w+print_gap)/2, (earcup_h+print_gap)/2,0]) right_cup();
    translate([-(earcup_w+print_gap)/2,-(earcup_h+print_gap)/2,0]) baffle();
    translate([ (earcup_w+print_gap)/2,-(earcup_h+print_gap)/2,0]) baffle();
}
