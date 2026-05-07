#Version 8
#BeginDescription
Can be used for non perpendicular connections
provided by hsbSOFT USA








#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
Unit(1,"inch");

PropDouble dTnDepth(1,U(100, 4),T("Depth tenon"));
PropDouble dTnWidth(2,U(50, 2),T("Width tenon"));
PropDouble dShoulderDepth(3, U(10, 0.5), T("Shoulder depth"));
String strFlip[] = {"Unflipped","Flipped"};
PropString propstrDir (0, strFlip, T("Lateral tenon offset dir"));
// tolerances
PropDouble dTolDepth(4, U(0 , 0), T("Tolerance depth"));

// pegs
String strList[] = {T( "Yes"), T("No")}; 
PropString strDrillMale (1,strList,T("Drill in male beam"), 0);
int bDrillMale = strDrillMale == T("Yes");

// pegs
PropDouble dPegDiam (5,U(10, .75), T("Peg diameter"));
PropDouble dPegOffsetX(6,U(20, 2), T("Peg offset X"));
PropDouble dPegOffsetY(7,U(0, 0),T( "Peg offset Y"));
PropDouble dPegSp(8, U(15, 2), T("Peg spacing"));
PropInt iQtyPegs(0, 2, T("Peg quantity"));

///////////////////////////////////////////////////////////////////////////////////////////////////////////
// on Insert
if (_bOnInsert) 
{
	showDialogOnce();
	Beam bm1 = getBeam("\n"+T("Select male beam"));
	if (!bm1.bIsValid()) {
		eraseInstance();
		return;
	}
	_Beam.append(bm1);
	bm1 = getBeam("\n"+T("Select female beam"));
	if (!bm1.bIsValid()) {
		eraseInstance();
		return;
	}
	_Beam.append(bm1);
	return;
}

// check if valid
if (_Beam.length() < 2)
{
	eraseInstance();
	return;
}

int iDir = 1;
if (propstrDir == "Flipped")
	iDir = -1;

/////////////////////////////////////////////////////////////
// define reference point (ptTenon )
Vector3d vecXDir = _X1; // direction in which reference point will be offset
if (vecXDir.dotProduct(_X0) > 0)
	vecXDir = -vecXDir;
vecXDir.vis(_Beam1.ptCen(), 5);

double dHeight = _H0;
double dWidth = _W0;
Vector3d vecPerp = _Z0;
double dDp1 = abs(_Z0.dotProduct(_Z1));
double dDp2 = abs(_Y0.dotProduct(_Z1));
if (dDp1 < dDp2) {
	dHeight = _W0;
	dWidth = _H0;
	vecPerp = _Y0;
}
// calc length of offset
double dDp =abs( _X0.dotProduct(vecXDir));
double dAngle = acos(dDp);
double dTnLength = dHeight; // length of contact surface
Cut cutTn2(_Pt0+_Z1*dTnDepth, _Z1);
if (dDp != 0) { // not required if beams are perpendicular
	dTnLength = (dHeight )/sin(dAngle);
	// add end cut to tenon beam
	Point3d pt = _Pt0-vecXDir*dTnLength *0.5;
	Cut cutTn(pt, -vecXDir);
	_Beam0.addTool(cutTn, TRUE);
	// limit tenon depth
	_Beam0.addTool(cutTn2, FALSE);
}
else {
	_Beam0.addTool(cutTn2, TRUE);// limit tenon length // in case beams are perp. add end cut
	reportMessage("\n"+T("Beams cannot be perpendicular to each other"));
	return;
}

// define reference point for tenon
Point3d ptTenon = _Pt0+vecXDir*dTnLength *0.5;
//ptTenon .vis(1);


// define tenon Y Dir
Vector3d vecTnYn = _Y1*iDir;
//vecTnYn.vis(ptTenon, 1);
Point3d ppp = ptTenon+vecTnYn*dHeight*0.5;


// offset lateraly
ptTenon += (dWidth*0.5-dTnWidth)*vecTnYn;
//ptTenon .vis(2);

// calc rotation angle
double dRotAngle = 0;
dRotAngle = atan(dShoulderDepth/dTnLength);
// rotate tenon axisis
Vector3d vecTnZ = _Z1;
//_Z1.vis(_Pt0, 3);
//_Y1.vis(_Pt0, 3);

vecTnZ = vecTnZ.rotateBy(dRotAngle, _Y1);
if (vecTnZ.dotProduct(vecXDir) < 0) {
	vecTnZ = _Z1.rotateBy(dRotAngle, -_Y1);
}

//vecTnZ.vis(_Pt0, 4);

Vector3d vecTnX = vecTnYn.crossProduct(vecTnZ);
//vecTnX.vis(_Pt0, 1);

//_Z1.vis(_Pt0, 3);
//_Y1.vis(_Pt0, 2);

int iXFlag = 1;
if (vecXDir.dotProduct(vecTnX)  < 0)
	iXFlag *= -1;
// start beamcut outside of beam (in case beam are perp).
Point3d ptBc = ptTenon;// - vecTnX*2;
// define beamcut to cut tenon beam
BeamCut bc1 (ptBc,  vecTnX,  vecTnYn, vecTnZ,
  dHeight *5, (dWidth-dTnWidth)*1.1, dTnDepth*2, 
			-1*iXFlag,-1,1);
_Beam0.addTool(bc1);

//////////////////////////////////////////////////////////////////////////////////////
// handle female beam
//////////////////////////////////////////////////////////////////////////////////////
// define pline for shoulder cutout
Point3d pta = ptTenon-vecXDir*dTnLength;
Point3d ptb = pta+_Z1*dShoulderDepth;

