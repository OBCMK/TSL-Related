#Version 7
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
01.09.2008  -  version 1.1


#End
#Type O
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
Unit(1,"mm");

//Size of tenon
//Width
PropDouble dWidth(0, U(15), T("Width"));

//Height
PropDouble dHeight(1, U(25), T("Height"));

//Length
PropDouble dLength(2, U(200), T("Length"));

//Offset
PropDouble dOffsetY(3, U(0), T("Offset in _Y0 direction"));
PropDouble dOffsetZ(4, U(0), T("Offset in _Z0 direction"));

PropDouble dSymbolSize(5, U(5), T("Symbol Size"));

//Vectors
Vector3d vx = _X0;
if( vx.dotProduct(_Pt0 - _Beam0.ptCen()) < 0 ){
	vx = -vx;
}
Vector3d vy = _Y0;
Vector3d vz = vx.crossProduct(vy);

//Line = bm-axis
Line lnX(_Beam0.ptCen(), vx);
_Pt0 = lnX.closestPointTo(_Pt0);

//Add cut add head of beam
_Beam0.addTool(Cut(_Pt0, vx),2);

//Origin of tenon
Point3d ptOrgTenon = _Pt0 - vx * dLength + vy * dOffsetY + vz * dOffsetZ;
Vector3d arVecBmCut[] = {
	vy,
	-vy,
	vz,
	-vz
};
double arDSize[] = {
	dWidth,
	dWidth,
	dHeight,
	dHeight
};

//Apply beamcuts
for( int i=0;i<arVecBmCut.length();i++ ){
	Vector3d vBmCut = arVecBmCut[i];
	double dSize = arDSize[i];
	Point3d ptBmCut = ptOrgTenon + vBmCut * .5 * dSize;
		
	BeamCut bmCut(ptBmCut, vx, vBmCut, vx.crossProduct(vBmCut), 1.1 * dLength, U(500), U(500), 1, 1, 0);
	_Beam0.addTool(bmCut);	
}

Display dp(-1);

dp.draw(PLine(ptOrgTenon + vx * dSymbolSize, ptOrgTenon - vx * dSymbolSize));
dp.draw(PLine(ptOrgTenon + vy * dSymbolSize, ptOrgTenon - vy * dSymbolSize));
dp.draw(PLine(ptOrgTenon + vz * dSymbolSize, ptOrgTenon - vz * dSymbolSize));
dp.textHeight(.2*dSymbolSize);
dp.draw(scriptName(), ptOrgTenon, vy, vx, 1.2, 2, _kDevice);
//Marble diameter
setMarbleDiameter(U(1));
	

#End
#BeginThumbnail


#End
