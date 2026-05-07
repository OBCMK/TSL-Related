#Version 8
#BeginDescription
v1.1: 19-may-08: sb: bugfix with divide by 0
provided by hsbSOFT LLC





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
PropDouble dTnD(0,U(40,4), T("Tenon depth"));
PropDouble dTnH(1,U(10,.5),T( "Housing depth"));
PropDouble dTnW(2,U(49,1.5), T("Tenon width"));

///
PropInt iQtyPegs(0, 2,T( "Qty pegs"));
// pegs
PropDouble dPegDiam (3,U(10, .75), T("Peg diameter"));
PropDouble dPegOffsetX(4,U(20, 2), T("Peg offset X"));
PropDouble dPegOffsetY(5,0,T( "Peg offset Y"));
PropDouble dPegSp(6, U(15, 2), T("Peg spacing"));

if (_bOnInsert) {
	showDialogOnce();
	_Beam.append( getBeam(T("Select male beam")) );
	_Beam.append( getBeam(T("Select female beam")) );
	return;
}

if (_Beam.length() < 2) return;

Point3d ptCut = _Pt0+_Z1*(dTnD+dTnH);
_Z1.vis(_Pt0, 1);
ptCut.vis(2);

Cut ct (ptCut, _Z1);
_Beam0.addTool(ct, TRUE);

// cut out tenon
double dMW = _Beam0.dD(_Y1);
double dMH = _Beam0.dD(_X1);

BeamCut bc1(_Pt0+_Z1*dTnH + _Y1*dTnW*0.5, _X1, _Y1, _Z1, U(2000, 60), dMW, dTnD*1.1, 0, 1, 1);
_Beam0.addTool(bc1);

BeamCut bc2(_Pt0+_Z1*dTnH - _Y1*dTnW*0.5, _X1, _Y1, _Z1, U(2000, 60), dMW, dTnD*1.1, 0, -1, 1);
_Beam0.addTool(bc2);

Vector3d vecX1 = _X1;
if (vecX1.dotProduct(_X0) < 0)
	vecX1 = -vecX1;

Vector3d vecY0 = _Beam0.vecD(vecX1);
vecY0.vis(_Pt0, 3);

// handle female beam
double dDp =abs( _X0.dotProduct(vecX1));
double dAngle = acos(dDp);
double dConL = dMH;
if (sin(dAngle) != 0)
	dConL /= sin(dAngle);
Point3d pt = _Pt0+vecX1*dConL*0.5;
pt.vis(5);
Cut ct2(pt , vecX1);
_Beam0.addTool(ct2, FALSE);

// define reference for female beams
Point3d ptCh =  _Pt0-vecX1*dConL*0.5;
ptCh.vis(4);
Vector3d vecChY = _Z1.crossProduct(vecX1);
vecChY.normalize();
ChamferedLap chl1(ptCh, vecX1, vecChY, _Z1, dConL, dMW, dTnH, 1,0,1,_X0);
_Beam1.addTool(chl1);
ChamferedLap chl2(ptCh, vecX1, vecChY, _Z1, dConL, dTnW, dTnH+dTnD, 1,0,1,_X0);
_Beam1.addTool(chl2);


//////////////////////////////////////////////////////////////////////////////
// pegs
//////////////////////////////////////////////////////////////////////////////
if (iQtyPegs < 1) return;

Vector3d vecPS = vecX1 ;


Point3d ptP = _Pt0+_Z1* dPegOffsetX + vecPS*dPegOffsetY;
ptP.vis(1);

double dPegL = dPegSp*(iQtyPegs-1)+dPegDiam;
int iExtraLen = iQtyPegs-2;
if (iExtraLen > 0) {
	dPegL += dPegDiam*iExtraLen;
}

Point3d ptS = ptP - vecPS*dPegL*0.5;
Point3d ptE = ptP + vecPS*dPegL*0.5;
ptE.vis(5);

double dBeamW =  _Beam0.dD(_Y1);
ptS-= _Y1*dBeamW*0.51;
ptS.vis(1);
for (int i=0; i < iQtyPegs; i++) {
	Drill dr(ptS, ptS+_Y1*dBeamW*1.1, dPegDiam*0.5);
	_Beam0.addTool(dr);
	_Beam1.addTool(dr);

	ptS+= vecPS*(dPegDiam+dPegSp);
}









#End
#BeginThumbnail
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
(:7-,%%`'_]D-
`


#End
