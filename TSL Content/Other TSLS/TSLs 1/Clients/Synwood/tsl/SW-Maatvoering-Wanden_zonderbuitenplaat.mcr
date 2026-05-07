#Version 7
#BeginDescription




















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
*  Copyright (C) 2004 by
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
* Revised: Anno Sportel 041110 (v1.01)
* Change: First revision
*
* Revised: Anno Sportel 050210 (v1.02)
* Change: Add DPC dimensioning
*
* Revised: Anno Sportel 050223 (v1.03)
* Change: Update Anchor dimensioning. Base dimensioning on framework.
*
* Revised: Anno Sportel 050415 (v1.04)
* Change: Update reference of dimensioning.
*
* Revised: Anno Sportel 050420 (v1.05)
* Change: Add readdirections for cumm. dimensioning. Filter 0 dims.
*
* Revised: Anno Sportel 060124 (v1.06)
* Change: Skip beams/sheets marked with an "X"
*
* Revised: Anno Sportel 060223 (v1.07)
* Change: Translate tsl.
*
* Revised: Anno Sportel 070220 (v1.08)
* Change: Correct height gauge.
*
* Revised: Anno Sportel 070223 (v1.09)
* Change: Filter all beams sheets with subLabel X at the start of the script.
*
*/


Unit(1,"mm"); // script uses mm
double dEps = U(0.05);

//Used to set the distance to the element.
PropDouble dDimOff(0,U(300),T("Afstand maatlijn tot element"));
PropDouble dBetweenDim(1,U(200),T("Afstand tussen maatlijnen"));
PropDouble dTextOff(2,U(100),T("Afstand tekst tot maatlijn"));

//Used to set the dimensioning layout.
PropString sDimLayout(0,_DimStyles,"Dimension layout");

