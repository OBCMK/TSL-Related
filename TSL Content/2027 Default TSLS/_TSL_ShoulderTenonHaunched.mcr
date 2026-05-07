#Version 8
#BeginDescription
Is to be used for perpendicular T-connections

provided by hsbSOFT LLC.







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
Unit(1,"inch"); // use inch as unit in U() function from now on

PropDouble dD (0,U(25, 2), T("housing depth"));
String strList[] = {T( "Unflipped"), T("Flipped")}; 
PropString strDirUi (0,strList,T("Direction"), 0);
int iDir = 1;
if (strDirUi == T("Flipped"))
	iDir = -1;
PropString strHaunchDirUi (1,strList,T("Haunch direction"), 0);
int iDirHaunch = 1;
if (strHaunchDirUi == T("Flipped"))
	iDirHaunch = -1;



// tenon properties
PropDouble dTnDepth (1,U(50, 5), T("Tenon depth"));
PropDouble dTnW (2,U(35, 3), T("Tenon width"));

// pegs
String strListYN[] = {T( "Yes"), T("No")}; 
PropString strDrillMale (2,strListYN,T("Drill in male beam"), 0);
int bDrillMale = strDrillMale == T("Yes");

// pegs
PropDouble dPegDiam (3,U(10, .75), T("Peg diameter"));
PropDouble dPegOffsetX(4,U(20, 2), T("Peg offset X"));
PropDouble dPegOffsetY(5,0,T( "Peg offset Y"));
PropDouble dPegSp(6, U(15, 2), T("Peg spacing"));
PropInt iQtyPegs(0, 2, T("Peg quantity"));
PropDouble dTol(7,0, T("Tolerance"));   

if (_bOnInsert) {
	showDialogOnce();
	_Beam.append(getBeam(T("Select male beam")));
	_Beam.append(getBeam(T("Select female beam")));
	return;
}


///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// model male beam
if (dD == 0) {
	Cut endcut (_Pt0, _Z1);
	_Beam0.addTool(endcut, TRUE);
	return;
}

// stretch
Cut cut1 (_Pt0+_Z1*dTnDepth, _Z1);
_Beam0.addTool(cut1, TRUE);

double dMh = _Beam0.dD(_X1);
double dMw = _Beam0.dD(_Y1);

// slope vector for beamcut
Vector3d vecMz = _X1*iDirHaunch;
Point3d ptTop = _Pt0+vecMz*dMh*0.5;
Point3d ptBottom = _Pt0-vecMz*dMh*0.5+_Z1*dD;
Vector3d vecSlope = ptBottom-ptTop;
double dPHLen = vecSlope.length(); // length of parallel housing
vecSlope.normalize();
vecSlope.vis(ptTop, 1);
Vector3d vecMy = _Y1*iDir;
vecMy.vis(_Pt0, 1);

// add straight beamcut to male
double dBcW = 0.5*(dMw-dTnW);
Vector3d vecTx = _Z1.crossProduct(vecMy);
vecTx.normalize();
Point3d ptBc = _Pt0-vecMy*dMw*0.5;
BeamCut bc(ptBc, vecTx, vecMy, _Z1, dMh*1.1, dBcW, dTnDepth, 0,1,1);
_Beam0.addTool(bc);
 
// add sloped beamcut
ptBc = ptTop+vecMy*(dMw*0.5-dBcW*0.5);
Vector3d vecTz = vecSlope.crossProduct(-vecMy);
vecTz.normalize();
if (vecTz.dotProduct(_X0) < 0)
	vecTz =-vecTz;
Vector3d vecTy = vecTz.crossProduct(vecSlope);
vecTy.normalize();
BeamCut bcs(ptBc, vecSlope, vecTy, vecTz, dMh*3, dBcW, dTnDepth, 0,0,1);
_Beam0.addTool(bcs);


///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// handle female beam

// making the housing is a bit tricky
// choice 1: use a parallel housing from the side
// choice 2: use a 5 axis housing if the housing is embedded in female beam