// make CNC for female shoulder cutout
Line l1 (ptTenon,  ptb);
Vector3d vecHX = ptb-ptTenon;
vecHX.normalize();
vecPerp = vecHX .crossProduct(vecTnYn);
vecPerp.normalize();
if (vecPerp.dotProduct(_X0) <0)
	vecPerp = -vecPerp;
vecPerp.vis(ptb, 1);
vecHX.vis(ptb, 1);
vecTnYn.vis(_Pt0,5);
Line l2 (pta, vecPerp);
Plane pldummy(ptb, vecPerp);
Point3d ptH = l2.intersect(pldummy,0);
//ptH.vis(3);
Vector3d vecHZ =  vecPerp.crossProduct(vecHX);
double dLen =(ptTenon-ptH).length();
//vecHZ .vis(_Pt0,3);
// define housing
//ptTenon .vis(2);
_Y1.vis(ptTenon, 4);
//House ht (ptTenon, vecPerp, vecHX, vecHZ, dLen, dLen, _Beam0.dD(_Y1)*1.1, -1,1,-1*iDir);
double dBeamWidth = _Beam0.dD(_Y1);

Vector3d vecAn =_Beam1.ptCen() -  _Pt0;

vecAn = _Y1*_Y1.dotProduct(vecAn);
if (vecAn.length() < 0.01) // in case both ptCen lie on same plane
	vecAn = _Y1;
vecAn .normalize();
vecAn.vis(_Pt0, 3);
Point3d ptHouse = ptTenon -vecAn *dBeamWidth*0.5;
// offset lateraly
ptHouse -= (dWidth*0.5-dTnWidth)*vecTnYn;

ptHouse.vis(2);
House ht (ptHouse, vecPerp, vecHX,vecAn, dLen, dLen, dBeamWidth, -1,1,1);
ht.setDoSolid(FALSE);
_Beam1.addTool(ht, FALSE);

// calculate bisecting vector
Vector3d vecCh2 = vecXDir+_X0;
Vector3d vecBis = vecHZ.crossProduct(vecCh2);
//vecBis .vis(ptb, 6);

// add cut to tenon beam
Cut bisectCut(pta, vecBis);
_Beam0.addTool(bisectCut, FALSE);

// calculate two end tenon points
Plane plRef (_Pt0+_Z1*dTnDepth, _Z1);
Line lt1 (ptTenon, _X0);
Line lt2 (pta, vecCh2);
Point3d ptT1 =lt1.intersect(plRef,0);
Point3d ptT2 =lt2.intersect(plRef,0);
//ptT1.vis(1);
//ptT2.vis(2);

Vector3d vecMid = ptT2 - ptT1;
vecMid = vecXDir*vecXDir.dotProduct(vecMid)*0.5;
//vecMid.vis(ptT1,5);
Point3d ptAA = ptT1+vecMid;
Vector3d vecAA = vecXDir*vecXDir.dotProduct(ptAA-ptTenon);

double dDe = Unit(5, "mm");
ChamferedLap chl(ptTenon, -vecXDir, vecTnYn, _Z1, vecAA.length()+dDe, dTnWidth, dTnDepth+dTolDepth, 1,1,1, _X0);
_Beam1.addTool(chl, FALSE);

ptAA = ptT2-vecMid;
vecAA = vecXDir*vecXDir.dotProduct(ptAA-pta);

//pta.vis(2);
//(vecXDir).vis(pta,2);
ChamferedLap chl2(pta, vecXDir, vecTnYn, _Z1, vecAA.length()+dDe, dTnWidth, dTnDepth+dTolDepth, 1,1,1, vecCh2);
_Beam1.addTool(chl2, FALSE);

// make body substract
Plane plRefa (_Pt0+_Z1* dShoulderDepth, _Z1);
Line lt2a (pta, vecCh2);
Point3d ptc =lt2a.intersect(plRefa,0);

PLine pline(ptTenon, pta, ptc);
Body bd (pline, _Y1*iDir*(dWidth-dTnWidth), -1);
SolidSubtract sosu(bd);

_Beam1.addTool(sosu); // cleanup the solid




//////////////////////////////////////////////////////////////////////////////
// pegs
//////////////////////////////////////////////////////////////////////////////
if (iQtyPegs < 1) return;

Vector3d vecPS = vecXDir ;


Point3d ptP = _Pt0+_Z1* dPegOffsetX + vecPS*dPegOffsetY;
//ptP.vis(1);

double dPegL = dPegSp*(iQtyPegs-1)+dPegDiam;
int iExtraLen = iQtyPegs-2;
if (iExtraLen > 0) {
	dPegL += dPegDiam*iExtraLen;
}

Point3d ptS = ptP - vecPS*dPegL*0.5;
Point3d ptE = ptP + vecPS*dPegL*0.5;
//ptE.vis(5);

double dBeamW =  _Beam0.dD(_Y1);
ptS-= _Y1*dBeamW*0.51;
//ptS.vis(1);
for (int i=0; i < iQtyPegs; i++) {
	Drill dr(ptS, ptS+_Y1*dBeamW*1.2, dPegDiam*0.5);
	_Beam1.addTool(dr);
	if (bDrillMale)
	{
		_Beam0.addTool(dr);
	}
	ptS+= vecPS*(dPegDiam+dPegSp);
}

//display something
double dSize = Unit(25, "mm");
Point3d ptDraw = _Pt0+_X0*(dTnDepth*0.5);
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
;<*`)`:=FHQ2B@"3-+FHZ<*`)`:,TP44`?__9
`

#End
