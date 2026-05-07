#Version 7
#BeginDescription
This tool allows to add a Slot operation on a curved beam. The slot is added at the center plane of the beam, or alternatively offsetted from that plane.
#End
#Type O
#NumBeamsReq 1
#NumPointsGrip 2
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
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

#End