// can we use choice 1?
Point3d ptTest = ptTop + vecMy*dMw*0.5;
Plane plSnap(_Ptc+vecMy*_W1*0.5, vecMy);
Point3d pt2 = ptTest.projectPoint(plSnap, 0);
Vector3d vecTest = ptTest - pt2;
int bUseParHousing = FALSE;
if (vecTest.length() < 0.0001) {
	bUseParHousing = TRUE;
}
else if (vecTest.dotProduct(vecMy)  > 0){
	bUseParHousing = TRUE;
}

// we know which approach to take
if (bUseParHousing) {
	Point3d ptChL = ptBottom+ vecMy*dMw*0.5 - vecSlope*dPHLen*0.5;
	vecTx = (-_Z1).crossProduct(-vecMy);
	vecTx.normalize();
	Vector3d vecPx = vecSlope;
	if (vecSlope.dotProduct(vecTx) < 0)
		vecPx	= -vecPx;
	vecPx.vis(ptBottom, 40);

	ParHouse chl(ptChL, vecPx, -_Z1, -vecMy, dPHLen, dD, dBcW, 0,1,1);
	_Beam1.addTool(chl);
}
else { // use housing
	// cut out sloped housing
	Vector3d vecHz = vecSlope.crossProduct(vecMy);
	vecHz.normalize();
	if (vecHz.dotProduct(_Z1) < 0)	
		vecHz = -vecHz;
	Plane plS(ptTop, vecHz); // sloped plane
	Line lh(ptBottom - _Z1*dD, vecHz);
	Point3d ptH = lh.intersect(plS,0);
	double dHLen = (ptH-ptTop).length();
	double dHD = (ptH-(ptBottom-_Z1*dD)).length();
	ptH.vis(4);
	vecTx = vecMy.crossProduct(vecHz);
	vecTx.normalize();
	ptH = ptBottom - _Z1*dD + vecMy*(dTnW+dBcW)*0.5;
	ptH -= vecSlope*dHLen *0.5;
	ptH.vis(3);
	House hf(ptH, vecTx, vecMy,vecHz, dHLen, dBcW, dHD, 0, 0,1, _kFemaleSide, _kNotRound);
	hf.setDoSolid(FALSE);
	_Beam1.addTool(hf);

	CncMessage msg(T("Minor chamfering on housing necessary"), _kHundegger);
	_Beam1.addTool(msg);
	
	PLine pl(vecMy);
	Point3d pt = ptTop + vecMy*(dTnW*0.5);
	pl.addVertex(pt);
 	pt -= vecMz*dMh - _Z1*dD;
	pl.addVertex(pt);
	pt -= _Z1*dD*2;
	pl.addVertex(pt);
	Body bd(pl, vecMy*dBcW);
	//bd.vis(5);
	SolidSubtract sosu(bd);
	_Beam1.addTool(sosu);
}

// make mortise
Mortise mr (_Pt0, _X1, _Y1, _Z1, dMh, dTnW+dTol, dTnDepth, 0,0,1, _kFemaleSide, _kNotRound);
_Beam1.addTool(mr, FALSE);



//////////////////////////////////////////////////////////////////////////////
// pegs
//////////////////////////////////////////////////////////////////////////////
if (iQtyPegs < 1) return;

Vector3d vecPS = _X1;
if (vecPS.dotProduct(vecSlope) < 0)
	vecPS = -vecPS;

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
	Drill dr(ptS, ptS+_Y1*dBeamW*1.1, dPegDiam*0.5);
	_Beam1.addTool(dr);
	if (bDrillMale)
	{
		_Beam0.addTool(dr);
	}
		
	ptS+= vecPS*(dPegDiam+dPegSp);
}

//////////////////////////////////////////////////////////////////////////////////////
PLine plTSL;
plTSL.addVertex(_Pt0+_X0*dTnDepth*.25);
plTSL.addVertex(_Pt0+_X0*dTnDepth*.75);
PLine plTSL2;
plTSL2.addVertex(_Pt0+_X0*dTnDepth*.5+_X1*dTnDepth*.25);
plTSL2.addVertex(_Pt0+_X0*dTnDepth*.5-_X1*dTnDepth*.25);

Display disp(-1);
disp.draw(plTSL);
disp.draw(plTSL2);

_Pt0.vis();


#End
#BeginThumbnail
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
0(#2YJ.G"@!^:7-,%%`'_V8:H
`

#End
