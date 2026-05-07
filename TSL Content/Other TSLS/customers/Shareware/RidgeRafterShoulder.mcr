#Version 7
#BeginDescription
Connects a rafter to a ridge with a shoulder.
Female part (ridge) may be needed to cut by hand. 
This tsl will show a message during CNC file generation if that should be the case.

provided by hsbEcuador (SB)

#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
PropDouble dDepth(1, U(25, 1), T("Shoulder depth"));
PropDouble dHeight(2, U(25, 2), T("Shoulder height"));

if (_bOnInsert) {
	showDialogOnce();
	_Beam.append(getBeam(T("Select male beam")));
	_Beam.append(getBeam(T("Select female beam")));
	return;
}

if (_Beam.length() < 2)
	eraseInstance();

Vector3d vecFz = _Y1;
if (_Y1.Z() < -0.0001) 
	vecFz = -vecFz;
///////////////////////////////////////////////////////////////////////////////////////////////////////////////
// male beam
double dMh = _Beam0.dD(_Y1);
Vector3d vecMz = _Beam0.vecD(vecFz);
Vector3d vecMy = _Beam0.vecD(_X1);
double dMw = _Beam0.dD(vecMy);
double dDp = abs(_X0.dotProduct(vecFz));
if (dDp != 0) {
	double dAng = acos(dDp);
	dMh/=sin(dAng);
}

// stretch male (to top or bottom reference pt).
Point3d ptBot = _Pt0-vecFz*dMh*0.5;
Point3d ptTop = _Pt0+vecFz*dMh*0.5;
Line ln(ptTop, vecMz);
Line ln2(ptBot, _X0);
Point3d pt1 = ln.closestPointTo(ln2);
pt1.vis(4);
Point3d ptCut;
if (dDepth>(pt1-ptBot).length())
{
	ptCut = ptBot+_X0*dDepth;
}
else
{
	ptCut = ptTop;
}
Cut ec(ptCut, _X0);
_Beam0.addTool(ec, TRUE);

// define ref point for beamcuts
Point3d ptR =ptBot;
ptR+=_X0*dDepth+vecMz*dHeight;
ptR = ptR.projectPoint(_Plf,0);
ptR.vis(3);


// define beamcut 1
Point3d ptBc = ptBot+_X0*dDepth;
Vector3d vecBcY1 = ptBc-ptR;
vecBcY1.normalize();
Vector3d vecBcZ1 = _X1.crossProduct(vecBcY1);
vecBcZ1.normalize();
if (vecBcZ1.dotProduct(_X0) < 0)
	vecBcZ1 = -vecBcZ1;
Vector3d vecBcX1 = vecBcY1.crossProduct(vecBcZ1);
vecBcX1.normalize();
BeamCut bc1(ptR, vecBcX1, vecBcY1, vecBcZ1, dMw*4, dMh*2, dMh*2, 0,1,1);
_Beam0.addTool(bc1);

// define beamcut 2
Vector3d vecBcX2 = _Z1.crossProduct(vecFz);
vecBcX2.normalize();
BeamCut bc2(ptR, vecBcX2, _Z1, vecFz, dMw*4, dMh*2, dMh*2, 0,1,1);
_Beam0.addTool(bc2);

///////////////////////////////////////////////////////////
// handle female...
// female can be cut on machine only if orthogonal....
double dDp2 = abs(_X0.dotProduct(vecBcY1));
vecBcY1.vis(ptR,1);
if (dDp2 < 0.0001)
{
	// add housing
	Vector3d vecHy = _X0.crossProduct(-vecBcY1);
	vecHy.normalize();

	House h1(ptBot, -vecBcY1, vecHy, _X0, dHeight*1.5, dMw, dDepth,1,0,1, _kFemaleSide, _kNotRound);
	_Beam1.addTool(h1);
}
else
{
	// use solid subtract
	Vector3d vecY2 = vecMz.crossProduct(_X0);
	vecY2.normalize();
	Body bd(ptBot-_X0*dDepth, _X0,vecY2,vecMz, dDepth*3, dMw,dMh,1,0,1);
	Cut ctb(ptR, vecBcZ1);
	bd.addTool(ctb);

	SolidSubtract sosu(bd);
	_Beam1.addTool(sosu);
	// notify cnc users
	CncMessage msg(T("Ridge rafter shoulder cannot be processed on machine!"));
	_Beam1.addTool(msg);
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
M%`!0`4`%`!0`4`2+]SH,Y]*9+W&[CZ#\A0%@W'T'Y"@+!N/H/R%`6#<?0?D*
M`L&X^@_(4!8-Q]!^0H"P;CZ#\A0%@W'T'Y"@+!N/H/R%`6#<?0?D*`L&X^@_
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
<`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`#_V0H`
`



#End