if (_bOnInsert) {
  Viewport vp = getViewport(T("Selecteer een viewport.")); // select viewport
  _Viewport.append(vp);

  _Pt0 = getPoint(T("Selecteer het invoegpunt voor de m2 element, balken en opening."));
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

Beam arBm[0];
Sheet arSh[0];
GenBeam arGenBm[0];
Beam arBmTmp[] = el.beam();
Sheet arShTmp[] = el.sheet();
GenBeam arGenBmTmp[] = el.genBeam();

for( int i=0;i<arBmTmp.length();i++ ){
	Beam bm = arBmTmp[i];
	String sSubLabel = bm.subLabel();
	sSubLabel.makeUpper();
	if( sSubLabel != "X"){
		arBm.append(bm);
	}
}
for( int i=0;i<arShTmp.length();i++ ){
	Sheet sh = arShTmp[i];
	String sSubLabel = sh.subLabel();sSubLabel.makeUpper();
	if( sSubLabel != "X" ){
		arSh.append(sh);
	}
}
for( int i=0;i<arGenBmTmp.length();i++ ){
	GenBeam genBm = arGenBmTmp[i];
	String sSubLabel = genBm.subLabel();sSubLabel.makeUpper();
	if( sSubLabel != "X" ){
		arGenBm.append(genBm);
	}
}

Display dp(-1);
dp.dimStyle(sDimLayout); // dimstyle was adjusted for display in paper space, sets textHeight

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


Vector3d vxps = vx; vxps.transformBy(ms2ps);
Vector3d vyps = vy; vyps.transformBy(ms2ps);
Vector3d vzps = vz; vzps.transformBy(ms2ps);

////Vectors in model space
//Vector3d vx = csEl.vecX();
//Vector3d vy = csEl.vecY();
//Vector3d vz = csEl.vecZ();

////Vectors in paper space
//Vector3d vxps = _XW;//vx; vxps.transformBy(ms2ps);
//Vector3d vyps = _YW;//vy; vyps.transformBy(ms2ps);
//Vector3d vzps = _ZW;//vz; vzps.transformBy(ms2ps);

//Calculate extreme points in vx and vy direction.
Point3d ptMaxX, ptMinX;
Point3d ptMaxY, ptMinY;
double dMaxX, dMinX;
double dMaxY, dMinY;
int nXSet = FALSE;
int nYSet = FALSE;
/*
PlaneProfile ppEl = el.profBrutto(0);
if( ppEl.numRings() == 0 )return;
PLine arPlEl[] = ppEl.allRings();

PLine plEl = arPlEl[0];
Point3d arPt[] = plEl.vertexPoints( TRUE );

for(int j=0; j<arPt.length(); j++){
  double dDistX = vx.dotProduct(arPt[j] - el.ptOrg());
  if( !nXSet ){
    nXSet = TRUE;
    dMaxX = dDistX;
    dMinX = dDistX;
  }
  else{
    if( (dDistX - dMaxX) > U(0.1) ){
      dMaxX = dDistX;
    }
    else if( (dMinX - dDistX) > U(0.1) ){
      dMinX = dDistX;
    }
  }
  double dDistY = vy.dotProduct(arPt[j] - el.ptOrg());
  if( !nYSet ){
    nYSet = TRUE;
    dMaxY = dDistY;
    dMinY = dDistY;
  }
  else{
    if( (dDistY - dMaxY) > U(0.1) ){
      dMaxY = dDistY;
    }
    else if( (dMinY - dDistY) > U(0.1) ){
      dMinY = dDistY;
    }
  }
}
*/


for(int i=0; i<arGenBm.length(); i++){
  if( arGenBm[i].subLabel() == "X" || arGenBm[i].subLabel() == "x" )continue;
  if(arGenBm[i].myZoneIndex() != 0) continue;
  Body bd = arGenBm[i].realBody();
  Point3d arPt[] = bd.allVertices();

  for(int j=0; j<arPt.length(); j++){
    double dDistX = vx.dotProduct(arPt[j] - el.ptOrg());
    if( !nXSet ){
      nXSet = TRUE;
      dMaxX = dDistX;
      dMinX = dDistX;
    }
    else{
      if( (dDistX - dMaxX) > U(0.1) ){
        dMaxX = dDistX;
      }
      else if( (dMinX - dDistX) > U(0.1) ){
        dMinX = dDistX;
      }
    }
    double dDistY = vy.dotProduct(arPt[j] - el.ptOrg());
    if( !nYSet ){
      nYSet = TRUE;
      dMaxY = dDistY;
      dMinY = dDistY;
    }
    else{
      if( (dDistY - dMaxY) > U(0.1) ){
        dMaxY = dDistY;
      }
      else if( (dMinY - dDistY) > U(0.1) ){
        dMinY = dDistY;
      }
    }
  }
}
ptMaxX = el.ptOrg() + vx * dMaxX + vy * dMinY;
ptMinX = el.ptOrg() + vx * dMinX + vy * dMinY;
ptMaxY = el.ptOrg() + vy * dMaxY + vx * dMinX;
ptMinY = el.ptOrg() + vy * dMinY + vx * dMinX;

//extreme points calculated


//Lines to order points
Line lnMsX(el.ptOrg(), vx);
Line lnMsY(el.ptOrg(), vy);

//array's with dimpoints/objects.
//Anchors Type A
Point3d arPtAnchorA[0];
//Anchors Type B
Point3d arPtAnchorB[0];
//Anchors Type C
Point3d arPtAnchorC[0];
//Anchors Type D
Point3d arPtAnchorD[0];
//Anchors Type E
Point3d arPtAnchorE[0];
//Slabbes 
Point3d arPtDPCLeft[0];
//zone zero
Beam arBmToDim[0];
Point3d arPtZnZero[0];
//zone one
Point3d arPtSh01[0];
//zone two
Point3d arPtSh02[0];
//zone three
Point3d arPtSh03[0];
//zone four
Point3d arPtSh04[0];
//zone five
Point3d arPtSh05[0];
//zone six
Point3d arPtSh06[0];
//zone seven
Point3d arPtSh07[0];
//zone eight
Point3d arPtSh08[0];
//zone nine
Point3d arPtSh09[0];
//zone ten
Point3d arPtSh10[0];
//windows
Point3d arPtWindow[0];
//heater beams
Beam arBmHeater[0];
Point3d arPtHeaterBm[0];
//electra
Point3d arPtElectraHor[0];
Point3d arPtElectraVer[0];


int arNBmType[0];
arNBmType.append(_kStud);
arNBmType.append(_kKingStud);
arNBmType.append(_kSFJackUnderOpening);
arNBmType.append(_kSFJackOverOpenig);
arNBmType.append(_kSFSupportingBeam);
int arNHsbId[0];
arNHsbId.append(60);
arNHsbId.append(61);

for(int i=0; i<arBm.length(); i++){
  if( arBm[i].subLabel() == "X" || arBm[i].subLabel() == "x" )continue;
  if( arBm[i].name("beamcode").token(0) == "R" ){
    arBmHeater.append(arBm[i]);
  }
  else if( arNBmType.find(arBm[i].type()) != -1 || arNHsbId.find(arBm[i].hsbId().atoi()) != -1){
    arBmToDim.append(arBm[i]);
  }
}

for(int i=0; i<arSh.length(); i++){
  if( arSh[i].subLabel() == "X" || arSh[i].subLabel() == "x" )continue;
  if( arSh[i].myZoneIndex() == 1 ){// Zone 1
    PLine pLine(arSh[i].plEnvelope());
    arPtSh01.append(pLine.vertexPoints(FALSE));
  }
  else if( arSh[i].myZoneIndex() == 2 ){// Zone 2
    PLine pLine(arSh[i].plEnvelope());
    arPtSh02.append(pLine.vertexPoints(FALSE));
  }
  else if( arSh[i].myZoneIndex() == 3 ){// Zone 3
    PLine pLine(arSh[i].plEnvelope());
    Point3d arPt[] = pLine.vertexPoints(TRUE);
    double dTop;
    int nTopSet = FALSE;
    for(int j=0;j<arPt.length();j++){
      Point3d pt = arPt[j];
      double dDist = vy.dotProduct(pt - el.ptOrg());
      if( !nTopSet ){
        nTopSet = TRUE;
        dTop = dDist;
      }
      else{
        if( (dDist - dTop) > dEps ){
          dTop = dDist;
        }
      }
    }
    arPtSh03.append(el.ptOrg() + vy * dTop);
  }
  else if( arSh[i].myZoneIndex() == 4 ){// Zone 4
    PLine pLine(arSh[i].plEnvelope());
    arPtSh04.append(pLine.vertexPoints(FALSE));
  }
  else if( arSh[i].myZoneIndex() == 5 ){// Zone 5
    PLine pLine(arSh[i].plEnvelope());
    arPtSh05.append(pLine.vertexPoints(FALSE));
  }
  else if( arSh[i].myZoneIndex() == -1 ){// Zone -1
    PLine pLine(arSh[i].plEnvelope());
    arPtSh06.append(pLine.vertexPoints(FALSE));
  }
  else if( arSh[i].myZoneIndex() == -2 ){// Zone -2
    PLine pLine(arSh[i].plEnvelope());
    arPtSh07.append(pLine.vertexPoints(FALSE));
  }
  else if( arSh[i].myZoneIndex() == -3 ){// Zone -3
    PLine pLine(arSh[i].plEnvelope());
    arPtSh08.append(pLine.vertexPoints(FALSE));
  }
  else if( arSh[i].myZoneIndex() == -4 ){// Zone -4
    PLine pLine(arSh[i].plEnvelope());
    arPtSh09.append(pLine.vertexPoints(FALSE));
  }
  else if( arSh[i].myZoneIndex() == -5 ){// Zone -5
    PLine pLine(arSh[i].plEnvelope());
    arPtSh10.append(pLine.vertexPoints(FALSE));
  }
}

TslInst arTsl[] = el.tslInst();
for(int i=0; i<arTsl.length(); i++){
  if(arTsl[i].scriptName() == "SW-Anker" || arTsl[i].scriptName() == "SW-Ankers-Hoh"){
    ElemText arElTxt[] = el.elemTexts();
    for(int j=0;j<arElTxt.length();j++){
      if(arElTxt[j].text() == "Anchor Type A" && arElTxt[j].idRef() == arTsl[i]){
        
        arPtAnchorA.append(arElTxt[j].ptOrg());
      }
      else if(arElTxt[j].text() == "Anchor Type B" && arElTxt[j].idRef() == arTsl[i]){
        arPtAnchorB.append(arElTxt[j].ptOrg());
      }
      else if(arElTxt[j].text() == "Anchor Type C" && arElTxt[j].idRef() == arTsl[i]){
        arPtAnchorC.append(arElTxt[j].ptOrg());
      }
      else if(arElTxt[j].text() == "Anchor Type D" && arElTxt[j].idRef() == arTsl[i]){
        arPtAnchorD.append(arElTxt[j].ptOrg());
      }
      else if(arElTxt[j].text() == "Anchor Type E" && arElTxt[j].idRef() == arTsl[i]){
        arPtAnchorE.append(arElTxt[j].ptOrg());
      }
    }
  }

  if(arTsl[i].scriptName() == "SW-Elektra"){
   // arPtElectra.append(arTsl[i].ptOrg());
    ElemText arElTxt[] = el.elemTexts();
    for(int j=0;j<arElTxt.length();j++){
      if(arElTxt[j].text() == "SW-Elektra-WCD"){
        arPtElectraHor.append(arElTxt[j].ptOrg());
      }
      if(arElTxt[j].text() == "SW-Elektra-Cord"){
        arPtElectraVer.append(arElTxt[j].ptOrg());
      }
    }
  }

  if(arTsl[i].scriptName() == "SW-Loodstroken" || arTsl[i].scriptName() == "SW-DPC-Slabbe"){
    arPtDPCLeft.append(arTsl[i].ptOrg());
  }
}

//Fill array with points for calculation of floorheight.
Point3d arPtHeights[0];
arPtHeights.append(el.ptOrg() + vx * dMaxX + vy * dMinY);
arPtHeights.append(el.ptOrg() + vx * dMaxX + vy * dMaxY);

//Dimension opening
Opening arOp[] = el.opening();
for(int i=0;i<arOp.length();i++){
  PLine plOp = arOp[i].plShape();
  arPtWindow.append(plOp.vertexPoints(TRUE));
  arPtHeights.append(plOp.vertexPoints(TRUE));
}

//Sort points for floor heights.
Line lnHeights(el.ptOrg() + vx * dMaxX, vy);
arPtHeights = lnHeights.projectPoints(arPtHeights);
arPtHeights = lnHeights.orderPoints(arPtHeights);

//Distance to element. 
double dDimLeft = dDimOff;
//Distance to element. 
double dDimBottom = dDimOff;

//Dim Anchor Type A.
if( arPtAnchorA.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtAnchorA);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.projectPoints(arPtDimLeft);
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  Point3d arPtDimL[0];
  for(int i=0; i<(arPtDimLeft.length() - 1);i++){
    if(i==0){
      arPtDimL.append(arPtDimLeft[i]);
    }
    double dBetweenPoints = (arPtDimLeft[i+1] - arPtDimLeft[i]).length();
    if( dBetweenPoints > dEps ){
      arPtDimL.append(arPtDimLeft[i+1]);
    }
  }
  arPtDimLeft= arPtDimL;

  if(arPtDimLeft.length() > 2){
    //Define dimline
    DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, -vx);
    Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
    dimLeft.transformBy(ms2ps);
    //Draw dimline
    dp.draw(dimLeft);
    //Draw name of dimline
    Point3d ptNameLeft = dimLnLeft.ptOrg() - vy * dTextOff;
    ptNameLeft.transformBy(ms2ps);
    dp.draw(T("SW-Anker A"), ptNameLeft, vyps, -vxps, -1, 0);

    //Increase distance for next dimline.
    dDimLeft = dDimLeft + dBetweenDim;
  }


  //Dim on bottom
  Point3d arPtDimBottom[0];
  arPtDimBottom.append(arPtAnchorA);
  //Add extreme points
  arPtDimBottom.append(ptMaxX);
  arPtDimBottom.append(ptMinX);

  //Order points
  arPtDimBottom = lnMsX.projectPoints(arPtDimBottom);
  arPtDimBottom = lnMsX.orderPoints(arPtDimBottom);
  Point3d arPtDimB[0];
  for(int i=0; i<(arPtDimBottom.length() - 1);i++){
    if(i==0){
      arPtDimB.append(arPtDimBottom[i]);
    }
    double dBetweenPoints = (arPtDimBottom[i+1] - arPtDimBottom[i]).length();
    if( dBetweenPoints > dEps ){
      arPtDimB.append(arPtDimBottom[i+1]);
    }
  }
  arPtDimBottom = arPtDimB;

  if(arPtDimBottom.length() > 2){
    //Define dimline
    DimLine dimLnBottom(ptMinY - vy * dDimBottom, vx, vy);
    Dim dimBottom(dimLnBottom, arPtDimBottom, "<>", "<>", _kDimDelta);
    dimBottom.transformBy(ms2ps);
    //Draw dimline
    dp.draw(dimBottom);
    //Draw name of dimline
    Point3d ptNameBottom = el.ptOrg() + vy * dMinY + vx * (dMaxX + dTextOff) - vy * dDimBottom;
    ptNameBottom.transformBy(ms2ps);
    dp.draw(T("SW-Anker A"), ptNameBottom, vxps, vyps, 1, 0);

    //Increase distance for next dimline.
    dDimBottom = dDimBottom + dBetweenDim;
  }
}

