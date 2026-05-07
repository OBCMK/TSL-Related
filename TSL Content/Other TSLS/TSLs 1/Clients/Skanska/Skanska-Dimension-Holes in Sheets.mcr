#Version 7
#BeginDescription
			---= version 1.9 - 28.7.2008 - as@hsb-cad.com =---

Skanska-Dimension-Holes in Sheets
-----------------------------------------------------------
This tsl dimensions holes in sheets. The reference point is the corner of the sheet, where the hole is located, closest to the center of the opening.










#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 9
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2006 by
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
* Revised: Anno Sportel 060317 (v1.0)
* Change: First revision
*
* Revised: Anno Sportel 060510 (v1.1)
* Change: Place dimlines outside sheet. 
*               Add the dimensions of the opening as text. Add an option to place the dimline ouside element.
*
* Revised: Anno Sportel 060622 (v1.2)
* Change: Add options to change the layout of the dimension lines. Remove the option to place the dimline outside the element.
*               Add symbols to the text positioned next to the opening. Fix alignment of dimlines, they can only be offsetted.
*
* Revised: Anno Sportel 060627 (v1.3)
* Change: Figure out how the element is placed in the viewport. Act accordingly.
*
* Revised: Anno Sportel 070419 (v1.4)
* Change: 	Add sectors
*			Option to align the dimline
*			Option to pick a reference point
*			Option to show the dimlines or not, it shows the heights instead (only working on vertical dimensioning)
*
* Revised: Anno Sportel 070420 (v1.5)
* Change: 	Exclude openings
*
* Revised: Anno Sportel 070420 (v1.6)
* Change: 	Change readDirection

* Revised: Anno Sportel 080620 (v1.7)
* Change: 	Updated the way calculating the openings

* Revised: Anno Sportel 080623 (v1.8)
* Change: 	Use shadowprofile instead of extractContactFaceInPlane

* Revised: Arnoud Pol 080728 (v1.9)
* Change: 	Add value to get dimline and text same round off

* Revised: Anno Sportel 080728 (v1.10)
* Change: Add "+" sign

*/

Unit(1,"mm"); // script uses mm
double dEps = U(0.01);

int arNSectors[] = {1,2,4};
PropInt nNrOfSectors(0, arNSectors, T("Number of sectors"));

String arSReferencePoint[] = {T("Top-Left"), T("Bottom-Left"),T("Bottom-Right"), T("Top-Right")};
PropString sReferencePoint(0, arSReferencePoint, T("Reference point"),1);
int nReferencePoint = arSReferencePoint.find(sReferencePoint,1);

String arSAlignment[] = {T("Horizontal"), T("Vertical")};
PropString sAlignment(1, arSAlignment, T("Alignment"));
int nAlignment = arSAlignment.find(sAlignment,0);

int nSectorIndex = -1;
if( nNrOfSectors > 2 ){
	nSectorIndex = nReferencePoint;
}
else if( nNrOfSectors > 1 ){
	nSectorIndex = int(nReferencePoint/1.9);
}

PropDouble dOffset(0, U(200), T("Offset from dimline"));

//Used to set the side of the text.
String sArDeltaOnTop[]={T("Above"),T("Below")};
int nArDeltaOnTop[]={TRUE,FALSE};
PropString sDeltaOnTop(2,sArDeltaOnTop,T("Side of delta dimensioning"),0);
int nDeltaOnTop = nArDeltaOnTop[sArDeltaOnTop.find(sDeltaOnTop,0)];

//Used to set the dimension style
String sArDimLayout[] =	{	T("Delta perpendicular"),
							T("Delta parallel"),
							T("Cummulative perpendicular"),
							T("Cummalative parallel"),
							T("Both perpendicular"),
							T("Both parallel"),
							T("Delta parallel, Cummalative perpendicular"),
							T("Delta perpendicular, Cummalative parallel")
						};
