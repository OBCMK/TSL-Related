#Version 8
#BeginDescription
provided by hsbEcuador (SB).
v: 1.11 added display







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
PropDouble dTnD(0,U(60, 3),T("Depth tenon"));
PropDouble dTnW(1,U(40, 2),T("Width tenon"));
PropDouble dKeyD(2, U(20, 1),T( "Key depth"));
PropDouble dTol(3,U(0,0),T("Clearance"));

// pegs
String strList[] = {T( "Yes"), T("No")}; 
PropString strDrillMale (0,strList,T("Drill in male beam"), 0);
int bDrillMale = strDrillMale == T("Yes");

// pegs
PropDouble dPegDiam (6,U(10, .75), T("Peg diameter"));
PropDouble dPegOffsetX(7,U(20, 2), T("Peg offset X"));
PropDouble dPegOffsetY(8,U(0, 0),T( "Peg offset Y"));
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
double dKl = (ptBk-ptTk).length();

ptB.vis(4);
ptT.vis(5);
ptBk.vis(4);
ptTk.vis(5);

///////////////////////////////////////////////////////////////////////
// stretch male beam...
Cut ct(_Pt0+_Z1*(dTnD+dKeyD), _Z1);
_Beam0.addTool(ct, TRUE);

// add beamcuts
double dBcW = dMw - dTnW*0.55;
Vector3d vecTx = _Z1.crossProduct(_Y1);
vecTx.normalize();
BeamCut bc1(_Pt0+dKeyD*_Z1+dTnW*0.5*_Y1, vecTx, _Z1, _Y1, dTnL*3, dTnD*2,dBcW,0,1,1);
_Beam0.addTool(bc1);
BeamCut bc2(_Pt0+dKeyD*_Z1-dTnW*0.5*_Y1, -vecTx, _Z1, -_Y1, dTnL*3, dTnD*2,dBcW,0,1,1);
_Beam0.addTool(bc2);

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
Vector3d vecTy = _Z1.crossProduct(vecFx);
vecTy.normalize();
double dChl = (ptB-ptHm).length();
ChamferedLap cl(ptB, vecFx, vecTy,_Z1, dChl, dMw, dKeyD,1,0,1,_X0);
_Beam1.addTool(cl);
// mortise
Point3d ptTm =lnT.intersect(_Plf, dKeyD+dTnD+dTol);
double dMl = abs(vecFx.dotProduct(ptB-ptTm));
ChamferedLap cl2(ptB, vecFx, vecTy,_Z1, dMl, dTnW+dTol, dKeyD+dTnD+dTol,1,0,1,_X0);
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
Point3d ptDraw = _Pt0+_X0*(dTnD*0.5);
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
A0!6C6=H'_(MZ7_UZ1?\`H`K1I#"BBB@`KB*[>N(H`__9
`

#End