//Dim Anchor Type B.
if( arPtAnchorB.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtAnchorB);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.projectPoints(arPtDimLeft);
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  Point3d arPtDimL[0];
  for(int i=0; i<(arPtDimLeft.length() - 1);i++){
    if(i==0){
      arPtDimL.append(arPtDimLeft[i]);
    }
    double dBetweenPoints = (arPtDimLeft[i+1] - arPtDimLeft[i]).length();
    if( dBetweenPoints > dEps ){
      arPtDimL.append(arPtDimLeft[i+1]);
    }
  }
  arPtDimLeft= arPtDimL;

  if(arPtDimLeft.length() > 2){
    //Define dimline
    DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, -vx);
    Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
    dimLeft.transformBy(ms2ps);
    //Draw dimline
    dp.draw(dimLeft);
    //Draw name of dimline
    Point3d ptNameLeft = dimLnLeft.ptOrg() - vy * dTextOff;
    ptNameLeft.transformBy(ms2ps);
    dp.draw(T("SW-Anker B"), ptNameLeft, vyps, -vxps, -1, 0);

    //Increase distance for next dimline.
    dDimLeft = dDimLeft + dBetweenDim;
  }


  //Dim on bottom
  Point3d arPtDimBottom[0];
  arPtDimBottom.append(arPtAnchorB);
  //Add extreme points
  arPtDimBottom.append(ptMaxX);
  arPtDimBottom.append(ptMinX);

  //Order points
  arPtDimBottom = lnMsX.projectPoints(arPtDimBottom);
  arPtDimBottom = lnMsX.orderPoints(arPtDimBottom);
  Point3d arPtDimB[0];
  for(int i=0; i<(arPtDimBottom.length() - 1);i++){
    if(i==0){
      arPtDimB.append(arPtDimBottom[i]);
    }
    double dBetweenPoints = (arPtDimBottom[i+1] - arPtDimBottom[i]).length();
    if( dBetweenPoints > dEps ){
      arPtDimB.append(arPtDimBottom[i+1]);
    }
  }
  arPtDimBottom = arPtDimB;

  if(arPtDimBottom.length() > 2){
    //Define dimline
    DimLine dimLnBottom(el.ptOrg() + vy * dMinY - vy * dDimBottom, vx, vy);
    Dim dimBottom(dimLnBottom, arPtDimBottom, "<>", "<>", _kDimDelta);
    dimBottom.transformBy(ms2ps);
    //Draw dimline
    dp.draw(dimBottom);
    //Draw name of dimline
    Point3d ptNameBottom = ptMinY + vx * (dMaxX + dTextOff) - vy * dDimBottom;
    ptNameBottom.transformBy(ms2ps);
    dp.draw(T("SW-Anker B"), ptNameBottom, vxps, vyps, 1, 0);

    //Increase distance for next dimline.
    dDimBottom = dDimBottom + dBetweenDim;
  }
}

//Dim Anchor Type C.
if( arPtAnchorC.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtAnchorC);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.projectPoints(arPtDimLeft);
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  Point3d arPtDimL[0];
  for(int i=0; i<(arPtDimLeft.length() - 1);i++){
    if(i==0){
      arPtDimL.append(arPtDimLeft[i]);
    }
    double dBetweenPoints = (arPtDimLeft[i+1] - arPtDimLeft[i]).length();
    if( dBetweenPoints > dEps ){
      arPtDimL.append(arPtDimLeft[i+1]);
    }
  }
  arPtDimLeft= arPtDimL;

  if(arPtDimLeft.length() > 2){
    //Define dimline
    DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, -vx);
    Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
    dimLeft.transformBy(ms2ps);
    //Draw dimline
    dp.draw(dimLeft);
    //Draw name of dimline
    Point3d ptNameLeft = dimLnLeft.ptOrg() - vy * dTextOff;
    ptNameLeft.transformBy(ms2ps);
    dp.draw(T("SW-Anker C"), ptNameLeft, vyps, -vxps, -1, 0);

    //Increase distance for next dimline.
    dDimLeft = dDimLeft + dBetweenDim;
  }


  //Dim on bottom
  Point3d arPtDimBottom[0];
  arPtDimBottom.append(arPtAnchorC);
  //Add extreme points
  arPtDimBottom.append(ptMaxX);
  arPtDimBottom.append(ptMinX);

  //Order points
  arPtDimBottom = lnMsX.projectPoints(arPtDimBottom);
  arPtDimBottom = lnMsX.orderPoints(arPtDimBottom);
  Point3d arPtDimB[0];
  for(int i=0; i<(arPtDimBottom.length() - 1);i++){
    if(i==0){
      arPtDimB.append(arPtDimBottom[i]);
    }
    double dBetweenPoints = (arPtDimBottom[i+1] - arPtDimBottom[i]).length();
    if( dBetweenPoints > dEps ){
      arPtDimB.append(arPtDimBottom[i+1]);
    }
  }
  arPtDimBottom = arPtDimB;

  if(arPtDimBottom.length() > 2){
    //Define dimline
    DimLine dimLnBottom(el.ptOrg() + vy * dMinY - vy * dDimBottom, vx, vy);
    Dim dimBottom(dimLnBottom, arPtDimBottom, "<>", "<>", _kDimDelta);
    dimBottom.transformBy(ms2ps);
    //Draw dimline
    dp.draw(dimBottom);
    //Draw name of dimline
    Point3d ptNameBottom = ptMinY + vx * (dMaxX + dTextOff) - vy * dDimBottom;
    ptNameBottom.transformBy(ms2ps);
    dp.draw(T("SW-Anker C"), ptNameBottom, vxps, vyps, 1, 0);

    //Increase distance for next dimline.
    dDimBottom = dDimBottom + dBetweenDim;
  }
}

//Dim Anchor Type D.
if( arPtAnchorD.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtAnchorD);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.projectPoints(arPtDimLeft);
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  Point3d arPtDimL[0];
  for(int i=0; i<(arPtDimLeft.length() - 1);i++){
    if(i==0){
      arPtDimL.append(arPtDimLeft[i]);
    }
    double dBetweenPoints = (arPtDimLeft[i+1] - arPtDimLeft[i]).length();
    if( dBetweenPoints > dEps ){
      arPtDimL.append(arPtDimLeft[i+1]);
    }
  }
  arPtDimLeft= arPtDimL;

  if(arPtDimLeft.length() > 2){
    //Define dimline
    DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, -vx);
    Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
    dimLeft.transformBy(ms2ps);
    //Draw dimline
    dp.draw(dimLeft);
    //Draw name of dimline
    Point3d ptNameLeft = dimLnLeft.ptOrg() - vy * dTextOff;
    ptNameLeft.transformBy(ms2ps);
    dp.draw(T("SW-Anker D"), ptNameLeft, vyps, -vxps, -1, 0);

    //Increase distance for next dimline.
    dDimLeft = dDimLeft + dBetweenDim;
  }


  //Dim on bottom
  Point3d arPtDimBottom[0];
  arPtDimBottom.append(arPtAnchorD);
  //Add extreme points
  arPtDimBottom.append(ptMaxX);
  arPtDimBottom.append(ptMinX);

  //Order points
  arPtDimBottom = lnMsX.projectPoints(arPtDimBottom);
  arPtDimBottom = lnMsX.orderPoints(arPtDimBottom);
  Point3d arPtDimB[0];
  for(int i=0; i<(arPtDimBottom.length() - 1);i++){
    if(i==0){
      arPtDimB.append(arPtDimBottom[i]);
    }
    double dBetweenPoints = (arPtDimBottom[i+1] - arPtDimBottom[i]).length();
    if( dBetweenPoints > dEps ){
      arPtDimB.append(arPtDimBottom[i+1]);
    }
  }
  arPtDimBottom = arPtDimB;

  if(arPtDimBottom.length() > 2){
    //Define dimline
    DimLine dimLnBottom(ptMinY - vy * dDimBottom, vx, vy);
    Dim dimBottom(dimLnBottom, arPtDimBottom, "<>", "<>", _kDimDelta);
    dimBottom.transformBy(ms2ps);
    //Draw dimline
    dp.draw(dimBottom);
    //Draw name of dimline
    Point3d ptNameBottom = el.ptOrg() + vy * dMinY + vx * (dMaxX + dTextOff) - vy * dDimBottom;
    ptNameBottom.transformBy(ms2ps);
    dp.draw(T("SW-Anker D"), ptNameBottom, vxps, vyps, 1, 0);

    //Increase distance for next dimline.
    dDimBottom = dDimBottom + dBetweenDim;
  }
}

//Dim Anchor Type E.
if( arPtAnchorE.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtAnchorE);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.projectPoints(arPtDimLeft);
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  Point3d arPtDimL[0];
  for(int i=0; i<(arPtDimLeft.length() - 1);i++){
    if(i==0){
      arPtDimL.append(arPtDimLeft[i]);
    }
    double dBetweenPoints = (arPtDimLeft[i+1] - arPtDimLeft[i]).length();
    if( dBetweenPoints > dEps ){
      arPtDimL.append(arPtDimLeft[i+1]);
    }
  }
  arPtDimLeft= arPtDimL;

  if(arPtDimLeft.length() > 2){
    //Define dimline
    DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, -vx);
    Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
    dimLeft.transformBy(ms2ps);
    //Draw dimline
    dp.draw(dimLeft);
    //Draw name of dimline
    Point3d ptNameLeft = dimLnLeft.ptOrg() - vy * dTextOff;
    ptNameLeft.transformBy(ms2ps);
    dp.draw(T("SW-Anker E"), ptNameLeft, vyps, -vxps, -1, 0);

    //Increase distance for next dimline.
    dDimLeft = dDimLeft + dBetweenDim;
  }


  //Dim on bottom
  Point3d arPtDimBottom[0];
  arPtDimBottom.append(arPtAnchorE);
  //Add extreme points
  arPtDimBottom.append(ptMaxX);
  arPtDimBottom.append(ptMinX);

  //Order points
  arPtDimBottom = lnMsX.projectPoints(arPtDimBottom);
  arPtDimBottom = lnMsX.orderPoints(arPtDimBottom);
  Point3d arPtDimB[0];
  for(int i=0; i<(arPtDimBottom.length() - 1);i++){
    if(i==0){
      arPtDimB.append(arPtDimBottom[i]);
    }
    double dBetweenPoints = (arPtDimBottom[i+1] - arPtDimBottom[i]).length();
    if( dBetweenPoints > dEps ){
      arPtDimB.append(arPtDimBottom[i+1]);
    }
  }
  arPtDimBottom = arPtDimB;

  if(arPtDimBottom.length() > 2){
    //Define dimline
    DimLine dimLnBottom(el.ptOrg() + vy * dMinY - vy * dDimBottom, vx, vy);
    Dim dimBottom(dimLnBottom, arPtDimBottom, "<>", "<>", _kDimDelta);
    dimBottom.transformBy(ms2ps);
    //Draw dimline
    dp.draw(dimBottom);
    //Draw name of dimline
    Point3d ptNameBottom = ptMinY + vx * (dMaxX + dTextOff) - vy * dDimBottom;
    ptNameBottom.transformBy(ms2ps);
    dp.draw(T("SW-Anker E"), ptNameBottom, vxps, vyps, 1, 0);

    //Increase distance for next dimline.
    dDimBottom = dDimBottom + dBetweenDim;
  }
}

