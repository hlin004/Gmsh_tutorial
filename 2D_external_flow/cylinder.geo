//Set geometry kernel 
SetFactory("OpenCASCADE");

//user-defined mesh parameters (optional)
nsplit = DefineNumber[20, Min 2, Max 50, Step 1, Name "Number of splits"];
r = 0.5;            //radius
cpt = r*Sin(Pi/4);  //circle points = r*sin(45) = r*cos(45)
box = 5;            //inner rectangle points
box2 = 50;          //outer rectangle points
pt_ms = 0.1;        //target mesh size close to the pt

//point list: point(pt id) = {x,y,z,pt_ms};
//id needs to be a positive integer
//circle points
Point(1) = {-cpt, -cpt, 0, pt_ms};
Point(2) = {cpt, -cpt, 0, pt_ms};
Point(3) = {0, 0, 0, pt_ms};
Point(4) = {-cpt, cpt, 0, pt_ms};
Point(5) = {cpt, cpt, 0, pt_ms};

//box points
Point(6) = {-box, -box, 0, pt_ms};
Point(7) = {box, -box, 0, pt_ms};
Point(8) = {-box, box, 0, pt_ms};
Point(9) = {box, box, 0, pt_ms};

//box2 points
Point(10) = {-box2, -box2/2, 0, pt_ms};
Point(11) = {-box, -box2/2, 0, pt_ms};
Point(12) = {box, -box2/2, 0, pt_ms};
Point(13) = {box2, -box2/2, 0, pt_ms};
Point(14) = {-box2, -box, 0, pt_ms};
Point(15) = {box2, -box, 0, pt_ms};
Point(16) = {-box2, box, 0, pt_ms};
Point(17) = {box2, box, 0, pt_ms};
Point(18) = {-box2, box2/2, 0, pt_ms};
Point(19) = {-box, box2/2, 0, pt_ms};
Point(20) = {box, box2/2, 0, pt_ms};
Point(21) = {box2, box2/2, 0, pt_ms};

//curve list
//circle arcs: Circle(id) = {start pt, center pt, end pt};
Circle(1) = {1, 3, 2};
Circle(2) = {2, 3, 5};
Circle(3) = {5, 3, 4};
Circle(4) = {4, 3, 1};

//box horizontal lines: Line(id) = {start pt, end pt};
Line(5) = {6, 7};
Line(6) = {8, 9};
//box vertical lines
Line(7) = {6, 8};
Line(8) = {7, 9};
//box diagonals from in to outwards
Line(9) = {1,6};
Line(10) = {2,7};
Line(11) = {5,9};
Line(12) = {4,8};

//box2 horizontal lines
Line(13) = {10, 11};
Line(14) = {11, 12};
Line(15) = {12, 13};
Line(16) = {14, 6};
Line(17) = {7, 15};
Line(18) = {16, 8};
Line(19) = {9, 17};
Line(20) = {18, 19};
Line(21) = {19, 20};
Line(22) = {20, 21};
//box2 vertical lines
Line(23) = {10, 14};
Line(24) = {14, 16};
Line(25) = {16, 18};
Line(26) = {11, 6};
Line(27) = {8, 19};
Line(28) = {12, 7};
Line(29) = {9, 20};
Line(30) = {13, 15};
Line(31) = {15, 17};
Line(32) = {17, 21};

// Surface list
//  need to define curve loop before defining surface
//  loop is an ordered list of connected curves
//  note the sign of the curve depends on the curve orientation
//  surface is a list of loops
//  circle curve loop: Curve Loop(id) = {curve, curve, curve, curve};
//  surface: Surface(id) = {loop};

//box curve loops
Curve Loop(3) = {5, -10, -1, 9};
Surface(3) = {3};
Curve Loop(5) = {10, 8, -11, -2};
Surface(5) = {5};
Curve Loop(7) = {11, -6, -12, -3};
Surface(7) = {7};
Curve Loop(9) = {-9, -4, 12, -7};
Surface(9) = {9};

//box2 curve loops
Curve Loop(11) = {13,26,-16,-23};
Surface(11) = {11};
Curve Loop(13) = {14,28,-5,-26};
Surface(13) = {13};
Curve Loop(15) = {15,30,-17,-28};
Surface(15) = {15};
Curve Loop(17) = {16,7,-18,-24};
Surface(17) = {17};
Curve Loop(19) = {17,31,-19,-8};
Surface(19) = {19};
Curve Loop(21) = {18,27,-20,-25};
Surface(21) = {21};
Curve Loop(23) = {6,29,-21,-27};
Surface(23) = {23};
Curve Loop(25) = {19,32,-22,-29};
Surface(25) = {25};

//physical groups
//group entities for material and boundary conditions
//gmsh only generates mesh for the physical entities
//Volume for fluid: Physical Surface("name",id) = {surface};
//Boundary id's will be used in .usr file
Physical Surface("Fluid",1) = {3,5,7,9,11,13,15,17,19,21,23,25};

// Circle wall: Physical Curve("name",ID) = {curve};
Physical Curve("Wal",2) = {1,2,3,4};
//Bottom and top walls
Physical Curve("Sym",3) = {13,14,15,20,21,22};
//Left and right walls
Physical Curve("Inf",4) = {23,24,25};
Physical Curve("Out",5) = {30,31,32};

//Transfinite Curve: explicitly specify node locations on curve
//Transfinite Curve{2} = 20: set 20 uniformly placed nodes (including end points) on curve 2 
//progression controls the node spacing along the curve
//circle 
Transfinite Curve{9:12} = (nsplit+1) Using Progression 1.1;
//Edge 
Transfinite Curve{1,3,5,6,14,21} = (nsplit+1) Using Progression 1;
Transfinite Curve{2,4,7,8,24,31} = (nsplit+1) Using Progression 1;
//top and bottom 
Transfinite Curve{25,27,29,32,-23,-26,-28,-30} = (nsplit+1)/2 Using Progression 1.3;
//left 
Transfinite Curve{-13,-16,-18,-20} = (nsplit+1) Using Progression 1.1;
//right 
Transfinite Curve{15,17,19,22} = (nsplit+1) Using Progression 1.1;

// Transfinite Surface: structured grid mesh
// If the surface has more than 4 corner points, the corners of the 
// transfinite interpolation have to be specified by hand
// Recombine Surface: create quads instead of triangles
Transfinite Surface{3,5,7,9,11,13,15,17,19,21,23,25};
Recombine Surface{3,5,7,9,11,13,15,17,19,21,23,25};

//Meshing
// Mesh 1 for 1D, Mesh 2 for 2D, Mesh 3 for 3D
Mesh 2; 
// set element order
SetOrder 2;
// Renumber elements IDs in a continuous sequence
RenumberMeshElements;

//Export
Mesh.Format = 1; //produce .msh file
Mesh.MshFileVersion = 2.2;  //version compatible with nek5000
Mesh.SaveAll = 0; //save mesh that belongs to a physical group
Mesh.Binary = 0; //ASCII output
Save "cylinder.msh";