PropString sDimLayout(3,sArDimLayout,T("Dimension layout"));
int nArDimLayoutDelta[] = {_kDimPerp, _kDimPar,_kDimNone,_kDimNone,_kDimPerp,_kDimPar,_kDimPar,_kDimPerp};
int nArDimLayoutCum[] = {_kDimNone,_kDimNone,_kDimPerp, _kDimPar,_kDimPerp,_kDimPar,_kDimPerp,_kDimPar};
int nDimLayoutDelta = nArDimLayoutDelta[sArDimLayout.find(sDimLayout,0)];
int nDimLayoutCum = nArDimLayoutCum[sArDimLayout.find(sDimLayout,0)];

//Used to set the dimensioning layout.
PropString sDimStyle(4,_DimStyles,T("Dimension style"),0);

int arZone[]={1,2,3,4,5,6,7,8,9,10};
PropInt nZn(1,arZone,T("Zone Dimensioning object"));
// Convert zones from -5 - 5 to 0 - 10.
int nZone = nZn;
if (nZn>5)nZone = -nZn+5;

String arSYesNo[] = {T("Yes"), T("No")};
int arNYesNo[] = {_kYes, _kNo};
PropString sUseDimLines(5, arSYesNo, T("Use vertical dimlines"));
int nUseDimLines = arNYesNo[arSYesNo.find(sUseDimLines,0)];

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

//Determine in which direction the element is shown in the viewport. Act accordingly.
Vector3d vx;
Vector3d vy;
Vector3d vz;
Vector3d vxTemp = csEl.vecX();
vxTemp.transformBy(ms2ps);
vxTemp.normalize();
Vector3d vyTemp = csEl.vecY();
vyTemp.transformBy(ms2ps);
vyTemp.normalize();
Vector3d vzTemp = csEl.vecZ();
vzTemp.transformBy(ms2ps);
vzTemp.normalize();
if( _XW.isParallelTo(vxTemp) ){
  vx = csEl.vecX();
  if( !_XW.isCodirectionalTo(vxTemp) ){
    vx = -csEl.vecX();
  }
  if( _YW.isParallelTo(vyTemp) ){
    vy = csEl.vecY();
    if( !_YW.isCodirectionalTo(vyTemp) ){
      vy = -csEl.vecY();
    }
    vz = csEl.vecZ();
  }
  else{
    vy = csEl.vecZ();
    if( !_YW.isCodirectionalTo(vzTemp) ){
      vy = -csEl.vecZ();
    }
    vz = csEl.vecY();
  }
}
else if( _XW.isParallelTo(vyTemp) ){
  vx = csEl.vecY();
  if( !_XW.isCodirectionalTo(vyTemp) ){
    vx = -csEl.vecY();
  }
  if( _YW.isParallelTo(vxTemp) ){
    vy = csEl.vecX();
    if( !_YW.isCodirectionalTo(vxTemp) ){
      vy = -csEl.vecX();
    }
    vz = csEl.vecZ();
  }
  else{
    vy = csEl.vecZ();
    if( !_YW.isCodirectionalTo(vzTemp) ){
      vy = -csEl.vecZ();
    }
    vz = csEl.vecX();
  }
}
else if( _XW.isParallelTo(vzTemp) ){
  vx = csEl.vecZ();
  if( !_XW.isCodirectionalTo(vzTemp) ){
    vx = -csEl.vecZ();
  }
  if( _YW.isParallelTo(vxTemp) ){
    vy = csEl.vecX();
    if( !_YW.isCodirectionalTo(vxTemp) ){
      vy = -csEl.vecX();
    }
    vz = csEl.vecY();
  }
  else{
    vy = csEl.vecY();
    if( !_YW.isCodirectionalTo(vyTemp) ){
      vy = -csEl.vecY();
    }
    vz = csEl.vecX();
  }
}
else{
  reportNotice("Error!\nVectors not aligned.");
  return;
}
//Vectors are set.

