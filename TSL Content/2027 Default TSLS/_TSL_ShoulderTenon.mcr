#Version 8
#BeginDescription
Is to be used for perpendicular T-connections.
v1.1: added clearances for tenon
v1.11: added Prop Drill male beam
provided by hsbSOFT LLC (SB)






#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 11
#KeyWords 
#BeginContents
Unit(1,"inch"); // use inch as unit in U() function from now on

PropDouble dHd (0,U(25, 1), T("housing depth"));
String strList[] = {T( "Unflipped"), T("Flipped")}; 
PropString strDirUi (0,strList,T("Direction"), 0);
int iDir = 1;
if (strDirUi == T("Flipped"))
	iDir = -1;
// tenon properties
PropDouble dTnD(1,U(50, 4), T("Tenon depth"));
PropDouble dTnW (2,U(35, 2), T("Tenon width"));
PropDouble dTnOt(3, U(15, .75), T("Tenon offset top"));
PropDouble dTnOb(4, U(15, .8125), T("Tenon offset bottom"));
PropDouble dTnO(5, 0, T("Lateral tenon offset"));

// tol tenons...
PropDouble dTolTnD(11,U(0, 0), T("Clearance tenon depth"));
PropDouble dTolTnW(12,U(0, 0), T("Clearance tenon width"));
PropDouble dTolTnH(13,U(0, 0), T("Clearance tenon height"));

// pegs
String strListYN[] = {T( "Yes"), T("No")}; 
PropString strDrillMale (1,strListYN,T("Drill in male beam"), 0);
int bDrillMale = strDrillMale == T("Yes");

// pegs
PropDouble dPegDiam (6,U(10, .75), T("Peg diameter"));
PropDouble dPegOffsetX(7,U(20, 2), T("Peg offset X"));
PropDouble dPegOffsetY(8,U(0, 0),T( "Peg offset Y"));
PropDouble dPegSp(9, U(15, 2), T("Peg spacing"));
PropInt iQtyPegs(0, 2, T("Peg quantity"));
PropDouble dTol(10,U(0, 0), T("Tolerance"));

if (_bOnInsert) {
	showDialogOnce();
	_Beam.append(getBeam(T("Select male beam")));
	_Beam.append(getBeam(T("Select female beam")));
	return;
}

// check if valid
if (_Beam.length() < 2)
{
	eraseInstance();
	return;
}

double dSw = U(6, "mm"); // saw width in mm
/////////////////////////////////////////////////////////////////////////////////////////////////////////////
// model male beam

// end cut
Cut endcut (_Pt0+_Z1*dTnD, _Z1);
_Beam0.addTool(endcut, TRUE);

double dDp = abs(_X0.dotProduct(_X1));
if (dDp > 0.0001){
	reportMessage("\n"+T("Only allowed for perpendicular T connections"));
	eraseInstance();
	return;
}

Vector3d vecX = _X1;
if (vecX.dotProduct(_ZW) < 0)
	vecX = -vecX;
vecX *= iDir;
double dMh =  _Beam0.dD(vecX);
Point3d ptT = _Pt0+vecX*dMh*0.5;
Point3d ptB = _Pt0-vecX*dMh*0.5+_Z1*dHd;
Vector3d vecSlope = ptB - ptT;
double dSlLen = vecSlope.length();
vecSlope.normalize();
Vector3d vecSlopePerp = _Y1.crossProduct(vecSlope);
vecSlopePerp.normalize();
if (vecSlopePerp.dotProduct(_Z1) > 0)
	vecSlopePerp = -vecSlopePerp;

// define BeamCuts to model tenon
Point3d ptBc = ptT+_Y1*dTnO;
Point3d ptBc1 = ptBc+_Y1*dTnW*0.5;
Vector3d vecTz = vecSlope.crossProduct(_Y1);
vecTz.normalize();
if (vecTz.dotProduct(_Z1) < 0)
	vecTz = -vecTz;
