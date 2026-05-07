#Version 8
#BeginDescription






#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
// KR: 24-5-06: bugfix, added the _Pt0 to the _bOnInsert part.
// AV: 18-12-17: Adding second ring operation

PropDouble dCutDepth(0, U(50, 3.2), T("Cut depth (A)"));
PropDouble dCutLength(1, U(100, 4.6), T("Cut length (B)"));
PropDouble dMidSegWidth(2,U(20, 1.5), T("Mid segment width (C)"));

String sX2[]={ T("Rounded"), T("Squared")};
PropString sMode (0,sX2,T("Mode"));
int iMode = sX2.find(sMode );

PropDouble dDrillRadius(3, U(25, 1.625), T("Depth (D)"));
double dDrillOffset = 0;
if (iMode == 0) {
	PropDouble dDrillOffsetOPM(4, U(12, 0.5), T("Drill offset"));
	dDrillOffset = dDrillOffsetOPM;
}
PropDouble dSecondRingOffset(5, U(0, 0), T("Second ring offset (E)"));

if (_bOnInsert) {
	showDialogOnce();
	_Beam.append(getBeam(T("|Select beam|")));
	_Pt0 = getPoint(T("|Select insertion point|"));
	return;
}

// define end cut
Cut endCut (_Pt0, _X0);
_Beam0.addTool(endCut, TRUE);

if (dCutDepth == 0) {
	reportMessage(T("Invalid input in truss profile"));
	return;
}

// calcnormal
//calc angle
double dAngle = atan(dCutLength/dCutDepth);
Vector3d vecNrml = _Z0;
vecNrml = vecNrml.rotateBy(90-dAngle , _Y0);

// define main plane
Plane pln (_Pt0, _X0);

double dDrillLen = _H0;
if (_W0 > _H0)
	dDrillLen = _W0;
dDrillLen*=1.1;

double dBcLen = dDrillRadius/cos(45);
dBcLen*=1.05;

double dBcOffset = dDrillRadius;
if (iMode == 0)  // rounded
	dBcOffset = sqrt( (dDrillRadius*dDrillRadius) - (dDrillOffset*dDrillOffset));


// define lateral cuts
for (int i=0; i < 4; i++) {
Vector3d vecCut = vecNrml.projectVector(pln);
vecCut.normalize();

double dHorW = _W0; // height or width
if (vecCut.isParallelTo(_Z0))
	dHorW  = _H0;

Point3d pt = _Pt0+vecCut*(dHorW *0.5-dCutDepth);
//pt.vis(3);
vecCut.vis(pt,2);

Cut cutS(pt, vecNrml);
_Beam0.addTool(cutS, FALSE);
vecNrml = vecNrml.rotateBy(90, _X0);
vecNrml.vis(pt);
//vecCut.vis(pt,2);
Vector3d vecPerp = _X0.crossProduct(vecCut);
vecPerp.normalize();

	if (iMode == 0) { // rounded
	Point3d ptDrill = _Pt0-_X0*(dCutLength+dMidSegWidth+dBcOffset );
	ptDrill += vecCut*(dHorW *0.5+dDrillOffset);
	ptDrill -= vecPerp*dDrillLen*0.5;

	Drill drill (ptDrill, ptDrill+vecPerp*dDrillLen, dDrillRadius);
	_Beam0.addTool(drill);
	
	if (dSecondRingOffset>0){	
		Drill drill2 (ptDrill-_X0*dSecondRingOffset, ptDrill+vecPerp*dDrillLen, dDrillRadius);
		_Beam0.addTool(drill2);
	}
	}
	else { // squared
	Vector3d vecBc = vecCut.rotateBy(45, vecPerp);
	vecBc.vis(pt, 4);
	Vector3d vecBcPerp=vecCut.rotateBy(-45,vecPerp);
	vecBcPerp.vis(pt, 6);

	Point3d ptBc = _Pt0-_X0*(dCutLength+dMidSegWidth+dBcOffset );
	ptBc += vecCut*((dHorW*0.5)-dDrillRadius);
	ptBc.vis(2);
	
	BeamCut bc(ptBc, vecPerp, vecBc, vecBcPerp, dDrillLen, dBcLen , dBcLen , 0,1,1);
	_Beam0.addTool(bc);
	
	if (dSecondRingOffset>0){	
		BeamCut bc2(ptBc-_X0*dSecondRingOffset, vecPerp, vecBc, vecBcPerp, dDrillLen, dBcLen , dBcLen , 0,1,1);
		_Beam0.addTool(bc2);
	}
	
	}
}







#End
#BeginThumbnail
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
1`DS3LU&*6@"3-+FHZ6@#_]D-
`

#End
