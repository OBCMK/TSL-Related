#Version 7
#BeginDescription


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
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
* Revision: Anno Sportel (051214)
* Change: First revision (v.1.0)
*
*/

Unit(1,"mm"); // script uses mm
double dEps = U(0.05);

//Used to set the distance to the element.
PropDouble dDimOff(0,U(300),T("Distance dimension line to element"));

//Alignment
String arSAlignment[] = {T("Horizontal"), T("Vertical")};
int arNAlignment[] = {0,1};
PropString sAlignment(0, arSAlignment, T("Alignment"));
int nAlignment = arNAlignment[ arSAlignment.find(sAlignment,0) ];

//Used to set the dimension style
String sArDimStyle[] =	{	T("Delta perpendicular"),
							T("Delta parallel"),
							T("Cummulative perpendicular"),
							T("Cummalative parallel"),
							T("Both perpendicular"),
							T("Both parallel"),
							T("Delta parallel, Cummalative perpendicular"),
							T("Delta perpendicular, Cummalative parallel")
						};
PropString sDimStyle(1,sArDimStyle,T("Dimension style"));
int nArDimStyleDelta[] = {_kDimPerp, _kDimPar,_kDimNone,_kDimNone,_kDimPerp,_kDimPar,_kDimPar,_kDimPerp};
int nArDimStyleCum[] = {_kDimNone,_kDimNone,_kDimPerp, _kDimPar,_kDimPerp,_kDimPar,_kDimPerp,_kDimPar};
int nDimStyleDelta = nArDimStyleDelta[sArDimStyle.find(sDimStyle,0)];
int nDimStyleCum = nArDimStyleCum[sArDimStyle.find(sDimStyle,0)];

//Used to set the dimensioning side. Which side of the entity's in the element is dimensioned.
String sArSide[]={T("Left"),T("Center"),T("Right"), T("Left & Right")};
int nArSide[]={_kLeft, _kCenter, _kRight, _kLeftAndRight};
PropString sSide(2,sArSide,T("Dimensioning side"));
int nSide = nArSide[sArSide.find(sSide,0)];

//Used to set the dimensioning layout.
PropString sDimLayout(3,_DimStyles,"Dimension layout");

if (_bOnInsert) {
  Viewport vp = getViewport(T("Select a viewport.")); // select viewport
  _Viewport.append(vp);

   showDialogOnce();
  return;
}

// do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
Element el = vp.element();
CoordSys csEl = el.coordSys();

Display dp(-1);

Beam arBmAll[] = el.beam();
Beam arBm[0];
for( int i=0;i<arBmAll.length();i++ ){
	Beam bm = arBmAll[i];
	if( bm.module() != "" ){
		arBm.append(bm);
		dp.color(bm.color());
		Body bd = bm.realBody();
		bd.transformBy(ms2ps);
		dp.draw(bd);
	}
}

Vector3d vxDim = el.vecX();
Vector3d vyDim = el.vecY();
Point3d ptDim = el.ptOrg() - el.vecY() * dDimOff;

if( nAlignment == 1 ){//vertical
	vxDim = el.vecY();
	vyDim = -el.vecX();
	ptDim = el.ptOrg() - el.vecX() * dDimOff;
}


DimLine dimLine(ptDim, vxDim, vyDim);
Point3d arPtDim[] = dimLine.collectDimPoints(arBm, nSide);
Dim dim( dimLine, arPtDim, "<>", "<>", nDimStyleDelta, nDimStyleCum );
dim.transformBy(ms2ps);
dp.dimStyle(sDimLayout); // dimstyle was adjusted for display in paper space, sets textHeight
dp.draw(dim);

if(_bOnDebug){
  Display dp(-1);
  for(int i=0;i<arBm.length();i++){
    Beam bm = arBm[i];
    dp.color(bm.color());
    Body bd(bm.realBody());
    bd.transformBy(ms2ps);
    dp.draw(bd);
  }
}

;

#End
#BeginThumbnail

#End