//Dim DPC.
if( arPtDPCLeft.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtDPCLeft);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.projectPoints(arPtDimLeft);
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  Point3d arPtDimL[0];
  for(int i=0; i<(arPtDimLeft.length() - 1);i++){
    if(i==0){
      arPtDimL.append(arPtDimLeft[i]);
    }
    double dBetweenPoints = (arPtDimLeft[i+1] - arPtDimLeft[i]).length();
    if( dBetweenPoints > dEps ){
      arPtDimL.append(arPtDimLeft[i+1]);
    }
  }
  arPtDimLeft= arPtDimL;

  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, -vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(ms2ps);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptNameLeft = dimLnLeft.ptOrg() - vy * dTextOff;
  ptNameLeft.transformBy(ms2ps);
  dp.draw(T("Slabbes"), ptNameLeft, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;

  //Dim horizontal.
  for(int i=0; i<arTsl.length(); i++){
    if(arTsl[i].scriptName() == "SW-Loodstroken" || arTsl[i].scriptName() == "SW-DPC-Slabbe"){
      //Dim on bottom
      Point3d arPtDimBottom[0];
      arPtDimBottom.append(arTsl[i].gripPoint(0));
      arPtDimBottom.append(arTsl[i].gripPoint(1));
      //Add extreme points
      arPtDimBottom.append(ptMinX);
      arPtDimBottom.append(ptMaxX);

      arPtDimBottom = lnMsX.orderPoints(arPtDimBottom);
      //Determine place of text befor points are projected
      Point3d ptNameBottom = arPtDimBottom[arPtDimBottom.length()-1] + vx * dTextOff + vy * U(50);
      ptNameBottom = ptNameBottom + vy * vy.dotProduct(arTsl[i].gripPoint(0) - ptNameBottom);
      //Project points
      arPtDimBottom = lnMsX.projectPoints(arPtDimBottom);
      
      //Define dimline
      DimLine dimLnBottom(arTsl[i].ptOrg() + vy * U(50), vx, vy);
      Dim dimBottom(dimLnBottom, arPtDimBottom, "<>", "<>", _kDimDelta);
      dimBottom.transformBy(ms2ps);
      //Draw dimline
      dp.draw(dimBottom);
      //Draw name of dimline
      
      ptNameBottom.transformBy(ms2ps);ptNameBottom.vis(1);
      dp.draw(arTsl[i].scriptName(), ptNameBottom, vxps, vyps, 1, 0);
    }
  }
}

//Dim zone 0
DimLine dimTempLeft(ptMinX, vy, vx);
Point3d arPtDimTemp[0];
arPtDimTemp.append(dimTempLeft.collectDimPoints(arBm, _kCenter));
if( arPtDimTemp.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtDimTemp);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.projectPoints(arPtDimLeft);
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  Point3d arPtDimL[0];
  for(int i=0; i<(arPtDimLeft.length() - 1);i++){
    if(i==0){
      arPtDimL.append(arPtDimLeft[i]);
    }
    double dBetweenPoints = (arPtDimLeft[i+1] - arPtDimLeft[i]).length();
    if( dBetweenPoints > dEps ){
      arPtDimL.append(arPtDimLeft[i+1]);
    }
  }
  arPtDimLeft= arPtDimL;

  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, -vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(ms2ps);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptName = dimLnLeft.ptOrg() - vy * dTextOff;
  ptName.transformBy(ms2ps);
  dp.draw(T("H.o.h. afstand stijlen"), ptName, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;
}

DimLine dimTempBottom(ptMaxY, vx, -vy);
arPtDimTemp.setLength(0);
arPtDimTemp.append(dimTempBottom.collectDimPoints(arBmToDim, _kCenter));
if( arPtDimTemp.length() > 0 ){
  //Dim on Bottom
  Point3d arPtDimBottom[0];
  arPtDimBottom.append(arPtDimTemp);
  //Add extreme points
  arPtDimBottom.append(ptMaxX);
  arPtDimBottom.append(ptMinX);

  //Order points
  arPtDimBottom = lnMsX.projectPoints(arPtDimBottom);
  arPtDimBottom = lnMsX.orderPoints(arPtDimBottom);
  Point3d arPtDimB[0];
  for(int i=0; i<(arPtDimBottom.length() - 1);i++){
    if(i==0){
      arPtDimB.append(arPtDimBottom[i]);
    }
    double dBetweenPoints = (arPtDimBottom[i+1] - arPtDimBottom[i]).length();
    if( dBetweenPoints > dEps ){
      arPtDimB.append(arPtDimBottom[i+1]);
    }
  }
  arPtDimBottom = arPtDimB;

  //Define dimline
  DimLine dimLnBottom(ptMinY - vy * dDimBottom, vx, vy);
  Dim dimBottom(dimLnBottom, arPtDimBottom, "<>", "<>", _kDimDelta);
  dimBottom.transformBy(ms2ps);
  //Draw dimline
  dp.draw(dimBottom);
  //Draw name of dimline
  Point3d ptNameBottom = el.ptOrg() + vy * dMinY + vx * (dMaxX + dTextOff) - vy * dDimBottom;
  ptNameBottom.transformBy(ms2ps);
  dp.draw(T("H.o.h. afstand stijlen"), ptNameBottom, vxps, vyps, 1, 0);

  //Increase distance for next dimline.
  dDimBottom = dDimBottom + dBetweenDim;
}

//Dim zone 1
//if( arPtSh01.length() > 0 ){
//  Point3d arPtDimLeft[0];
//  arPtDimLeft.append(arPtSh01);
  //Add extreme points
//  arPtDimLeft.append(ptMaxY);
//  arPtDimLeft.append(ptMinY);

  //Order points
//  arPtDimLeft = lnMsY.projectPoints(arPtDimLeft);
//  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
//  Point3d arPtDimL[0];
//  for(int i=0; i<(arPtDimLeft.length() - 1);i++){
//    if(i==0){
//      arPtDimL.append(arPtDimLeft[i]);
//    }
//    double dBetweenPoints = (arPtDimLeft[i+1] - arPtDimLeft[i]).length();
//    if( dBetweenPoints > dEps ){
//      arPtDimL.append(arPtDimLeft[i+1]);
//    }
//  }
//  arPtDimLeft= arPtDimL;

  //Define dimline
//  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, -vx);
//  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
//  dimLeft.transformBy(ms2ps);
  //Draw dimline
//  dp.draw(dimLeft);
  //Draw name of dimline
//  Point3d ptName = dimLnLeft.ptOrg() - vy * dTextOff;
//  ptName.transformBy(ms2ps);
//  dp.draw(el.zone(1).material(), ptName, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
//  dDimLeft = dDimLeft + dBetweenDim;

  
  //Dim on Bottom
//  Point3d arPtDimBottom[0];
//  arPtDimBottom.append(arPtSh01);
  //Add extreme points
//  arPtDimBottom.append(ptMaxX);
//  arPtDimBottom.append(ptMinX);

  //Order points
//  arPtDimBottom = lnMsX.projectPoints(arPtDimBottom);
//  arPtDimBottom = lnMsX.orderPoints(arPtDimBottom);
//  Point3d arPtDimB[0];
//  for(int i=0; i<(arPtDimBottom.length() - 1);i++){
//    if(i==0){
//      arPtDimB.append(arPtDimBottom[i]);
//    }
//    double dBetweenPoints = (arPtDimBottom[i+1] - arPtDimBottom[i]).length();
//   if( dBetweenPoints > dEps ){
//      arPtDimB.append(arPtDimBottom[i+1]);
//    }
//  }
//  arPtDimBottom = arPtDimB;

  //Define dimline
//  DimLine dimLnBottom(ptMinY - vy * dDimBottom, vx, vy);
//  Dim dimBottom(dimLnBottom, arPtDimBottom, "<>", "<>", _kDimDelta);
//  dimBottom.transformBy(ms2ps);
  //Draw dimline
//  dp.draw(dimBottom);
  //Draw name of dimline
//  Point3d ptNameBottom = el.ptOrg() + vy * dMinY + vx * (dMaxX + dTextOff) - vy * dDimBottom;
//  ptNameBottom.transformBy(ms2ps);
//  dp.draw(el.zone(1).material(), ptNameBottom, vxps, vyps, 1, 0);

  //Increase distance for next dimline.
//  dDimBottom = dDimBottom + dBetweenDim;
//}

//Dim zone 2
//if( arPtSh02.length() > 0 ){
//  Point3d arPtDimLeft[0];
//  arPtDimLeft.append(arPtSh02);
  //Add extreme points
//  arPtDimLeft.append(ptMaxY);
//  arPtDimLeft.append(ptMinY);

  //Order points
