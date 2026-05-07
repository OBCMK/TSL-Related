#Version 6
#BeginDescription
* Version 1.0
* Date created: 13-01-2004
* Last edited: 16-01-2004
* Author: as@hsb-cad.com

**************
How to use.
**************
This TSL requires two beams

On insert:
1. select the two beams.


The TSL connects the two beams at their intersection point with a pipe.
***********





#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#BeginContents
double dDiamIn = U(35,"mm");
double dDiamOut = U(40);
double dLength = U(165);
double dTollerance = U(2);
double dDiamDrMp = U(12);
double dDiamDrBm = U(12);

// Cut stud.
Cut ct(_Pt0,_Z1);
_Beam0.addTool(ct,1);

// Define the metalpart.
// Create two body's and substract them from eachother.
MetalPart mpOut(_Pt0-dLength*_X0,_Pt0+dLength*_X0,dDiamOut*0.5);
MetalPart mpIn(_Pt0-dLength*_X0,_Pt0+dLength*_X0,dDiamIn*0.5);
mpOut.subPart(mpIn);

// ***
// Apply tools to the metalpart and beam.
// Check from which side the beams are drilled !!
// ***

// Drill the holes for the metalpart. Drill a hole in both beams.
Drill dr(_Pt0-(dLength+dTollerance)*_X0,_Pt0+(dLength+dTollerance)*_X0,dDiamOut*0.5+dTollerance);
_Beam0.addTool(dr);
_Beam1.addTool(dr);

// *
// Drill holes in metalpart and beam for connections
// *
// Create an array with drilling-points in the range of beam0 (the stud)
Point3d ptDr1[0];
ptDr1.append(_Pt0-(dLength-U(20))*_X0);
ptDr1.append(_Pt0-(dLength-U(80))*_X0);
for (int i=0;i<ptDr1.length();i++) { // walk through array
  // Drill metalpart in the _Z0 direction
  Drill drMp(ptDr1[i]-(dDiamOut*0.5)*_Z0,ptDr1[i]+(dDiamOut*0.5)*_Z0,dDiamDrMp*0.5);
  mpOut.addTool(drMp);
  // Drill beam in the _Z0 direction as well.
  Drill drBm(ptDr1[i]+(_H0*0.5)*_Z0,ptDr1[i]-(_H0*0.5-U(20))*_Z0,dDiamDrBm*0.5);
  _Beam0.addTool(drBm);
}

// Create an array with drilling-points in the range of beam1
Point3d ptDr2[0];
ptDr2.append(_Pt0+(dLength-U(80))*_X0);
ptDr2.append(_Pt0+(dLength-U(20))*_X0);
// Drill from a particular side.
int nSide = -1;

// The first two if statements let _Y1 follow the direction of _Z0.
// The holes in beam0 are drilled in the _Z0 direction and the holes in Beam1 in the _Y1 direction.
// _Z0 and _Y1 are in the same direction. Just drill the holes.
if (_Z0.dotProduct(_Y1)>0.5) nSide = 1;
// _Z0 and _Y1 are in opposite directions. Invert the drilling in _Beam1.
else if (_Z0.dotProduct(_Y1)<-0.5) nSide = -1;

// The next two if statements let the _Y1 follow the flipping (OPM property - align) of _Y0
// _Y0 and _Y1 are in the same direction.
// Drills in _beam0 are perpendicular to the drills in _beam1.
// Just drill the holes.
else if (_Y0.dotProduct(_Y1)>0.5) nSide = 1;
// _Y0 and _Y1 are in opposite directions. Invert the drilling in _Beam1.
// _Y0 is flipped. ( went nuts ;-) )
else if (_Y0.dotProduct(_Y1)<-0.5) nSide = -1;

for (int i=0;i<ptDr2.length();i++) {
  // Drill the holes in the _Y1 direction multiplied with nSide.
  Drill drMp(ptDr2[i]-(dDiamOut*0.5)*_Y1*nSide,ptDr2[i]+(dDiamOut*0.5)*_Y1*nSide,dDiamDrMp*0.5);
  mpOut.addTool(drMp);
  Drill drBm(ptDr2[i]+(_W1*0.5)*_Y1*nSide,ptDr2[i]-(_W1*0.5-U(20))*_Y1*nSide,dDiamDrBm*0.5);
  _Beam1.addTool(drBm);
}

model(T("Balkonabhängung"));//Artikelnummer
dxaout("HSBDESC2",T("Balkonabhängung"));//Bezeichnung
material(T("Stahl, verzinkt"));
Hardware( T("Dübel"), T("Stabdübel"), T("Stabdübel"), U(100), U(10), 4, T("Stahl, verzinkt"), "Montage");

#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0```0`!``#__@`N26YT96PH4BD@2E!%1R!,:6)R87)Y
M+"!V97)S:6]N(%LQ+C4Q+C$R+C0T70#_VP!#`%`W/$8\,E!&049:55!?>,B"
M>&YN>/6ON9'(________________________________________________
M____VP!#`55:6GAI>.N"@NO_____________________________________
M____________________________________Q`&B```!!0$!`0$!`0``````
M`````0(#!`4&!P@)"@L0``(!`P,"!`,%!00$```!?0$"`P`$$042(3%!!A-1
M80<B<10R@9&A""-"L<$54M'P)#-B<H()"A87&!D:)28G*"DJ-#4V-S@Y.D-$
M149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@X2%AH>(B8J2DY25EI>8
MF9JBHZ2EIJ>HJ:JRL[2UMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KAXN/DY>;G
MZ.GJ\?+S]/7V]_CY^@$``P$!`0$!`0$!`0````````$"`P0%!@<("0H+$0`"
M`0($!`,$!P4$!``!`G<``0(#$00%(3$&$D%1!V%Q$R(R@0@40I&AL<$)(S-2
M\!5B<M$*%B0TX27Q%Q@9&B8G*"DJ-38W.#DZ0T1%1D=(24I35%565UA96F-D
M969G:&EJ<W1U=G=X>7J"@X2%AH>(B8J2DY25EI>8F9JBHZ2EIJ>HJ:JRL[2U
MMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KBX^3EYN?HZ>KR\_3U]O?X^?K_P``1
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`.`P-Q_"@3
M[`><YH`3US0`>N:`#US0`>N:`#US0`>N:`#US0`>N:`%`R3G@#]*`$)R30`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`'6@!2>,=J`0E`!0`4`%`!0`4
M`%`!0`4`+T'N?T'^?\\T!N-H&%`!0`4`*!DT`Q3S^%`A/7-`!ZYH`/7-`!ZY
MH`/7-`!ZYH`/7-`!ZYH`7KQ_*@`)XQVH!"4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`"]!GOV]J`W$H`*`"@`H`*`"@`H`*`"@!1W)Z"@!"<F@8E`!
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
<.*`0$=?8XH!`_P!]OK0"V&T#"@`H`*`"@`#_V>*`
`

#End
