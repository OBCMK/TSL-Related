#Version 7
#BeginDescription
provided by hsbSOFT USA



#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 2
#MinorVersion 0
#KeyWords 
#BeginContents
PropDouble dTnWidth(0, U(50,2), T("Tenon width"));
PropDouble dTol(1, 0, T("Tolerance"));

PropDouble dHd(6, U(15, 1), T("Housing depth"));

PropDouble dPegDiam(2, U(10, .75), T("Peg diameter"));
String strList[] = {T( "Yes"), T("No")}; 
PropString strDrillMale (0,strList,T("Drill in male beam"), 0);
int bDrillMale = strDrillMale == T("Yes");
// pegs
PropDouble dPegOffsetX(3,U(0, 0), T("Peg offset X"));
PropDouble dPegOffsetY(4,0,T( "Peg offset Y"));
PropDouble dPegSp(5, U(15, 2), T("Peg spacing"));
PropInt iQtyPegs(0, 2, T("Peg quantity"));

if (_bOnInsert) {
	showDialogOnce();
	_Beam.append(getBeam("Select male beam"));
	_Beam.append(getBeam("Select female beam"));
	return;
}

// add endcut
Cut endCut(_Pt0+_Z1*_H1, _Z1);
_Beam0.addTool(endCut, TRUE);

// stretch female beam
Vector3d vecComp = _Pt0 - _Beam1.ptCen();
Vector3d vecDir = _X1;
if (_X1.dotProduct(vecComp) < 0)
	vecDir = -_X1;
Vector3d vecNrml = _Beam0.vecD(vecDir);
if (vecNrml.dotProduct(vecDir) < 0)
	vecNrml = -vecNrml;

Cut cutFem(_Pt0+vecNrml *_Beam0.dD(vecDir)*0.5, vecNrml);
vecDir.vis(_Beam1.ptCen());
_Beam1.addTool(cutFem,1);


double dMh = _Beam0.dD(_X1);
double dTnLen = dMh;
double dDp =vecDir.dotProduct(_X0);
double dAngle =acos(abs(dDp));
if (dAngle > 90)
	dAngle -= 90;
dTnLen = dMh/sin(dAngle);

// add beamcuts to male beam
_Pt0.vis(3);

double dMW = _Beam0.dD(_Y1); // male width
double dBcW = (dMW-dTnWidth)*0.5; // beamcut width
Point3d ptBc = _Pt0 + _Y1*dTnWidth*0.5+_X0*dHd;
BeamCut bc1(ptBc, _X1, _Y1, _Z1, U(2000,50), dBcW, _H1*1.1, 0,1,1);
_Beam0.addTool(bc1);
ptBc = _Pt0 - _Y1*dTnWidth*0.5+_X0*dHd;
BeamCut bc2(ptBc, _X1, _Y1, _Z1, U(2000,50), dBcW, _H1*1.1, 0,-1,1);
_Beam0.addTool(bc2);

// handle female beam
Vector3d vecMY = _Beam0.vecD(_X1);
double dBcH = _Beam0.dD(vecMY);
BeamCut bc3(_Pt0, _X0, vecMY , _Y1, U(2000,50), dBcH, dTnWidth+dTol, 0,0,0);
_Beam1.addTool(bc3);

	if (dHd > 0) { // handle housing

	// calc house depth
	double dSawd = dHd;
	if (dDp < 0) {  // angle is greater than 90
		double dSawW = U(3, "mm");
		double dDelta = dSawW/tan(dAngle);
		dSawd -= dDelta;
	}
	
	Point3d ptSaw = _Pt0-vecDir*dTnLen *0.5;
	ptSaw.vis(1);
	Vector3d vecTy = _X0.crossProduct(_Y1);
	vecTy.normalize();
	if (vecTy.dotProduct(vecDir) < 0)
		vecTy =-vecTy;
	if (dDp > 0.001 || dDp < -0.001) {
		HalfCut hc2(ptSaw+_X0*dSawd, vecTy,_X0, FALSE);
		_Beam1.addTool(hc2);
	}

	/////////////////////////////////////////////////////////////////////////////////////////////
	// add second housing
	Vector3d vecTx = _Z1.crossProduct(vecDir);
	vecTx.normalize();
	Point3d ptH2 = ptSaw;
	double dHd2 = dHd*sin(dAngle);
	if (dDp > 0) { // angle is LESS than 90
		ptH2 += vecDir*(dHd2/tan(dAngle));
	}
	BeamCut hf(ptH2, vecTx, vecDir, _Z1, _W1*2, dTnLen*1.1, dHd2,0,1,1);
	hf.setDoSolid(FALSE);
	_Beam1.addTool(hf);
//	hf.cuttingBody().vis(40);
	
	PLine pline(_Y1);
	pline.addVertex(ptSaw-_X0*_H0);
	pline.addVertex(ptSaw+_X0*dHd);
	pline.addVertex(ptSaw+_X0*dHd+vecDir*dTnLen*1.5);
	pline.addVertex(ptSaw+_X0*dHd+vecDir*dTnLen*1.5-_X0*_H0*2);
	Body bd(pline,_Y1*_W1*2, 0);
//	bd.vis(5);
	SolidSubtract sosu(bd);
	_Beam1.addTool(sosu);
	}

///////////////////////////////////////////////////////////////////////////////////////////////////
// pegs
///////////////////////////////////////////////////////////////////////////////////////////////////
if (iQtyPegs < 1) return;

// find intersection point of both axis
Plane pl(_Pt0, _Beam0.vecD(_X1));
Line l1 (_Pt0, _X0);
Line l2 (_Pt0+_Z1*_H1*0.5, _X1);
Point3d ptPegRef = l2.intersect(pl, 0);

Vector3d vecPS = _X0+vecDir;
vecPS.normalize();
Vector3d vecPegP = vecPS.crossProduct(_Y1);

double dPegL = dPegSp*(iQtyPegs-1)+dPegDiam;
int iExtraLen = iQtyPegs-2;
if (iExtraLen > 0) {
	dPegL += dPegDiam*iExtraLen;
}


Point3d ptP = ptPegRef +vecPS* dPegOffsetX + vecPegP*dPegOffsetY;

Point3d ptS = ptP - vecPS*dPegL*0.5;
Point3d ptE = ptP + vecPS*dPegL*0.5;
ptS -= _Y1*_W1*0.6;


for (int i=0; i < iQtyPegs; i++) {
	Drill dr(ptS, ptS+_Y1*_W1*1.2, dPegDiam*0.5);
	_Beam1.addTool(dr);
	if (bDrillMale)
	_Beam0.addTool(dr);

	ptS+= vecPS*(dPegDiam+dPegSp);
}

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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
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
+"@`H`*`"@`H`_]D`
`


#End
