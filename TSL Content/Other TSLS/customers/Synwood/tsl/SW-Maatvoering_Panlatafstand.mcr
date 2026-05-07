#Version 8
#BeginDescription
Laatst gewijzigd op 3 april 2008 door Anno Sportel (as@hsb-cad.com)

Deze TSL plaatst een maatlijn op een bepaalde afstand van het element. Voor de tussenmaat van de panlatten









#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 0
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2005 by
*  hsbSOFT N.V.
*  THE NETHERLANDS
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT N.V., or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
*
* REVISION HISTORY
* ----------------
*
* Revised: Anno Sportel 050704 (v.1.00)
* Change: First revision
*
* Revised: Anno Sportel 080403 (v.2.00)
* Change: Align tsl top all viewport UCS-es
*
*/

Unit(1,"mm"); // script uses mm
double dEps = U(0.1);

PropDouble dDimOff(0,U(300),T("Distance dimensionline"));
PropDouble dTextOff(1,U(0),T("Distance text"));

PropString sText(0, "Panlatafstand", T("Description"));

PropInt nStartDim(0,1,T("Start dimensioning at tile nr."));
PropInt nNrOfTiles(1,3,T("Number of tiles"));

//Used to set the dimensioning side. Which side of the entity's in the element is dimensioned.
String sArSide[]={T("Left"),T("Center"),T("Right")};
int nArSide[]={_kLeft, _kCenter, _kRight};
PropString sSide(1,sArSide,T("Dimensioning side"));
int nSide = nArSide[sArSide.find(sSide,0)];

PropString sDimStyle(2, _DimStyles,T("Dimension style"));

String arSAlignment[] = {T("Verticaal"), T("Horizontaal")};
PropString sAlignment(3, arSAlignment, T("Richting"));
int nAlignment = arSAlignment.find(sAlignment,0);

if (_bOnInsert) {
	Viewport vp = getViewport("Select a viewport."); 
	_Viewport.append(vp);

	showDialog();
	return;
}

Display dp(1); // use color red
dp.dimStyle(sDimStyle); // dimstyle was adjusted for display in paper space, sets textHeight

// do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
Element el = vp.element();
int nZoneIndex = vp.activeZoneIndex();

Sheet arSh[] = el.sheet();
Sheet arShToDim[0];
for(int i=0;i<arSh.length();i++){
	if( arSh[i].myZoneIndex() != 5 )continue;
	
	arShToDim.append(arSh[i]);
}

Point3d ptDim = el.zone(5).ptOrg() + el.vecZ() * dDimOff;
ptDim.transformBy(ms2ps);
DimLine lnPs; // dimline in PS (Paper Space)
Vector3d vecDimDir; 
Vector3d vxTxt;
Vector3d vyTxt;
if( nAlignment == 0 ){//Vertical
	lnPs = DimLine(ptDim, _YW, -_XW );
	vecDimDir = _YW;
	vxTxt = _YW;
	vyTxt = -_XW;
}
else{//Horizontal
	lnPs = DimLine(ptDim, _XW, _YW );
	vecDimDir = _XW;
	vxTxt = _XW;
	vyTxt = _YW;
}

DimLine lnMs = lnPs; lnMs.transformBy(ps2ms); // dimline in MS (Model Space)
Point3d arPtSh[] = lnMs.collectDimPoints(arShToDim, nSide);

Line lnY(el.ptOrg(),el.vecY());
arPtSh = lnY.orderPoints(arPtSh);

int nStartIndex = nStartDim - 1;
int nEndIndex = nStartIndex + nNrOfTiles;
if( arPtSh.length() < nStartDim )return;
if( arPtSh.length() < nEndIndex ){
	nEndIndex = arPtSh.length();
}

Point3d arPtToDim[0];
for(int i=nStartIndex;i<nEndIndex;i++){
	arPtToDim.append(arPtSh[i]);
}
if(arPtToDim.length()==0)return;
Plane pnZn5(el.zone(5).ptOrg() + el.vecZ() * dDimOff, el.vecZ());
arPtToDim = pnZn5.projectPoints(arPtToDim);

//DimLine dimLn( arPtToDim[0], el.vecY(), el.vecZ() );
Dim dim( lnMs, arPtToDim, "<>", "<>", _kDimDelta );
dim.transformBy(ms2ps);
dp.draw(dim);

Vector3d vyElementPS = el.vecY();
vyElementPS.transformBy(ms2ps);
int nFlagTxtX = -1;
if( vyElementPS.dotProduct(vecDimDir) < 0 ){
	nFlagTxtX = 1;
}
Point3d ptText = arPtToDim[0] - el.vecY() * dTextOff;
ptText.transformBy(ms2ps);
dp.draw(sText,ptText,vxTxt, vyTxt,nFlagTxtX,0);

#End
#BeginThumbnail

#End
