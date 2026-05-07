#Version 7
#BeginDescription
Version 1.0   12.02.2007    kr/th
DE: Dieses Werkzeug fügt einen Schlitz in einem gekrümmten Bauteil ein
   Der Schlitz wird zentrisch positioniert und kann über ein Abstandsmaß aus
   der Mitte vresetzt werden
EN :This tool allows to add a Slot operation on a curved beam.
The slot is added at the center plane of the beam, or alternatively offsetted from that plane.

#End
#Type O
#NumBeamsReq 1
#NumPointsGrip 2
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
Unit(1,"mm");

double dBladeSize = U(100); // only used for visualization

PropDouble pOffset(0,0,T("|Offset from beam center|"));
PropDouble pThickness(1,U(14),T("|Slot blade thickness|"));

String arSingleDouble[]={T("|Single slot|"),T("|Double slot|")};
PropString pSingleDouble(1,arSingleDouble,T("|Slot thickness|"));

if (_bOnInsert) {
	_Beam.append(getBeam());
	_Pt0 = getPoint(T("|Select start point of slot path|"));
	_PtG.append( getPoint(T("|Select end point of slot path|")) );
	_PtG.append( getPoint(T("|Select point that determines the depth of the slot|")) );
	showDialog();
	return;
}

int bSingle = (pSingleDouble==arSingleDouble[0]);

// check running conditions
if (_PtG.length()<2 || _Beam0.bIsValid()==FALSE) {
	eraseInstance();
	return;
}

// some defines
Beam bm = _Beam0;
Vector3d vecXBm = bm.vecX();
Vector3d vecYBm = bm.vecY(); // normal to the curved contours
Vector3d vecZBm = bm.vecZ();
Point3d ptCenBm = bm.ptCen();
vecXBm.vis(ptCenBm);
vecZBm.vis(ptCenBm);

// position the points on the correct location, wrt the beam
_Pt0 -= (vecYBm.dotProduct(_Pt0-ptCenBm)+pOffset)*vecYBm;
_PtG[0] -= (vecYBm.dotProduct(_PtG[0]-ptCenBm)+pOffset)*vecYBm;
_PtG[1] -= (vecYBm.dotProduct(_PtG[1]-ptCenBm)+pOffset)*vecYBm;

// now we are sure that the 3 points are in one plane, with normal vecZBm
Point3d pt1 = _Pt0;
Point3d pt2 = _PtG[0];
Point3d ptD = _PtG[1];
Vector3d vecPath = pt2-pt1;
Vector3d vecPathNorm = vecPath; vecPathNorm.normalize();
double dPathLength = vecPath.length();
// make sure the vecDepth is perpendicular to vecPath, in direction of ptD
Vector3d vecDepth = vecPathNorm.crossProduct(ptD-pt1).crossProduct(vecPathNorm);
Vector3d vecDepthNorm = vecDepth; vecDepthNorm.normalize();
double dDepth = vecDepth.length();

Vector3d vecPlane = vecDepthNorm.crossProduct(vecPathNorm);

vecPathNorm.vis(pt1);
vecDepthNorm.vis(pt1);

if (bSingle) {
	Slot slt(pt1, vecPathNorm, vecPlane, vecDepthNorm, dPathLength, pThickness, dDepth,1,0,1);
	bm.addTool(slt);
}
else {
	Slot slt1(pt1, vecPathNorm, vecPlane, vecDepthNorm, dPathLength, pThickness, dDepth,1,1,1);
	bm.addTool(slt1);
	Slot slt2(pt1, vecPathNorm, vecPlane, vecDepthNorm, dPathLength, pThickness, dDepth,1,-1,1);
	bm.addTool(slt2);
}

// now the display representation
Display dp(-1);
if (_bOnDebug) {
	dp.draw(scriptName() ,pt1, vecPathNorm, vecDepthNorm, 1, 1);
}

PLine pl(vecPlane);
pl.addVertex(pt1);
pl.addVertex(pt1+ (dDepth-0.5*dBladeSize)*vecDepthNorm);
pl.addVertex(pt1+ dDepth*vecDepthNorm + 0.5*dBladeSize*vecPathNorm, 0.45);
pl.addVertex(pt2+ dDepth*vecDepthNorm - 0.5*dBladeSize*vecPathNorm);
pl.addVertex(pt2+ (dDepth-0.5*dBladeSize)*vecDepthNorm,0.45);
pl.addVertex(pt2);
pl.close();
dp.draw(pl);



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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`1-<)G"9<^B\_KTH`9NFD
MZXB'MR?\*``0IU(W'U;FD(DH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
MDIC"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!CRHAP
MS`'T[T`1F65A^[0+[O\`X"@!OE;CF1V?V/3\J0B0`*,``#T%`"T`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!)3&%`!0`4`%`!0`4`%`!0`4`%`!0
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
(`4`%`!0`_]D`
`

#End