//  arPtDimLeft = lnMsY.projectPoints(arPtDimLeft);
//  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
//  Point3d arPtDimL[0];
//  for(int i=0; i<(arPtDimLeft.length() - 1);i++){
//    if(i==0){
//      arPtDimL.append(arPtDimLeft[i]);
//    }
//    double dBetweenPoints = (arPtDimLeft[i+1] - arPtDimLeft[i]).length();
//    if( dBetweenPoints > dEps ){
//      arPtDimL.append(arPtDimLeft[i+1]);
//    }
//  }
//  arPtDimLeft= arPtDimL;

  //Define dimline
//  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, -vx);
//  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
//  dimLeft.transformBy(ms2ps);
  //Draw dimline
//  dp.draw(dimLeft);
  //Draw name of dimline
//  Point3d ptName = dimLnLeft.ptOrg() - vy * dTextOff;
//  ptName.transformBy(ms2ps);
//  dp.draw(el.zone(2).material(), ptName, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
//  dDimLeft = dDimLeft + dBetweenDim;

  
  //Dim on Bottom
//  Point3d arPtDimBottom[0];
//  arPtDimBottom.append(arPtSh02);
  //Add extreme points
//  arPtDimBottom.append(ptMaxX);
//  arPtDimBottom.append(ptMinX);

  //Order points
//  arPtDimBottom = lnMsX.projectPoints(arPtDimBottom);
//  arPtDimBottom = lnMsX.orderPoints(arPtDimBottom);
//  Point3d arPtDimB[0];
//  for(int i=0; i<(arPtDimBottom.length() - 1);i++){
//   if(i==0){
//      arPtDimB.append(arPtDimBottom[i]);
//    }
//    double dBetweenPoints = (arPtDimBottom[i+1] - arPtDimBottom[i]).length();
//    if( dBetweenPoints > dEps ){
//      arPtDimB.append(arPtDimBottom[i+1]);
//    }
//  }
// arPtDimBottom = arPtDimB;

  //Define dimline
//  DimLine dimLnBottom(ptMinY - vy * dDimBottom, vx, vy);
//  Dim dimBottom(dimLnBottom, arPtDimBottom, "<>", "<>", _kDimDelta);
//  dimBottom.transformBy(ms2ps);
  //Draw dimline
//  dp.draw(dimBottom);
  //Draw name of dimline
//  Point3d ptNameBottom = el.ptOrg() + vy * dMinY + vx * (dMaxX + dTextOff) - vy * dDimBottom;
//  ptNameBottom.transformBy(ms2ps);
//  dp.draw(el.zone(2).material(), ptNameBottom, vxps, vyps, 1, 0);

  //Increase distance for next dimline.
//  dDimBottom = dDimBottom + dBetweenDim;
//}

//Dim zone 3
if( arPtSh03.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtSh03);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.projectPoints(arPtDimLeft);
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  Point3d arPtDimL[0];
  for(int i=0; i<(arPtDimLeft.length() - 1);i++){
    if(i==0){
      arPtDimL.append(arPtDimLeft[i]);
    }
    double dBetweenPoints = (arPtDimLeft[i+1] - arPtDimLeft[i]).length();
    if( dBetweenPoints > dEps ){
      arPtDimL.append(arPtDimLeft[i+1]);
    }
  }
  arPtDimLeft= arPtDimL;

  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, -vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(ms2ps);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptName = dimLnLeft.ptOrg() - vy * dTextOff;
  ptName.transformBy(ms2ps);
  dp.draw(el.zone(3).material(), ptName, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;

  
  //Dim on Bottom
  Point3d arPtDimBottom[0];
  arPtDimBottom.append(arPtSh03);
  //Add extreme points
  arPtDimBottom.append(ptMaxX);
  arPtDimBottom.append(ptMinX);

  //Order points
  arPtDimBottom = lnMsX.projectPoints(arPtDimBottom);
  arPtDimBottom = lnMsX.orderPoints(arPtDimBottom);
  Point3d arPtDimB[0];
  for(int i=0; i<(arPtDimBottom.length() - 1);i++){
    if(i==0){
      arPtDimB.append(arPtDimBottom[i]);
    }
    double dBetweenPoints = (arPtDimBottom[i+1] - arPtDimBottom[i]).length();
    if( dBetweenPoints > dEps ){
      arPtDimB.append(arPtDimBottom[i+1]);
    }
  }
  arPtDimBottom = arPtDimB;

  //Define dimline
  DimLine dimLnBottom(ptMinY - vy * dDimBottom, vx, vy);
  Dim dimBottom(dimLnBottom, arPtDimBottom, "<>", "<>", _kDimDelta);
  dimBottom.transformBy(ms2ps);
  //Draw dimline
  dp.draw(dimBottom);
  //Draw name of dimline
  Point3d ptNameBottom = el.ptOrg() + vy * dMinY + vx * (dMaxX + dTextOff) - vy * dDimBottom;
  ptNameBottom.transformBy(ms2ps);
  dp.draw(el.zone(3).material(), ptNameBottom, vxps, vyps, 1, 0);

  //Increase distance for next dimline.
  dDimBottom = dDimBottom + dBetweenDim;
}

//Dim zone 4
if( arPtSh04.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtSh04);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.projectPoints(arPtDimLeft);
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  Point3d arPtDimL[0];
  for(int i=0; i<(arPtDimLeft.length() - 1);i++){
    if(i==0){
      arPtDimL.append(arPtDimLeft[i]);
    }
    double dBetweenPoints = (arPtDimLeft[i+1] - arPtDimLeft[i]).length();
    if( dBetweenPoints > dEps ){
      arPtDimL.append(arPtDimLeft[i+1]);
    }
  }
  arPtDimLeft= arPtDimL;

  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, -vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(ms2ps);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptName = dimLnLeft.ptOrg() - vy * dTextOff;
  ptName.transformBy(ms2ps);
  dp.draw(el.zone(4).material(), ptName, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;

  
  //Dim on Bottom
  Point3d arPtDimBottom[0];
  arPtDimBottom.append(arPtSh04);
  //Add extreme points
  arPtDimBottom.append(ptMaxX);
  arPtDimBottom.append(ptMinX);

  //Order points
  arPtDimBottom = lnMsX.projectPoints(arPtDimBottom);
  arPtDimBottom = lnMsX.orderPoints(arPtDimBottom);
  Point3d arPtDimB[0];
  for(int i=0; i<(arPtDimBottom.length() - 1);i++){
    if(i==0){
      arPtDimB.append(arPtDimBottom[i]);
    }
    double dBetweenPoints = (arPtDimBottom[i+1] - arPtDimBottom[i]).length();
    if( dBetweenPoints > dEps ){
      arPtDimB.append(arPtDimBottom[i+1]);
    }
  }
  arPtDimBottom = arPtDimB;

  //Define dimline
  DimLine dimLnBottom(ptMinY - vy * dDimBottom, vx, vy);
  Dim dimBottom(dimLnBottom, arPtDimBottom, "<>", "<>", _kDimDelta);
  dimBottom.transformBy(ms2ps);
  //Draw dimline
  dp.draw(dimBottom);
  //Draw name of dimline
  Point3d ptNameBottom = el.ptOrg() + vy * dMinY + vx * (dMaxX + dTextOff) - vy * dDimBottom;
  ptNameBottom.transformBy(ms2ps);
  dp.draw(el.zone(4).material(), ptNameBottom, vxps, vyps, 1, 0);

  //Increase distance for next dimline.
  dDimBottom = dDimBottom + dBetweenDim;
}

//Dim zone 5
if( arPtSh05.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtSh05);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.projectPoints(arPtDimLeft);
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  Point3d arPtDimL[0];
  for(int i=0; i<(arPtDimLeft.length() - 1);i++){
    if(i==0){
      arPtDimL.append(arPtDimLeft[i]);
    }
    double dBetweenPoints = (arPtDimLeft[i+1] - arPtDimLeft[i]).length();
    if( dBetweenPoints > dEps ){
      arPtDimL.append(arPtDimLeft[i+1]);
    }
  }
  arPtDimLeft= arPtDimL;

  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, -vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(ms2ps);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptName = dimLnLeft.ptOrg() - vy * dTextOff;
  ptName.transformBy(ms2ps);
  dp.draw(el.zone(5).material(), ptName, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;

  
  //Dim on Bottom
  Point3d arPtDimBottom[0];
  arPtDimBottom.append(arPtSh05);
  //Add extreme points
  arPtDimBottom.append(ptMaxX);
  arPtDimBottom.append(ptMinX);

  //Order points
  arPtDimBottom = lnMsX.projectPoints(arPtDimBottom);
  arPtDimBottom = lnMsX.orderPoints(arPtDimBottom);
  Point3d arPtDimB[0];
  for(int i=0; i<(arPtDimBottom.length() - 1);i++){
    if(i==0){
      arPtDimB.append(arPtDimBottom[i]);
    }
    double dBetweenPoints = (arPtDimBottom[i+1] - arPtDimBottom[i]).length();
    if( dBetweenPoints > dEps ){
      arPtDimB.append(arPtDimBottom[i+1]);
    }
  }
  arPtDimBottom = arPtDimB;

  //Define dimline
  DimLine dimLnBottom(ptMinY - vy * dDimBottom, vx, vy);
  Dim dimBottom(dimLnBottom, arPtDimBottom, "<>", "<>", _kDimDelta);
  dimBottom.transformBy(ms2ps);
  //Draw dimline
  dp.draw(dimBottom);
  //Draw name of dimline
  Point3d ptNameBottom = el.ptOrg() + vy * dMinY + vx * (dMaxX + dTextOff) - vy * dDimBottom;
  ptNameBottom.transformBy(ms2ps);
  dp.draw(el.zone(5).material(), ptNameBottom, vxps, vyps, 1, 0);

  //Increase distance for next dimline.
  dDimBottom = dDimBottom + dBetweenDim;
}