Vector3d vecTx = _Y1.crossProduct(vecTz);
vecTx.normalize();
BeamCut bc(ptBc1+vecSlope*dSlLen*0.5, vecTx, _Y1, vecTz, dSlLen*4, _W1, _W1,0,1,1);
_Beam0.addTool(bc);


ptBc1 = ptBc-_Y1*dTnW*0.5;
BeamCut bc2(ptBc1+vecSlope*dSlLen*0.5, -vecTx, -_Y1, vecTz, dSlLen*4, _W1, _W1,0,1,1);
_Beam0.addTool(bc2);

// remove top and bottom offset
Line ln(ptT, vecSlope);
Plane plH3(ptT, vecSlopePerp);
if (dTnOt > 0) {
// top
	Plane plH1(ptT-vecX*dTnOt, _X1);

	Point3d ptA = ln.intersect(plH1, 0);
	PLine pl1(_Y1);
	pl1.addVertex(ptT+vecX*_W1);
	pl1.addVertex(ptT);
	pl1.addVertex(ptA);
	pl1.addVertex(ptA+_Z1*dTnD*2);
	pl1.addVertex(ptA+_Z1*dTnD*2+vecX*_W1);
	Body bd1(pl1, _Y1*_W1*4, 0);
	SolidSubtract sosu(bd1);
	_Beam0.addTool(sosu);

	// do CNC
	vecTz = (-vecSlope).crossProduct(-vecSlopePerp);
	vecTz.normalize();
	BeamCut bcT(ptA, -vecSlope, -vecSlopePerp, vecTz, dSlLen*1.5, dHd*2, _W1*2, 1,1,0);
//	bcT.cuttingBody().vis(1);
	bcT.setDoSolid(FALSE);
	_Beam0.addTool(bcT);

	vecTz = (vecX).crossProduct(_Z1);
	vecTz.normalize();
	BeamCut bcT2(ptA, vecX, _Z1, vecTz, dSlLen*1.5, dTnD*2, _W1*2, 1,1,0);
	bcT2.setDoSolid(FALSE);
	_Beam0.addTool(bcT2);
}
if (dTnOb > 0) {
// bottom
	Plane plH2(ptB+vecX*dTnOb, vecX);
	Point3d ptA2 = ln.intersect(plH2, 0);
	PLine pl2(_Y1);
	pl2.addVertex(ptB-vecX*_W1);
	pl2.addVertex(ptB);
	pl2.addVertex(ptA2);
	pl2.addVertex(ptA2+_Z1*dTnD*2);
	pl2.addVertex(ptA2+_Z1*dTnD*2-vecX*_W1);
	Body bd2(pl2, _Y1*_W1*4, 0);
	SolidSubtract sosu2(bd2);
	_Beam0.addTool(sosu2);

	vecTz = (-vecX).crossProduct(_Z1);
	vecTz.normalize();
	BeamCut bcB(ptB+vecX*dTnOb, -vecX, _Z1, vecTz, dSlLen*1.5, dTnD*2, _W1*2, 1,1,0);
	bcB.setDoSolid(FALSE);
	_Beam0.addTool(bcB);

	// do CNC
	Point3d ptT1 = ptB - vecSlopePerp*dSw;
	Line lnB(ptT1, vecSlope);
	Point3d ptSc = lnB.intersect(plH2, 0);
	Point3d ptSc2 = lnB.intersect(plH2, -dTnOb);
	Vector3d vecTy = (-vecSlope).crossProduct(vecSlopePerp);
	vecTy.normalize();
	ptSc.vis(1);
	Vector3d vecSaw = ptSc-ptSc2;
	Vector3d vecSawNrml = vecSaw.crossProduct(_Y1);
	if (vecSawNrml.dotProduct(_Z1) > 0)
		vecSawNrml = -vecSawNrml;
	vecSawNrml.vis(ptSc, 5);
	vecSawNrml.normalize();
	HalfCut hc1(ptSc+vecSawNrml*dSw, -vecSawNrml ,vecSaw, FALSE);
	_Beam0.addTool(hc1);

	Body sawcut(ptSc2, vecSlopePerp, vecTy , -vecSlope, dSw, _W1, (ptSc2-ptSc).length(),1,0,1);
	sawcut.vis(40);	
}


