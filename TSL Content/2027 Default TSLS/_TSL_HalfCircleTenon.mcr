#Version 8
#BeginDescription
Provided by hsbSOFT LLC






#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
Unit (1, "inch");
PropDouble dTnWidthUi(0, U(0), T("Tenon width (0=beam width)"));
PropDouble dTnThickness(1, U(40, 2), T("Tenon thickness"));
PropDouble dTnExt(2, U(80, 6), T("Extension"));
// wedge properties
PropDouble dWw (3, U(20, 1.5), T("Wedge width"));
PropDouble dWl (4, U(25, 2), T("Wedge length"));
PropInt iWAngle(0, 20,T( "Wedge angle"));

String YesNo[]={T("yes"),T("no")};
PropString strShowWedgeUi (0,YesNo,T("Show wedge"),0);

// housing
PropDouble dHsD(5, 0, T("Housing depth"));

if (_bOnInsert) {
	showDialogOnce();
	_Beam.append(getBeam(T("Select male beam")));
	_Beam.append(getBeam(T("Select female beam")));
	return;
}

double dTnLength = (_H1-dHsD) +dTnExt;
double dTnWidth = dTnWidthUi;
if (dTnWidth == 0) {
	dTnWidth = _H0;
}

// add tenon and mortise
_Z1.vis(_Pt0);
_Y0.vis(_Pt0, 2);
//_Z0.vis(_Pt0);
Mortise tenon (_Pt0+_X0*dHsD, _Y0, _Z0, _X0, dTnThickness, dTnWidth, dTnLength,0,0,1, _kMaleEnd, _kNotRound);
_Beam0.addTool(tenon, TRUE);

tenon.setEndType(_kFemaleSide);
_Beam1.addTool(tenon, FALSE);

// if we have housing depth we need a hsg to clear
if (dHsD > 0) {
	House ah (_Pt0, _X1, _Y1, _Z1, _Beam0.dD(_X1), _W1*1.1, dHsD, 0,0,1);
	ah.setRoundType(_kNotRound);
	_Beam1.addTool(ah);
}

//define free profile
Point3d ptR = _Pt0+_X0*(dTnLength-dTnWidth*0.5);
PLine pline(_Y0); // set normal of polyline
Point3d pnt1 = ptR - _Z0*dTnWidth*0.5;
pline.addVertex(pnt1-_Z0*U(10)); 
pline.addVertex(pnt1); 
pnt1 = ptR + _Z0*dTnWidth*0.5;
pline.addVertex(pnt1,-1 ); 
pline.addVertex(pnt1+_Z0*U(10)); 

_Z0.vis(_Pt0, 2);

Point3d ptOut = ptR + _X0*(U(500)+dTnLength);
pline.vis(5);
ptOut.vis(1);
FreeProfile prof (pline, ptOut);
_Beam0.addTool(prof, FALSE);

// define wedge in tenon beam
Point3d ptWedge = _Pt0+_X0*_H1;

BeamCut bc (ptWedge, _Z0, _X0, _Y0, dWw, dWl, _W1, 0,1,0);
//_Beam0.addTool(bc, FALSE);
Vector3d vecSlope = _Y0.rotateBy(-iWAngle, _Z0);

ptWedge += _X0*dWl*0.5;
ptWedge += _Y0*_W1*0.5;
ptWedge.vis(3);
(-vecSlope).vis(ptWedge,1);
Vector3d vecChz = -_X0.crossProduct(-_Z0);
vecChz.vis(ptWedge, 4);
vecChz.normalize();
ChamferedLap chl (ptWedge, -_X0, -_Z0, vecChz, dWl, dWw, _W1, 0,0,1, -vecSlope);
_Beam0.addTool(chl, FALSE);


/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// create wedge
if (strShowWedgeUi == T("no"))
	return;
if (dWl == 0 ||  dWw == 0) return;

Body wedge (ptWedge, -_X0, -_Z0, vecChz, dWl, dWw, _W1, 0,0,1);  

Vector3d vecCut = (-vecSlope).crossProduct(_Z0);
vecCut.vis(ptWedge, 4);
Cut cutw (ptWedge + _X0*dWl*0.5, - vecCut);
wedge.addTool(cutw);

// limit length
Cut cl1(ptWedge -_Y0*_W1*0.75, -_Y0);
wedge.addTool(cl1);
Cut cl2(ptWedge -_Y0*_W1*0.15, _Y0);
wedge.addTool(cl2);

Display dp(77); // configure display for use of entity color

dp.draw(wedge); // show the body











#End
#BeginThumbnail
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
<<U'2T`29I<U'3J`'YI<TP4HH`?FC--%%`'__V20&
`

#End