//Dim zone -1.
if( arPtSh06.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtSh06);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.projectPoints(arPtDimLeft);
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  Point3d arPtDimL[0];
  for(int i=0; i<(arPtDimLeft.length() - 1);i++){
    if(i==0){
      arPtDimL.append(arPtDimLeft[i]);
    }
    double dBetweenPoints = (arPtDimLeft[i+1] - arPtDimLeft[i]).length();
    if( dBetweenPoints > dEps ){
      arPtDimL.append(arPtDimLeft[i+1]);
    }
  }
  arPtDimLeft= arPtDimL;

  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, -vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(ms2ps);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptNameLeft = dimLnLeft.ptOrg() - vy * dTextOff;
  ptNameLeft.transformBy(ms2ps);
  dp.draw(el.zone(-1).material(), ptNameLeft, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;


  //Dim on bottom
  Point3d arPtDimBottom[0];
  arPtDimBottom.append(arPtSh06);
  //Add extreme points
  arPtDimBottom.append(ptMaxX);
  arPtDimBottom.append(ptMinX);

  //Order points
  arPtDimBottom = lnMsX.projectPoints(arPtDimBottom);
  arPtDimBottom = lnMsX.orderPoints(arPtDimBottom);
  Point3d arPtDimB[0];
  for(int i=0; i<(arPtDimBottom.length() - 1);i++){
    if(i==0){
      arPtDimB.append(arPtDimBottom[i]);
    }
    double dBetweenPoints = (arPtDimBottom[i+1] - arPtDimBottom[i]).length();
    if( dBetweenPoints > dEps ){
      arPtDimB.append(arPtDimBottom[i+1]);
    }
  }
  arPtDimBottom = arPtDimB;

  //Define dimline
  DimLine dimLnBottom(ptMinY - vy * dDimBottom, vx, vy);
  Dim dimBottom(dimLnBottom, arPtDimBottom, "<>", "<>", _kDimDelta);
  dimBottom.transformBy(ms2ps);
  //Draw dimline
  dp.draw(dimBottom);
  //Draw name of dimline
  Point3d ptNameBottom = el.ptOrg() + vy * dMinY + vx * (dMaxX + dTextOff) - vy * dDimBottom;
  ptNameBottom.transformBy(ms2ps);
  dp.draw(el.zone(-1).material(), ptNameBottom, vxps, vyps, 1, 0);

  //Increase distance for next dimline.
  dDimBottom = dDimBottom + dBetweenDim;
}

//Dim zone 7
if( arPtSh07.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtSh07);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.projectPoints(arPtDimLeft);
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  Point3d arPtDimL[0];
  for(int i=0; i<(arPtDimLeft.length() - 1);i++){
    if(i==0){
      arPtDimL.append(arPtDimLeft[i]);
    }
    double dBetweenPoints = (arPtDimLeft[i+1] - arPtDimLeft[i]).length();
    if( dBetweenPoints > dEps ){
      arPtDimL.append(arPtDimLeft[i+1]);
    }
  }
  arPtDimLeft= arPtDimL;

  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, -vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(ms2ps);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptName = dimLnLeft.ptOrg() - vy * dTextOff;
  ptName.transformBy(ms2ps);
  dp.draw(el.zone(-2).material(), ptName, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;

  
  //Dim on Bottom
  Point3d arPtDimBottom[0];
  arPtDimBottom.append(arPtSh07);
  //Add extreme points
  arPtDimBottom.append(ptMaxX);
  arPtDimBottom.append(ptMinX);

  //Order points
  arPtDimBottom = lnMsX.projectPoints(arPtDimBottom);
  arPtDimBottom = lnMsX.orderPoints(arPtDimBottom);
  Point3d arPtDimB[0];
  for(int i=0; i<(arPtDimBottom.length() - 1);i++){
    if(i==0){
      arPtDimB.append(arPtDimBottom[i]);
    }
    double dBetweenPoints = (arPtDimBottom[i+1] - arPtDimBottom[i]).length();
    if( dBetweenPoints > dEps ){
      arPtDimB.append(arPtDimBottom[i+1]);
    }
  }
  arPtDimBottom = arPtDimB;

  //Define dimline
  DimLine dimLnBottom(ptMinY - vy * dDimBottom, vx, vy);
  Dim dimBottom(dimLnBottom, arPtDimBottom, "<>", "<>", _kDimDelta);
  dimBottom.transformBy(ms2ps);
  //Draw dimline
  dp.draw(dimBottom);
  //Draw name of dimline
  Point3d ptNameBottom = el.ptOrg() + vy * dMinY + vx * (dMaxX + dTextOff) - vy * dDimBottom;
  ptNameBottom.transformBy(ms2ps);
  dp.draw(el.zone(-2).material(), ptNameBottom, vxps, vyps, 1, 0);

  //Increase distance for next dimline.
  dDimBottom = dDimBottom + dBetweenDim;
}

//Dim zone 8
if( arPtSh08.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtSh08);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.projectPoints(arPtDimLeft);
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  Point3d arPtDimL[0];
  for(int i=0; i<(arPtDimLeft.length() - 1);i++){
    if(i==0){
      arPtDimL.append(arPtDimLeft[i]);
    }
    double dBetweenPoints = (arPtDimLeft[i+1] - arPtDimLeft[i]).length();
    if( dBetweenPoints > dEps ){
      arPtDimL.append(arPtDimLeft[i+1]);
    }
  }
  arPtDimLeft= arPtDimL;

  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, -vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(ms2ps);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptName = dimLnLeft.ptOrg() - vy * dTextOff;
  ptName.transformBy(ms2ps);
  dp.draw(el.zone(-3).material(), ptName, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;

  
  //Dim on Bottom
  Point3d arPtDimBottom[0];
  arPtDimBottom.append(arPtSh08);
  //Add extreme points
  arPtDimBottom.append(ptMaxX);
  arPtDimBottom.append(ptMinX);

  //Order points
  arPtDimBottom = lnMsX.projectPoints(arPtDimBottom);
  arPtDimBottom = lnMsX.orderPoints(arPtDimBottom);
  Point3d arPtDimB[0];
  for(int i=0; i<(arPtDimBottom.length() - 1);i++){
    if(i==0){
      arPtDimB.append(arPtDimBottom[i]);
    }
    double dBetweenPoints = (arPtDimBottom[i+1] - arPtDimBottom[i]).length();
    if( dBetweenPoints > dEps ){
      arPtDimB.append(arPtDimBottom[i+1]);
    }
  }
  arPtDimBottom = arPtDimB;

  //Define dimline
  DimLine dimLnBottom(ptMinY - vy * dDimBottom, vx, vy);
  Dim dimBottom(dimLnBottom, arPtDimBottom, "<>", "<>", _kDimDelta);
  dimBottom.transformBy(ms2ps);
  //Draw dimline
  dp.draw(dimBottom);
  //Draw name of dimline
  Point3d ptNameBottom = el.ptOrg() + vy * dMinY + vx * (dMaxX + dTextOff) - vy * dDimBottom;
  ptNameBottom.transformBy(ms2ps);
  dp.draw(el.zone(-3).material(), ptNameBottom, vxps, vyps, 1, 0);

  //Increase distance for next dimline.
  dDimBottom = dDimBottom + dBetweenDim;
}

//Dim zone 9
if( arPtSh09.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtSh09);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.projectPoints(arPtDimLeft);
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  Point3d arPtDimL[0];
  for(int i=0; i<(arPtDimLeft.length() - 1);i++){
    if(i==0){
      arPtDimL.append(arPtDimLeft[i]);
    }
    double dBetweenPoints = (arPtDimLeft[i+1] - arPtDimLeft[i]).length();
    if( dBetweenPoints > dEps ){
      arPtDimL.append(arPtDimLeft[i+1]);
    }
  }
  arPtDimLeft= arPtDimL;

  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, -vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(ms2ps);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptName = dimLnLeft.ptOrg() - vy * dTextOff;
  ptName.transformBy(ms2ps);
  dp.draw(el.zone(-4).material(), ptName, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;

  
  //Dim on Bottom
  Point3d arPtDimBottom[0];
  arPtDimBottom.append(arPtSh09);
  //Add extreme points
  arPtDimBottom.append(ptMaxX);
  arPtDimBottom.append(ptMinX);

  //Order points
  arPtDimBottom = lnMsX.projectPoints(arPtDimBottom);
  arPtDimBottom = lnMsX.orderPoints(arPtDimBottom);
  Point3d arPtDimB[0];
  for(int i=0; i<(arPtDimBottom.length() - 1);i++){
    if(i==0){
      arPtDimB.append(arPtDimBottom[i]);
    }
    double dBetweenPoints = (arPtDimBottom[i+1] - arPtDimBottom[i]).length();
    if( dBetweenPoints > dEps ){
      arPtDimB.append(arPtDimBottom[i+1]);
    }
  }
  arPtDimBottom = arPtDimB;

  //Define dimline
  DimLine dimLnBottom(ptMinY - vy * dDimBottom, vx, vy);
  Dim dimBottom(dimLnBottom, arPtDimBottom, "<>", "<>", _kDimDelta);
  dimBottom.transformBy(ms2ps);
  //Draw dimline
  dp.draw(dimBottom);
  //Draw name of dimline
  Point3d ptNameBottom = el.ptOrg() + vy * dMinY + vx * (dMaxX + dTextOff) - vy * dDimBottom;
  ptNameBottom.transformBy(ms2ps);
  dp.draw(el.zone(-4).material(), ptNameBottom, vxps, vyps, 1, 0);

  //Increase distance for next dimline.
  dDimBottom = dDimBottom + dBetweenDim;
}