/////////////////////////////////////////////////////////////////////////////////////////////////////////////
// model female beam
Mortise mort(_Pt0+_Y1*dTnO+vecX*(dTnOb-dTnOt)*0.5, _X1,_Y1, _Z1, dMh-(dTnOt+dTnOb)+dTolTnH, dTnW+dTolTnW, dTnD+dTolTnD,0,0,1,_kFemaleSide, _kNotRound);
_Beam1.addTool(mort);
// cnc housing
Line lnb(_Pt0-vecX*dMh*0.5, vecSlopePerp);
Point3d ptBcF = lnb.intersect(plH3, 0);
vecTz = (-vecSlope).crossProduct(vecSlopePerp);
vecTz.normalize();
BeamCut bcF(ptBcF,  -vecSlope, vecSlopePerp, vecTz, dSlLen*1.5, dHd*2, _W1*2, 1,1,0);
bc.setDoSolid(FALSE);
_Beam1.addTool(bcF);

// add small saw cut
Point3d ptT1 =_Pt0-vecX*(dMh*0.5-dSw); 
Line lnB(ptT1, _Z1);
Point3d ptSc = lnB.intersect(plH3, 0);
Vector3d vecTy = _Z1.crossProduct(-vecX);
vecTy.normalize();
//Body sawcut(ptT1, - vecX, vecTy , _Z1, dSw, _W1, (ptT1-ptSc).length(),1,0,1);
//sawcut.vis(5);
//ptSc.vis(1);

HalfCut hc1(ptSc-vecX*dSw, vecX,_Z1, FALSE);
_Beam1.addTool(hc1);

// housing
PLine pl(_Y1);
pl.addVertex(ptT-_Z1*_W1);
pl.addVertex(ptT);
pl.addVertex(ptB);
pl.addVertex(ptB-_Z1*_W1);

Body bd(pl, _Y1*_W1*4, 0);
SolidSubtract sosu(bd);
_Beam1.addTool(sosu);


//////////////////////////////////////////////////////////////////////////////
// pegs
//////////////////////////////////////////////////////////////////////////////
if (iQtyPegs < 1) return;

Vector3d vecPS = vecX;

Point3d ptP = _Pt0+_Z1* dPegOffsetX + vecPS*dPegOffsetY;

double dPegL = dPegSp*(iQtyPegs-1)+dPegDiam;
int iExtraLen = iQtyPegs-2;
if (iExtraLen > 0) {
	dPegL += dPegDiam*iExtraLen;
}

Point3d ptS = ptP - vecPS*dPegL*0.5;
Point3d ptE = ptP + vecPS*dPegL*0.5;

double dBeamW =  _Beam0.dD(_Y1);
ptS-= _Y1*dBeamW*0.51;
for (int i=0; i < iQtyPegs; i++) {
	Drill dr(ptS, ptS+_Y1*dBeamW*1.1, dPegDiam*0.5);
	_Beam1.addTool(dr);
	if (bDrillMale)
	{
		_Beam0.addTool(dr);
	}

	ptS+= vecPS*(dPegDiam+dPegSp);
}

//Display something
double dSize = Unit(25, "mm");
Point3d ptDraw = _Pt0+_X0*(dTnD*0.5);//ptBc-vecTx*(((dPSp+dPegDiam)*(dPQty-1))/2);
Display dspl (-1);
PLine pl1(_ZW);
PLine pl2(_ZW);
pl1.addVertex(ptDraw+_X1*dSize);
pl1.addVertex(ptDraw-_X1*dSize);
pl2.addVertex(ptDraw-_X0*dSize);
pl2.addVertex(ptDraw+_X0*dSize);
dspl.draw(pl1);
dspl.draw(pl2);

#End
#BeginThumbnail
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
%**`/_]D#
`

#End
