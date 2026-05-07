#Version 8
#BeginDescription
Is to be used for perpendicular T-connections


provided by hsbCAD.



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
Unit(1,"inch"); // use inch as unit in U() function from now on

PropDouble dHd (0,U(25, 1), T("housing depth"));
String strList[] = {T( "Unflipped"), T("Flipped")}; 
PropString strDirUi (0,strList,T("Direction"), 0);
int iDir = 1;
if (strDirUi == T("Flipped"))
	iDir = -1;

PropDouble dTol(10,0, "Tolerance");

if (_bOnInsert) {
	showDialogOnce();
	_Beam.append(getBeam(T("Select male beam")));
	_Beam.append(getBeam(T("Select female beam")));
	return;
}

double dSw = U(6, "mm"); // saw width in mm
/////////////////////////////////////////////////////////////////////////////////////////////////////////////
// model male beam

double dDp = abs(_X0.dotProduct(_X1));
if (dDp > 0.0001){
	reportMessage(T("Only allowed for perpendicular T connections"));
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

// end cut
Cut endcut (ptT , -vecSlopePerp);
_Beam0.addTool(endcut, TRUE);

// define BeamCuts to model tenon
Vector3d vecTz = vecSlope.crossProduct(_Y1);
vecTz.normalize();
if (vecTz.dotProduct(_Z1) < 0)
	vecTz = -vecTz;

Plane plH3(ptT, vecSlopePerp);


/////////////////////////////////////////////////////////////////////////////////////////////////////////////
// model female beam
// cnc housing
Line lnb(_Pt0-vecX*dMh*0.5, vecSlopePerp);
Point3d ptBcF = lnb.intersect(plH3, 0);
vecTz = (-vecSlope).crossProduct(vecSlopePerp);
vecTz.normalize();
BeamCut bcF(ptBcF,  -vecSlope, vecSlopePerp, vecTz, dSlLen*1.5, dHd*2, _W1*2, 1,1,0);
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








#End
#BeginThumbnail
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
'&-5*US__V3:V
`

#End