//Dim zone 10
if( arPtSh10.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtSh10);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.projectPoints(arPtDimLeft);
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  Point3d arPtDimL[0];
  for(int i=0; i<(arPtDimLeft.length() - 1);i++){
    if(i==0){
      arPtDimL.append(arPtDimLeft[i]);
    }
    double dBetweenPoints = (arPtDimLeft[i+1] - arPtDimLeft[i]).length();
    if( dBetweenPoints > dEps ){
      arPtDimL.append(arPtDimLeft[i+1]);
    }
  }
  arPtDimLeft= arPtDimL;

  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, -vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(ms2ps);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptName = dimLnLeft.ptOrg() - vy * dTextOff;
  ptName.transformBy(ms2ps);
  dp.draw(el.zone(-5).material(), ptName, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;

  
  //Dim on Bottom
  Point3d arPtDimBottom[0];
  arPtDimBottom.append(arPtSh10);
  //Add extreme points
  arPtDimBottom.append(ptMaxX);
  arPtDimBottom.append(ptMinX);

  //Order points
  arPtDimBottom = lnMsX.projectPoints(arPtDimBottom);
  arPtDimBottom = lnMsX.orderPoints(arPtDimBottom);
  Point3d arPtDimB[0];
  for(int i=0; i<(arPtDimBottom.length() - 1);i++){
    if(i==0){
      arPtDimB.append(arPtDimBottom[i]);
    }
    double dBetweenPoints = (arPtDimBottom[i+1] - arPtDimBottom[i]).length();
    if( dBetweenPoints > dEps ){
      arPtDimB.append(arPtDimBottom[i+1]);
    }
  }
  arPtDimBottom = arPtDimB;

  //Define dimline
  DimLine dimLnBottom(ptMinY - vy * dDimBottom, vx, vy);
  Dim dimBottom(dimLnBottom, arPtDimBottom, "<>", "<>", _kDimDelta);
  dimBottom.transformBy(ms2ps);
  //Draw dimline
  dp.draw(dimBottom);
  //Draw name of dimline
  Point3d ptNameBottom = el.ptOrg() + vy * dMinY + vx * (dMaxX + dTextOff) - vy * dDimBottom;
  ptNameBottom.transformBy(ms2ps);
  dp.draw(el.zone(-5).material(), ptNameBottom, vxps, vyps, 1, 0);

  //Increase distance for next dimline.
  dDimBottom = dDimBottom + dBetweenDim;
}

//Dim element
if( TRUE ){//Always drawn
  Point3d arPtDimLeft[0];
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.projectPoints(arPtDimLeft);
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  Point3d arPtDimL[0];
  for(int i=0; i<(arPtDimLeft.length() - 1);i++){
    if(i==0){
      arPtDimL.append(arPtDimLeft[i]);
    }
    double dBetweenPoints = (arPtDimLeft[i+1] - arPtDimLeft[i]).length();
    if( dBetweenPoints > dEps ){
      arPtDimL.append(arPtDimLeft[i+1]);
    }
  }
  arPtDimLeft= arPtDimL;

  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, -vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(ms2ps);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptName = dimLnLeft.ptOrg() - vy * dTextOff;
  ptName.transformBy(ms2ps);
  dp.draw(T("Totaallengte"), ptName, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;

  
  //Dim on Bottom
  Point3d arPtDimBottom[0];
  //Add extreme points
  arPtDimBottom.append(ptMaxX);
  arPtDimBottom.append(ptMinX);

  //Order points
  arPtDimBottom = lnMsX.projectPoints(arPtDimBottom);
  arPtDimBottom = lnMsX.orderPoints(arPtDimBottom);
  Point3d arPtDimB[0];
  for(int i=0; i<(arPtDimBottom.length() - 1);i++){
    if(i==0){
      arPtDimB.append(arPtDimBottom[i]);
    }
    double dBetweenPoints = (arPtDimBottom[i+1] - arPtDimBottom[i]).length();
    if( dBetweenPoints > dEps ){
      arPtDimB.append(arPtDimBottom[i+1]);
    }
  }
  arPtDimBottom = arPtDimB;

  //Define dimline
  DimLine dimLnBottom(ptMinY - vy * dDimBottom, vx, vy);
  Dim dimBottom(dimLnBottom, arPtDimBottom, "<>", "<>", _kDimDelta);
  dimBottom.transformBy(ms2ps);
  //Draw dimline
  dp.draw(dimBottom);
  //Draw name of dimline
  Point3d ptNameBottom = el.ptOrg() + vy * dMinY + vx * (dMaxX + dTextOff) - vy * dDimBottom;
  ptNameBottom.transformBy(ms2ps);
  dp.draw(T("Totaallengte"), ptNameBottom, vxps, vyps, 1, 0);

  //Increase distance for next dimline.
  dDimBottom = dDimBottom + dBetweenDim;

}

//Dim windows
if( arPtWindow.length() > 0 ){
  for(int i=0;i<arOp.length();i++){
    //Increase distance for next dimline.
    dDimLeft = dDimLeft + 1.5 * dBetweenDim;

    PLine plOp=arOp[i].plShape(); 

    Point3d arPtDimLeft[0];
    arPtDimLeft.append(plOp.vertexPoints(TRUE));
    //Add extreme points
    arPtDimLeft.append(ptMaxY);
    arPtDimLeft.append(ptMinY);

    //Order points
    arPtDimLeft = lnMsY.projectPoints(arPtDimLeft);
    arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
    Point3d arPtDimL[0];
    for(int i=0; i<(arPtDimLeft.length() - 1);i++){
      if(i==0){
        arPtDimL.append(arPtDimLeft[i]);
      }
      double dBetweenPoints = (arPtDimLeft[i+1] - arPtDimLeft[i]).length();
      if( dBetweenPoints > dEps ){
        arPtDimL.append(arPtDimLeft[i+1]);
      }
    }
    arPtDimLeft= arPtDimL;

    //Define dimline
    DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, -vx);
    Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "(<>)", _kDimPar,_kDimPerp);
    dimLeft.setDeltaOnTop(TRUE);
    dimLeft.setReadDirection(vy-vx);
    dimLeft.transformBy(ms2ps);
    //Draw dimline
    dp.draw(dimLeft);
    //Draw name of dimline
    Point3d ptNameLeft = dimLnLeft.ptOrg() - vy * dTextOff;
    ptNameLeft.transformBy(ms2ps);
    dp.draw(T("Opening")+" "+(i+1), ptNameLeft, vyps, -vxps, -1, 0);

    //Increase distance for next dimline.
    dDimLeft = dDimLeft + dBetweenDim;
  }

  //Dim on bottom
  Point3d arPtDimBottom[0];
  arPtDimBottom.append(arPtWindow);
  //Add extreme points
  arPtDimBottom.append(ptMaxX);
  arPtDimBottom.append(ptMinX);

  //Order points
  arPtDimBottom = lnMsX.projectPoints(arPtDimBottom);
  arPtDimBottom = lnMsX.orderPoints(arPtDimBottom);
  Point3d arPtDimB[0];
  for(int i=0; i<(arPtDimBottom.length() - 1);i++){
    if(i==0){
      arPtDimB.append(arPtDimBottom[i]);
    }
    double dBetweenPoints = (arPtDimBottom[i+1] - arPtDimBottom[i]).length();
    if( dBetweenPoints > dEps ){
      arPtDimB.append(arPtDimBottom[i+1]);
    }
  }
  arPtDimBottom = arPtDimB;

  //Define dimline
  DimLine dimLnBottom(ptMinY - vy * dDimBottom, vx, vy);
  Dim dimBottom(dimLnBottom, arPtDimBottom, "<>", "(<>)", _kDimPar,_kDimPerp);
  dimBottom.setDeltaOnTop(TRUE);
  dimBottom.setReadDirection(-vx+vy);
  dimBottom.transformBy(ms2ps);
  //Draw dimline
  dp.draw(dimBottom);
  //Draw name of dimline
  Point3d ptNameBottom = el.ptOrg() + vy * dMinY + vx * (dMaxX + dTextOff) - vy * dDimBottom;
  ptNameBottom.transformBy(ms2ps);
  dp.draw(T("Opening"), ptNameBottom, vxps, vyps, 1, 0);

  //Increase distance for next dimline.
  dDimBottom = dDimBottom + 2.5*dBetweenDim;
}

