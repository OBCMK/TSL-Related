#Version 8
#BeginDescription
provided by hsbEcuador (SB).
v: 1.11 add property for drill male and stretch female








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
String strList[] = {T( "Yes"), T("No")}; 
PropString strStretchFemale (0,strList,T("Stretch female beam"), 0);
int bStretchFemale = strStretchFemale == T("Yes");

PropDouble dTnD(0,U(60, 3),T("Depth tenon"));
PropDouble dTnW(1,U(40, 2),T("Width tenon"));
PropDouble dKeyD(2, U(20, 1),T( "Key depth"));
PropDouble dTol(3,U(0,0),T("Clearance"));

// pegs
PropString strDrillMale (1,strList,T("Drill in male beam"), 0);
int bDrillMale = strDrillMale == T("Yes");

// pegs
PropDouble dPegDiam (6,U(10, .75), T("Peg diameter"));
PropDouble dPegOffsetX(7,U(20, 2), T("Peg offset X"));
PropDouble dPegOffsetY(8,U(0, 0), T( "Peg offset Y"));
PropDouble dPegSp(9, U(20, 2), T("Peg spacing"));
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

// general stuff
double dMw=_Beam0.dD(_Y1);
double dMh = _Beam0.dD(_X1);
Vector3d vecMy = _Beam0.vecD(_Y1);
Vector3d vecMz = _Beam0.vecD(_X1);
Vector3d vecFx = _X1;
double dDp = _X0.dotProduct(_X1);
if (abs(dDp) <0.0001)
{
}
else
{
	if (vecFx.dotProduct(_X0) < 0)
		vecFx =-vecFx;
}

// check geometric conditions
if (_X0.isParallelTo(_X1))
{
	eraseInstance();
	return;
}
if (!vecMy.isParallelTo(_Y1))
{
	eraseInstance();
	return;
}

// calculate ptBot, ptTop
double dAngle = acos(dDp);
double dTnL = dMh;
if (dAngle != 0)
	dTnL /= sin(dAngle);
	

Point3d ptB = _Pt0-vecFx*dTnL*0.5;
Point3d ptT = _Pt0+vecFx*dTnL*0.5;
Line lnB(ptB, _X0);
Line lnT(ptT, _X0);
Point3d ptBk = lnB.intersect(_Plf, dKeyD);
Point3d ptTk =lnT.intersect(_Plf, dKeyD);
double dKl = (ptB-ptT).length();

ptB.vis(4);
ptT.vis(5);
ptBk.vis(4);
ptTk.vis(5);

///////////////////////////////////////////////////////////////////////
// stretch male beam...
Mortise tn (_Pt0+_Z1*dKeyD, _X1, _Y1, _Z1,  dTnL, dTnW, dTnD, 0,0,1, _kMaleEnd, _kNotRound);
_Beam0.addTool(tn, TRUE);

double dBcW = dMw - dTnW*0.55;
Vector3d vecTx = _Z1.crossProduct(_Y1);
vecTx.normalize();

// add housings...
Line lnm(ptBk+(ptTk-ptBk)*0.5, _Z1);
Point3d ptHm =lnm.intersect(_Plf, 0);
ptHm.vis(3);
double dHw= (dMw-dTnW)*0.5;
double dHl = dKeyD*1.4;
Point3d ptH1 = ptHm+dMw*0.5*_Y1+_Z1*dHl*0.5+vecFx*dKl*.3;
ptH1.vis(6);

House h1(ptH1, -vecTx, _Z1, -_Y1, dKl*.6, dHl,dHw,0,0,1, _kFemaleSide, _kNotRound);
_Beam0.addTool(h1);

ptH1 = ptHm-dMw*0.5*_Y1+_Z1*dHl*0.5+vecFx*dKl*.3;
House h2(ptH1, vecTx, _Z1, _Y1, dKl*.6, dHl,dHw,0,0,1, _kFemaleSide, _kNotRound);
_Beam0.addTool(h2);

///////////////////////////////////////////////////////////////////////
// female beam...
Cut ctf(ptT,vecFx);
//stretch female
if (bStretchFemale)
{
	_Beam1.addTool(ctf);
}

if (abs(dDp)>0.0001)
{
	_Beam0.addTool(ctf);
}

Vector3d vecTy = _Z1.crossProduct(vecFx);
vecTy.normalize();
double dChl = (ptB-ptHm).length();
ChamferedLap cl(ptB, vecFx, vecTy,_Z1, dChl, dMw, dKeyD,1,0,1,_X0);
_Beam1.addTool(cl);
// mortise
ChamferedLap cl2(ptB, vecFx, vecTy,_Z1, dKl, dTnW+dTol, dKeyD+dTnD+dTol,1,0,1,_X0);
_Beam1.addTool(cl2);

/////////////////////////////////////////////////////////
// pegs
if (iQtyPegs < 1) return;

Vector3d vecPS = vecFx;
Point3d ptP = ptHm+_Z1* dPegOffsetX + vecPS*dPegOffsetY;

double dPegL = dPegSp*(iQtyPegs-1)+dPegDiam;
int iExtraLen = iQtyPegs-2;
if (iExtraLen > 0) 
{
	dPegL += dPegDiam*iExtraLen;
}

Point3d ptS = ptP - vecPS*dPegL*0.5;
Point3d ptE = ptP + vecPS*dPegL*0.5;
ptS-= _Y1*dMw*0.51;

for (int i=0; i < iQtyPegs; i++) 
{
	Drill dr(ptS, ptS+_Y1*dMw*1.1, dPegDiam*0.5);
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
$T`?_V6@!
`

#End
