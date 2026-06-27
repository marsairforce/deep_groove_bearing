//----------------------------------------------------------------------
// Design:  Deep Groove Bearing Generator
// Author:  Rick Born (original concept by Positive Attitude)
// Date:    2025-03-09 (YYYY-MM-DD)
// Licence: Creative Commons CC-BY (Attribution)
//
// Description
// -----------
// Positive Attitude shared an excellent 3D printed bearing design:
//    https://www.youtube.com/watch?v=NIIVZcgJWPs
// He created a generator for OnShape but I do most of my designs in
// OpenSCAD so I wanted to do something similar for OpenSCAD users.
//
// The magic in his design is that the races can be printed as solid
// objects and the cage can be added later.  To assemble the bearing,
// you do the following:
//   1) Load up the outer race with the proper number of balls
//      all on one side.
//   2) Insert the inner race and press it against the balls.
//   3) Manually distribute the balls so they are roughly evenly
//      distributed around the races.  I usually do this by first
//      distributing them while I'm holding it with some thin
//      tweezers and then I loosely rest the bearing on the cage
//      as I distribute them for their final placement.  The shape
//      of the cage helps encourage them to go where they belong.
//   4) Once all the balls are loosely in the proper slot in the
//      cage, snap the cage in place and the bearing is solid.
//
// There is a generic bearing generator that is useful if all you
// want is to print are stand-alone bearings and I used to to define
// a handful of standard bearings to test it.  However, I prefer
// to include the races directly in my 3D prints so I tend to call
// the DeepGrooveRaceWay (as a tool to create the races) and
// DeepGrooveCage separately.  I added some smarts to DeepGrooveCage
// to compute a default number of balls if you like but you can
// always override this if you like.
//
// Printing
// --------
// I printed mine with a 0.4mm nozzle, 0.2mm height in PETG and they
// worked well.  I did change a couple of slicer options from their
// defaults:
//   * Seam position: Random (makes smoother races)
//   * Avoid wall crossings: True (less chance for blobs)
//   * Wall loops: >=3 (this is where all the forces are)
//   * Separate the cage from the races before you print.
//     The separation between the cage and the races is just too close
//     to print them in place.  I tend to like the look of printing
//     the cages in a different color so this is another reason
//     to split them out.
//
// Version
// -------
// 1.0 - Initial release
// 1.1 - Took tighter control of $fn parameter to make races smoother
// 1.2 - [thein, 2026-02-16]
//        * Allow ball size to be set
//        * Adjust print tolerance, specify min feature size
//        * Allow pieces to be printed separately
//        * Allow to specify inner and outer corner roundings`
//----------------------------------------------------------------------


render_inner_race= true;
render_cage = true;
render_outer_race = true;

min_feature_size = 0.4;
min_cage_thickness = 4* min_feature_size;

module DeepGrooveRaceWay(d=14, h=8, ball_diam=4, margin=0.025) {
    fnRace = PI*d/0.4;
    fnBall = PI*ball_diam/0.4;
    r = ball_diam/2+margin;

    echo("ball_radius=",r);
    pts = [[r*cos(45),r*sin(45)],
           [0,r*cos(45)+r*sin(45)],
           [-r*cos(45),r*sin(45)],
           [-r*cos(45),-r*sin(45)],
           [0,-r*cos(45)-r*sin(45)],
           [r*cos(45),-r*sin(45)],
          ];

    //min_slot_size = ball_diam/2;

    // Allow teh cage slot to be a bit bigger if the cage is too large for smaller feature size bearings.
    cage_slot_size = compute_cage_thickness(ball_diam=ball_diam);
    spacing = ball_diam/2 - cage_slot_size;
    echo ("Spacing: ",spacing);
    min_slot_size = (spacing < min_feature_size) ? ball_diam/2 + min_feature_size: ball_diam/2;
    echo ("Slot size: ", min_slot_size);

    rotate_extrude(convexity=10, $fn=fnRace, start=0)
    translate([d/2,0,0]) {
        circle(r=r, $fn=fnBall);
        polygon(pts, convexity=10);
        square([min_slot_size,h+margin], center=true);
    }
}

function compute_cage_thickness(ball_diam) =
    let (
        computed = ball_diam / 3,
        dummy1 = echo("Computed thickness:", computed),
        final_t = max(min_cage_thickness, computed),
        dummy2 = echo("Final Thickness:", final_t)
    )
    final_t; // The last value in the let block is what is returned


module DeepGrooveCage(d=14, h=8, ball_diam=4, ball_count=0, margin=0.275) {
    fnRace = PI*d/0.4;
    fnBall = PI*ball_diam/0.4;
    r = ball_diam/2+margin;
    angle = atan((2*r+4)/d);
    balls = ball_count>0 ? ball_count : max(4,round(PI*d/(3.375*ball_diam)));
    if (ball_count <= 0) echo(balls=balls);

    thickness = compute_cage_thickness(ball_diam=ball_diam);