// set the diameter of the 3 circles, shown during dragging
setMarbleDiameter(U(4));
Display dp(-1);
dp.dimStyle(sDimStyle, ps2ms.scale()); // dimstyle was adjusted for display in paper space, sets textHeight
Display dpCentralLine(1);
dpCentralLine.lineType("ACAD_ISO10W100");

//Outline of sheeting
CoordSys csZone = el.zone(nZone + nZone/abs(nZone)).coordSys();

//Point3d ptZone = csZone.ptOrg();
//if( nZone<0 ){//back of element
//	for( int i=0;i>=nZone;i-- ){
//		ptZone += el.vecZ() * el.zone(i).dH();
//	}
//}
//else{//front of element
//	for( int i=1;i<=nZone;i++ ){
//		ptZone += el.vecZ() * el.zone(i).dH();
//	}
//}

Plane pn(csZone.ptOrg(), csZone.vecZ());

Sheet arSh[] = el.sheet(nZone);
if( arSh.length() == 0 ){
	return;
}

Body bdZn = arSh[0].realBody();

for( int i=1;i<arSh.length();i++ ){
	Sheet sh = arSh[i];
	
	Body bdSh = sh.realBody();
	bdZn.addPart(bdSh);
}

PlaneProfile ppZn = bdZn.shadowProfile(pn);//, U(1000));
ppZn.shrink(U(-5));
ppZn.shrink(U(5));

PLine arPlZn[] = ppZn.allRings();
int arPlIsOpening[] = ppZn.ringIsOpening();
PLine arPlOutline[0];
Point3d arPtPlOutline[0];
PLine arPlOpening[0];
for( int i=0;i<arPlZn.length();i++ ){
	PLine pl = arPlZn[i];
	int bIsOpening = arPlIsOpening[i];
	if( !bIsOpening ){
		arPlOutline.append(pl);
		arPtPlOutline.append(pl.vertexPoints(TRUE));
	}
	else{
		arPlOpening.append(pl);
	}
}

//Openings (door/windows) in wall
Opening arOpSF[] = el.opening();
PlaneProfile arPpOpSF[0];
for( int i=0;i<arOpSF.length();i++ ){
	Opening op = arOpSF[i];
	arPpOpSF.append(PlaneProfile(op.plShape()));
}

//Find left and right point of opening.
//X
Line lnX(el.ptOrg(), vx);
Point3d arPtPlOutlineX[] = lnX.orderPoints(arPtPlOutline);
//Y
Line lnY(el.ptOrg(), vy);
Point3d arPtPlOutlineY[] = lnY.orderPoints(arPtPlOutline);
//Check length
if( arPtPlOutlineX.length() < 2 || arPtPlOutlineY.length() < 2){
	return;
}
//TopLeft
Point3d ptTL = arPtPlOutlineX[0] + vy * vy.dotProduct(arPtPlOutlineY[arPtPlOutlineY.length() - 1] - arPtPlOutlineX[0]);
//Bottom Left
Point3d ptBL = arPtPlOutlineX[0] + vy * vy.dotProduct(arPtPlOutlineY[0] - arPtPlOutlineX[0]);
//Bottom Right
Point3d ptBR = arPtPlOutlineX[arPtPlOutlineX.length() - 1] + vy * vy.dotProduct(arPtPlOutlineY[0] - arPtPlOutlineX[arPtPlOutlineX.length() - 1]);
//Top Right
Point3d ptTR = arPtPlOutlineX[arPtPlOutlineX.length() - 1] + vy * vy.dotProduct(arPtPlOutlineY[arPtPlOutlineY.length() - 1] - arPtPlOutlineX[arPtPlOutlineX.length() - 1]);
//MidPoints
Point3d ptB = (ptBL+ptBR)/2;
Point3d ptT = (ptTL+ptTR)/2;
Point3d ptL = (ptBL+ptTL)/2;
Point3d ptR = (ptBR+ptTR)/2;
Point3d ptC = (ptB+ptT+ptL+ptR)/4;