//Dim heater beams
DimLine dimTempLeftHBm(ptMinX, vy, vx);
Point3d arPtDimTempHBm[0];
arPtDimTempHBm.append(dimTempLeftHBm.collectDimPoints(arBmHeater, _kCenter));
if( arPtDimTempHBm.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtDimTempHBm);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.projectPoints(arPtDimLeft);
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  Point3d arPtDimL[0];
  for(int i=0; i<(arPtDimLeft.length() - 1);i++){
    if(i==0){
      arPtDimL.append(arPtDimLeft[i]);
    }
    double dBetweenPoints = (arPtDimLeft[i+1] - arPtDimLeft[i]).length();
    if( dBetweenPoints > dEps ){
      arPtDimL.append(arPtDimLeft[i+1]);
    }
  }
  arPtDimLeft= arPtDimL;

  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, -vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(ms2ps);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptName = dimLnLeft.ptOrg() - vy * dTextOff;
  ptName.transformBy(ms2ps);
  dp.draw(T("Radiatorhout"), ptName, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;
}

DimLine dimTempBottomHBm(ptMaxY, vx, -vy);
arPtDimTempHBm.setLength(0);
arPtDimTempHBm.append(dimTempBottomHBm.collectDimPoints(arBmHeater, _kCenter));
if( arPtDimTempHBm.length() > 0 ){
  //Dim on Bottom
  Point3d arPtDimBottom[0];
  arPtDimBottom.append(arPtDimTempHBm);
  //Add extreme points
  arPtDimBottom.append(ptMaxX);
  arPtDimBottom.append(ptMinX);

  //Order points
  arPtDimBottom = lnMsX.projectPoints(arPtDimBottom);
  arPtDimBottom = lnMsX.orderPoints(arPtDimBottom);
  Point3d arPtDimB[0];
  for(int i=0; i<(arPtDimBottom.length() - 1);i++){
    if(i==0){
      arPtDimB.append(arPtDimBottom[i]);
    }
    double dBetweenPoints = (arPtDimBottom[i+1] - arPtDimBottom[i]).length();
    if( dBetweenPoints > dEps ){
      arPtDimB.append(arPtDimBottom[i+1]);
    }
  }
  arPtDimBottom = arPtDimB;

  //Define dimline
  DimLine dimLnBottom(ptMinY - vy * dDimBottom, vx, vy);
  Dim dimBottom(dimLnBottom, arPtDimBottom, "<>", "<>", _kDimDelta);
  dimBottom.transformBy(ms2ps);
  //Draw dimline
  dp.draw(dimBottom);
  //Draw name of dimline
  Point3d ptNameBottom = el.ptOrg() + vy * dMinY + vx * (dMaxX + dTextOff) - vy * dDimBottom;
  ptNameBottom.transformBy(ms2ps);
  dp.draw(T("Radiatorhout"), ptNameBottom, vxps, vyps, 1, 0);

  //Increase distance for next dimline.
  dDimBottom = dDimBottom + dBetweenDim;
}

//Dim electra.
if( arPtElectraHor.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtElectraHor);
  arPtDimLeft.append(arPtElectraVer);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.projectPoints(arPtDimLeft);
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  Point3d arPtDimL[0];
  for(int i=0; i<(arPtDimLeft.length() - 1);i++){
    if(i==0){
      arPtDimL.append(arPtDimLeft[i]);
    }
    double dBetweenPoints = (arPtDimLeft[i+1] - arPtDimLeft[i]).length();
    if( dBetweenPoints > dEps ){
      arPtDimL.append(arPtDimLeft[i+1]);
    }
  }
  arPtDimLeft= arPtDimL;

  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, -vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(ms2ps);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptNameLeft = dimLnLeft.ptOrg() - vy * dTextOff;
  ptNameLeft.transformBy(ms2ps);
  dp.draw(T("SW-Elektra"), ptNameLeft, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;


  //Dim on bottom
  Point3d arPtDimBottom[0];
  arPtDimBottom.append(arPtElectraHor);
  //Add extreme points
  arPtDimBottom.append(ptMaxX);
  arPtDimBottom.append(ptMinX);

  //Order points
  arPtDimBottom = lnMsX.projectPoints(arPtDimBottom);
  arPtDimBottom = lnMsX.orderPoints(arPtDimBottom);
  Point3d arPtDimB[0];
  for(int i=0; i<(arPtDimBottom.length() - 1);i++){
    if(i==0){
      arPtDimB.append(arPtDimBottom[i]);
    }
    double dBetweenPoints = (arPtDimBottom[i+1] - arPtDimBottom[i]).length();
    if( dBetweenPoints > dEps ){
      arPtDimB.append(arPtDimBottom[i+1]);
    }
  }
  arPtDimBottom = arPtDimB;

  //Define dimline
  DimLine dimLnBottom(ptMinY - vy * dDimBottom, vx, vy);
  Dim dimBottom(dimLnBottom, arPtDimBottom, "<>", "<>", _kDimDelta);
  dimBottom.transformBy(ms2ps);
  //Draw dimline
  dp.draw(dimBottom);
  //Draw name of dimline
  Point3d ptNameBottom = el.ptOrg() + vy * dMinY + vx * (dMaxX + dTextOff) - vy * dDimBottom;
  ptNameBottom.transformBy(ms2ps);
  dp.draw(T("SW-Elektra"), ptNameBottom, vxps, vyps, 1, 0);

  //Increase distance for next dimline.
  dDimBottom = dDimBottom + dBetweenDim;
}

//Place element height dimensions
double dTextHeight = dp.textHeightForStyle("Textheight", sDimLayout);
double dTextLength = dp.textLengthForStyle(el.dFloorGroupHeight() + "+", sDimLayout);
for(int i=0;i<arPtHeights.length();i++){
  Point3d ptHeight = arPtHeights[i] + vx * dDimOff;
  double dFloorGroupH = el.dFloorGroupHeight() + vy.dotProduct(ptHeight - el.ptOrg());
  ptHeight.transformBy(ms2ps);
  Point3d ptPoly = ptHeight + _YW * 2 * dTextHeight;
  PLine plDimFloorH(_ZW);
  plDimFloorH.addVertex(ptPoly);
  plDimFloorH.addVertex(ptPoly - _YW * 2 * dTextHeight);
  plDimFloorH.addVertex(ptPoly - _YW * dTextHeight - _XW * dTextHeight);
  plDimFloorH.addVertex(ptPoly - _YW * dTextHeight + _XW * dTextLength);
  dp.draw(plDimFloorH);
  PLine plFloorH(ptHeight - _XW * dTextHeight, ptHeight + _XW * dTextLength);
  dp.draw(plFloorH);
  String sSign = "+";
  if(dFloorGroupH < 0) sSign = "-";
  String sFloorGroupH;
  sFloorGroupH.formatUnit(dFloorGroupH,2,0);
  dp.draw(sFloorGroupH+sSign , ptPoly + _YW * 0.25 * dTextHeight + _XW * 0.25 * dTextHeight , _XW, _YW, 1,-1);
}

//Calculate Square meters.
//Calculate m2 beams
double dM2Bm;
//Loop over all beams
for(int i=0;i<arBm.length();i++){
  //assign current beam to bm.
  Beam bm = arBm[i];
  Plane plEle(el.ptOrg(), vz);// = el.profBrutto(0);
  Body bd=bm.realBody();
  PlaneProfile profBody = bd.extractContactFaceInPlane(plEle, 500);
  dM2Bm=profBody.area()/1000000 + dM2Bm;
}

//Calculate m2 element
double dM2El;
PlaneProfile profNe = el.profNetto(0);
dM2El = profNe.area()/1000000;

//Calculate m2 opening
PlaneProfile profBr = el.profBrutto(0);
double dM2Op =  profBr.area()/1000000  - profNe.area()/1000000;
String strM2El; strM2El.formatUnit(dM2El,2,2);
String strM2Bm; strM2Bm.formatUnit(dM2Bm,2,2);
String strM2Op; strM2Op.formatUnit(dM2Op,2,2);
Point3d ptM2 = _Pt0 - _YW * 0.25 * dTextHeight + _XW * 0.25 * dTextHeight;
dp.draw(T("Vierkante meters element: ") + strM2El + " m2",ptM2, _XW, _YW, 1,-1);
dp.draw(T("Vierkante meters balken: ") + strM2Bm + " m2",ptM2 - _YW * 2 * dTextHeight, _XW, _YW, 1,-1);
dp.draw(T("Vierkante meters opening: ") + strM2Op + " m2",ptM2 - _YW * 4 * dTextHeight, _XW, _YW, 1,-1);

// Debug only
if(_bOnDebug){
  Beam arBm[] = el.beam(); // collect all beams
  Sheet arShs1[] = el.sheet(1);
  Sheet arShs6[] = el.sheet(-1);
  for(int i=0;i<arBm.length();i++){
    Body bd = arBm[i].realBody();

    bd.transformBy(ms2ps);
    dp.color(32);
    dp.draw(bd);
  }
  for(int i=0;i<arShs1.length();i++){
    Body bdSh1 = arShs1[i].realBody();
    bdSh1.transformBy(ms2ps);
    dp.color(2);
    dp.draw(bdSh1);
  }
  for(int i=0;i<arShs6.length();i++){
    Body bdSh6 = arShs6[i].realBody();
    bdSh6.transformBy(ms2ps);
    dp.color(5);
    dp.draw(bdSh6);
  }
  dp.color(1);
}






#End
#BeginThumbnail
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
D0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`'__9
`







#End