    pts = [[h/2,0],
           [1,-d/2*sin(180/balls)],
           [h,-d/2*sin(180/balls)],
           [h,+d/2*sin(180/balls)],
           [1,+d/2*sin(180/balls)],
          ];
    difference() {
        cylinder(h=h, r=(d+thickness)/2-0.25, center=true, $fn=fnRace);
        cylinder(h=h+margin, r=(d-thickness)/2+0.25, center=true, $fn=fnRace);
        for(i=[0:balls-1]) {
            rotate([0,0,i*360/balls])
                translate([d/2,0,0]) sphere(r=r, $fn=fnBall);
            rotate([0,0,i*360/balls+180/balls])
                translate([d/2,0,0]) rotate([0,-90,0])
                    linear_extrude(height=d/2, center=true, convexity=10) polygon(pts);
            rotate([0,0,i*360/balls])
                translate([d/2,0,h/2]) cube([4*thickness,ball_diam/2,h], center=true);
            rotate([0,0,i*360/balls + angle])
                translate([d/2,0,h/2+0.5]) cube([4*thickness,1,h], center=true);
            rotate([0,0,i*360/balls - angle])
                translate([d/2,0,h/2+0.5]) cube([4*thickness,1,h], center=true);
        }
    }
}


module DeepGrooveBearing(
  d=8,
  D=22,
  h=7,
  ball_diam=4,
  ball_count=0,
  margin=.01,
  render_inner_race=true,
  render_cage=true,
  render_outer_race=true,
  inner_corner_rounding = 1.0,
  outer_corner_rounding = 1.0) {
  fn = PI*D/0.8;
  thickness = (D-d)/2;
  raceDiam = thickness+d; // Center line of the balls

  translate([0,0,h/2]) {
    if (render_inner_race) {
      intersection() {
        difference() {
            rotate_extrude(convexity=10, $fn=fn, start=0)
                translate([raceDiam/2,0,0])
                   offset(r=inner_corner_rounding)
                     offset(delta=-inner_corner_rounding)

                        square([thickness, h], center=true);

            DeepGrooveRaceWay(d=raceDiam, h=h, ball_diam=ball_diam, margin=margin);
        }
      cylinder(d=raceDiam, h=h+2, center=true, $fn=fn);
      }
    }

    if (render_outer_race) {
      difference() {
        difference() {
            rotate_extrude(convexity=10, $fn=fn, start=0)
                translate([raceDiam/2,0,0])
                   offset(r=outer_corner_rounding)
                     offset(delta=-outer_corner_rounding)
                        square([thickness, h], center=true);

            DeepGrooveRaceWay(d=raceDiam, h=h, ball_diam=ball_diam, margin=margin);
        }
        cylinder(d=raceDiam, h=h+2, center=true, $fn=fn);
      }

    }
    if (render_cage) {
      DeepGrooveCage(
        d=raceDiam,
        h=h,
        ball_diam=ball_diam,
        ball_count=ball_count,
        margin=0.1 );
    }
  }
}

// not possible module Bearing623()  { DeepGrooveBearing(d=3, D=10, h=4, ball_diam=3); }
module Bearing633()  { DeepGrooveBearing(d=3, D=13, h=5, ball_diam=3); }
module Bearing604()  { DeepGrooveBearing(d=4, D=12, h=4, ball_diam=3); }
module Bearing695()  { DeepGrooveBearing(d=5, D=13, h=4, ball_diam=3); }
//not printable module Bearing686()  { DeepGrooveBearing(d=6, D=13, h=5, ball_diam=3, ball_count=5); }

module Bearing696()  { DeepGrooveBearing(d=6, D=15, h=5, ball_diam=3, ball_count=5); }
module Bearing608()  { DeepGrooveBearing(8, 22, 7); }
module Bearing609()  { DeepGrooveBearing(9, 24, 7); }
module Bearing6000() { DeepGrooveBearing(10, 26, 8); }
module Bearing6001() { DeepGrooveBearing(12, 28, 8); }
module Bearing6800() { DeepGrooveBearing(d=10, D=19, h=5, ball_diam=3,ball_count=5); }
module Bearing6901() { DeepGrooveBearing(12, 24, 6); }

module Bearing6002() { DeepGrooveBearing(15, 32, 9); }
// I wanted to test if this was possible using 3mm balls
module Bearing6002_3mm() { DeepGrooveBearing(15, 32, 9, ball_diam=3); } // ball_count=7

module Bearing6004() { DeepGrooveBearing(20, 42, 12); } // ball_count=8
module Bearing6820() { DeepGrooveBearing(100, 125, 13); } // ball_count=26
module Bearing6709() { DeepGrooveBearing(45, 55, 6, ball_diam=3); }

// this is the limit of what I can print
//DeepGrooveBearing(d=180,D=200,h=10, ball_diam=6);

//DeepGrooveBearing(d=17, D=26, h=5, ball_diam=3, margin=0.001);

//Bearing623(); This is not even possible
//Bearing604(); // printable, but very flimsy - 4mm i.d. !
//Bearing696();
//Bearing695(); // Yes, fits 5mm shaft, using xy adjust= -0.067
//Bearing604();
//Bearing608();
//Bearing609();
//Bearing6000();
//Bearing6800(); // printable, but flexes a bit
//Bearing6001();
//Bearing6901();

// Use this for calibrating prints. Expecting 15mm i.d.
//Bearing6002(); // Using xy-adjust 0.08.. 0.067 is too 'cogging', 0.1 is too loose.
//Bearing6002_3mm(); // this is possible but not practical.


DeepGrooveBearing(d=3, D=11, h=6, ball_diam=2, ball_count=5,
  render_inner_race=render_inner_race,
  render_cage=render_cage,
  render_outer_race=render_outer_race,
  inner_corner_rounding=0,
  outer_corner_rounding=0);