Point3d arPtReferencePoint[] = {ptTL, ptBL, ptBR, ptTR};
Point3d ptReference = arPtReferencePoint[nReferencePoint];

//Create sectors
PlaneProfile arPPSector[0];
if( nNrOfSectors > 1 ){
	PLine plVertSector( ptB - vy * U(500), ptT + vy * U(500) );
	plVertSector.transformBy(ms2ps);
	dpCentralLine.draw(plVertSector);
	
	PLine plL(ptTL, ptBL, ptB, ptT);
	plL.close();
	arPPSector.append(PlaneProfile(plL));
	PLine plR(ptT, ptB, ptBR, ptTR);
	plR.close();
	arPPSector.append(PlaneProfile(plR));
}
if( nNrOfSectors > 2 ){
	PLine plHorSector( ptL - vx * U(500), ptR + vx * U(500) );
	plHorSector.transformBy(ms2ps);
	dpCentralLine.draw(plHorSector);
	
	arPPSector.setLength(0);
	PLine plTL(ptTL, ptL, ptC, ptT);
	plTL.close();
	arPPSector.append(PlaneProfile(plTL));
	PLine plBL(ptL, ptBL, ptB, ptC);
	plBL.close();
	arPPSector.append(PlaneProfile(plBL));
	PLine plBR(ptC, ptB, ptBR, ptR);
	plBR.close();
	arPPSector.append(PlaneProfile(plBR));
	PLine plTR(ptT, ptC, ptR, ptTR);
	plTR.close();
	arPPSector.append(PlaneProfile(plTR));
}

Vector3d vxDim = vx;
Vector3d vyDim = vy;
Vector3d vOffset = -vy;

if( nAlignment == 0 ){//horizontal
	vxDim = vx;
	vyDim = vy;
	vOffset = -vy;
	if( nReferencePoint == 0 || nReferencePoint == 3 ){
		vOffset = vy;
	}
}
else{
	vxDim = vy;
	vyDim = -vx;
	vOffset = -vx;
	if( nReferencePoint == 2 || nReferencePoint == 3 ){
		vOffset = vx;
	}
}

Point3d ptStartDimLine = ptReference + vOffset * dOffset;
Point3d arPtDim[] = {ptStartDimLine};
//For text next to the opening
Point3d arPtTxt[0];
String arSTxt[0];

for( int i=0;i<arPlOpening.length();i++ ){
	PLine plOp = arPlOpening[i];
	plOp.vis(i);
	int nPLineIsConverted = plOp.convertToLineApprox(U(1));
	Point3d arPtPlOpening[] = plOp.vertexPoints(TRUE);
	//Find left and right point of opening.
	//X
	Point3d arPtPlOpeningX[] = lnX.orderPoints(arPtPlOpening);
	//Y
	Point3d arPtPlOpeningY[] = lnY.orderPoints(arPtPlOpening);
	//Check length
	if( arPtPlOpeningX.length() < 2 || arPtPlOpeningY.length() < 2){
		return;
	}
	//TopLeft
	Point3d ptOpTL = arPtPlOpeningX[0] + vy * vy.dotProduct(arPtPlOpeningY[arPtPlOpeningY.length() - 1] - arPtPlOpeningX[0]);
	//Bottom Left
	Point3d ptOpBL = arPtPlOpeningX[0] + vy * vy.dotProduct(arPtPlOpeningY[0] - arPtPlOpeningX[0]);
	//Bottom Right
	Point3d ptOpBR = arPtPlOpeningX[arPtPlOpeningX.length() - 1] + vy * vy.dotProduct(arPtPlOpeningY[0] - arPtPlOpeningX[arPtPlOpeningX.length() - 1]);
	//Top Right
	Point3d ptOpTR = arPtPlOpeningX[arPtPlOpeningX.length() - 1] + vy * vy.dotProduct(arPtPlOpeningY[arPtPlOpeningY.length() - 1] - arPtPlOpeningX[arPtPlOpeningX.length() - 1]);
	//Center point
	Point3d ptOpC;
	for( int j=0;j<arPtPlOpening.length();j++ ){
		ptOpC += arPtPlOpening[j];
	}
	ptOpC = ptOpC/arPtPlOpening.length();
	
	int bOpeningIsNotWindowOrDoor = TRUE;
	for( int j=0;j<arPpOpSF.length();j++ ){
		PlaneProfile ppOpSF = arPpOpSF[j];
		if( ppOpSF.pointInProfile(ptOpC) != _kPointOutsideProfile ){
			bOpeningIsNotWindowOrDoor = FALSE;
			break;
		}
	}
	if( !bOpeningIsNotWindowOrDoor ){
		continue;
	}
	
	//Points to dimension of this opening
	Point3d arPtToDimFromThisOpening[0];
	//Check if opening is a circle
	int bOpIsCircle = FALSE;
	if( arPtPlOpening.length()>= 7 ){
		bOpIsCircle = TRUE;
		arPtToDimFromThisOpening.append(ptOpC);
	}
	else{
		arPtToDimFromThisOpening.append(ptOpTL);
		arPtToDimFromThisOpening.append(ptOpBL);
		arPtToDimFromThisOpening.append(ptOpBR);
		arPtToDimFromThisOpening.append(ptOpTR);
	}
	
	//Sizes	
	double dOpW = abs((vx.dotProduct(ptOpTL - ptOpTR))+0.1);
	double dOpH = abs((vy.dotProduct(ptOpBL - ptOpTL))+0.1);
	String sOpW;
	String sOpH;
	sOpW.formatUnit(dOpW,2,0);
	sOpH.formatUnit(dOpH,2,0);
	Point3d ptTxt = ptOpTR;
	String sTxt = "#"+sOpW +"x"+sOpH;
	if( bOpIsCircle ){
		sTxt = "ø"+sOpW;
	}
	
	for( int j=0;j<arPPSector.length();j++ ){
		PlaneProfile ppSector = arPPSector[j];
	
		if( ppSector.pointInProfile(ptOpC) != _kPointOutsideProfile ){
			if( j == nSectorIndex ){
				arPtDim.append(arPtToDimFromThisOpening);
				arPtTxt.append(ptTxt);
				arSTxt.append(sTxt);

				break;
			}
		}
	}
	//Add dimpoints if there is only one section
	if( nNrOfSectors < 2 ){
		arPtDim.append(arPtToDimFromThisOpening);
		arPtTxt.append(ptTxt);
		arSTxt.append(sTxt);
	}
}

if( nAlignment == 1 && !nUseDimLines ){
	for( int i=1;i<arPtDim.length();i++ ){
		Point3d ptDim = arPtDim[i] + vOffset * vOffset.dotProduct(ptStartDimLine - arPtDim[i]);
		
		double dHeight = vy.dotProduct(ptDim - el.ptOrg());
		String sHeight;
		sHeight.formatUnit(abs(dHeight), 2, 0);
		
		String sSign = "+";
		if( dHeight < 0 ){
			sSign = "-";
		}
		ptDim.transformBy(ms2ps);
		dp.draw(sSign+sHeight, ptDim, _XW, _YW, 0, 0);
	}	
}
else{
	DimLine dimLine(ptStartDimLine, vxDim, vyDim);
	Dim dim(dimLine, arPtDim, "<>", "{<>}", nDimLayoutDelta, nDimLayoutCum);
	dim.setReadDirection(-vx+vy);
	dim.transformBy(ms2ps);
	dim.setDeltaOnTop(nDeltaOnTop);
	dp.draw(dim);
}

for( int i=0;i<arPtTxt.length();i++ ){
	Point3d ptTxt = arPtTxt[i];
	String sTxt = arSTxt[i];
	
	ptTxt.transformBy(ms2ps);ptTxt.vis(1);
	dp.draw(sTxt, ptTxt, _XW, _YW, 1, 1);
}

























#End
#BeginThumbnail








#End
