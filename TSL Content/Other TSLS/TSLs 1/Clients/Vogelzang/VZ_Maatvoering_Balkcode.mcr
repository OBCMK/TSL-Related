#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
01.12.2008  -  version 1.25

Deze TSL plaatst een maatlijn op een bepaalde afstand van het element en plaatst maatvoering bij balken met een bepaalde balkcode.






















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 25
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
* Revised: Anno Sportel 040201 (v.1.00)
* Change:  First revision
*
* Revised: Erik Zeeman 040216 (v.1.01)
* Change:  aangepast door EZ
* 
* Revised: Anno Sportel 040218 (v.1.02)
* Change:  namen ipv balkcodes in pulldown menu
* 
* Revised: Anno Sportel 040220 (v.1.03)
* Change:  Gootkloseindregel (Beamcode = N) dimensioning optimized.
* 
* Revised: Anno Sportel 040220 (v.1.04)
* Change:  Naam bij maatlijn geplaatst. Dialoog tijdens invoegen.
* 
* Revised: Anno Sportel 040223 (v.1.05)
* Change:  Maatvoering ruiter toevoegen.
* 
* Revised: Anno Sportel 040224 (v.1.06)
* Change:  Maatvoering muurplaat afsteunregel aanpassen
* 
* Revised: Anno Sportel 040226 (v.1.07)
* Change:  Afstand tot aan element als property
* 
* Revised: Anno Sportel 040226 (v.1.08)
* Change:  Tekst niet laten zien als de lengte v/d maatlijn 0 is.
* 
* Revised: Anno Sportel 040226 (v.1.09)
* Change:  Panlat bematen
* 
* Revised: Anno Sportel 040304 (v.1.10)
* Change:  Panlat bematen update.
* 
* Revised: Anno Sportel 040403 (v.1.11)
* Change:  Offset text. (direction of dimline)
* 
* Revised: Anno Sportel 040426 (v.1.12)
* Change:  Udate text alignment & update 'panlat' dimensioning
* 
* Revised: Anno Sportel 040719 (v.1.13)
* Change:  add dimesioning for 'bovenste panlat'
* 
* Revised: Anno Sportel 041126 (v.1.14)
* Change:  Add a check for length of array, length may be zero.
*
* Revised: Anno Sportel 050110 (v.1.15)
* Change:  find beamcodes in a different way.
*
* Revised: Anno Sportel 050117 (v.1.16)
* Change:  Add dimstyle as a property
*
* Revised: Anno Sportel 050117 (v.1.17)
* Change:  Draw a small cross if there are no dimpoints.
*
* Revised: Anno Sportel 050309 (v.1.18)
* Change:  Dim to start or end of rafters.
*
* Revised: Anno Sportel 050316 (v.1.19)
* Change:  Update 'panlat' dimensioning. Correct rafter dimensioning.
*
* Revised: Anno Sportel 050414 (v.1.20)
* Change: Add property for placement off text (left/right)
*
* Revised: Anno Sportel 050426 (v.1.21)
* Change: Update dimensioning of Muurplaatafsteunregel
*
* Revised: Anno Sportel 050427 (v.1.22)
* Change: Add beamcode filter for calculation of ptRafterMin and ptRafterMax
*
* Revised: Anno Sportel 050601 (v.1.23)
* Change: Update 'muurplaat' dimensioning
*
* Revised: Anno Sportel 051006 (v.1.24)
* Change: Filter PANLAT_O
*
* Revised: Anno Sportel 081201 (v.1.25)
* Change: Apply 'muurplaatafsteunregel' method to 'knieschorafsteunregel' too
*
*/

Unit(1,"mm"); // script uses mm
double dEps = U(0.1);

PropDouble dDimOff(0,U(300),T("Distance dimensionline"));
PropDouble dTextOff(1,U(0),T("Distance text"));

String arSSideText[] = {T("Left"), T("Right")};
int arNSideText[] = {_kLeft, _kRight};
PropString sSideText(0, arSSideText, T("Side text"));
int nSideText = arNSideText[arSSideText.find(sSideText,0)];

String arBmNames[] = {
		"Onderkant sporen",
		"Bovenkant sporen",
		"Onderkant element", 
		"Bovenkant element",
		"Eindregel", 				//BeamCode = A
		"Knieschot afsteunregel", 	//BeamCode = B
		"Onderslagregel", 		//BeamCode = C
		"Muurplaat afsteunregel", 	//BeamCode = F
		"Ruiter", 				//BeamCode = M
		"Gootklos eindregel", 		//BeamCode = N
		"Onderste panlat",  		//BeamCode = NULL
		"Bovenste panlat"
};

//Ruiter: => M
String arBcRuiter[] = {
		"NO-RU-1",
		"NO-SCH-OK-2",
		"NO-SCH-D-OK-1",
		"NO-DL-OK-1",
		"NO-LN-D1",
		"NO-LN-K-D-2",
		"NO-LN-K-V-2",
		"NO-RU-NR-1",
		"NRU"
		};

//Eindregel: => A
String arBcEindregel[] = {
		"GO-D-1",
		"GO-V-1",
		"GO-H-1",
		"GO-K-OK-D-1",
		"GO-K-OK-V-1",
		"GO-K-OK-H-1",
		"GO-K-BK-D-1",
		"GO-K-BK-V-1",
		"GO-K-BK-H-1",
		"GER"
		};

//Gootklos eindregel: => N
String arBcGootklosEindregel[] = {
		"GO-K-OK-D-2",
		"GO-K-OK-V-2",
		"GO-K-OK-H-2",
		"GO-K-BK-D-2",
		"GO-K-BK-V-2",
		"GO-K-BK-H-2",
		"GER"
		};

//Knieschot afsteunregel: => B
String arBcKnieschotAfsteunregel[] = {
		"KN-AR-OP-1",
		"KN-AR-TP-1",
		"KAR"
		};

//Muurplaat afsteunregel: => F
String arBcMuurplaatAfsteunregel[] = {
		"MU-MP-AR-S-2",
		"MU-MP-AR-L-2",
		"MAR"
		};

//Onderslagregel: => C
String arBcOnderslagregel [] = {
		"VL-OSR-1",
		"VL-AR-1",
		"VAR"
		};

String arBmCodes[] = {
		"RafterO",
		"RafterB",
		"ElemO",
		"ElemB",
		"A",
		"B",
		"C",
		"F",
		"M",
		"N",
		"PanlatO",
		"PanlatB"
};

// Start of dimensioning
PropString bmCodeStart(1,arBmNames,T("Start bemating bij:"),2);//A = default
String strBCStart = arBmCodes[arBmNames.find(bmCodeStart,0)];
// End of dimensioning
PropString bmCodeEnd(2,arBmNames,T("Eindig bemating bij:"),5);//F= default
String strBCEnd = arBmCodes[arBmNames.find(bmCodeEnd,3)];


String arStrSide[] = {T("Right"),T("Left")};
int arNSide[] = {_kRight,_kLeft};
PropString strSideStart(3,arStrSide,T("Plaats bemating start"),0);//Right= default
int nSideStart = arNSide[arStrSide.find(strSideStart,1)];
PropString strSideEnd(4,arStrSide,T("Plaats bemating eind"),1);//Left= default
int nSideEnd = arNSide[arStrSide.find(strSideEnd,1)];

PropString sDimStyle(5, _DimStyles,T("Dimension style"));

if (_bOnInsert) {
  
  // _Pt0 = getPoint(); // select point
  Viewport vp = getViewport("Select a viewport."); 
  _Viewport.append(vp);

  showDialog();
  return;

}

// set the diameter of the 3 circles, shown during dragging
setMarbleDiameter(U(4));


//if (_bOnDebug) {
// draw the scriptname at insert point
//dp.draw(scriptName() ,_Pt0,_XW,_YW,1,1);
//}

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

double dScale = ps2ms.scale();

Display dp(1); // use color red
dp.dimStyle(sDimStyle, dScale); // dimstyle was adjusted for display in paper space, sets textHeight


Point3d ptDim = el.ptOrg() - (el.dBeamWidth()+dDimOff)*el.vecZ();
ptDim.transformBy(ms2ps);
DimLine lnPs; // dimline in PS (Paper Space)
Vector3d vecDimDir; 
lnPs = DimLine(ptDim, _YW, -_XW );
vecDimDir = _YW;
 
DimLine lnMs = lnPs; lnMs.transformBy(ps2ms); // dimline in MS (Model Space)
Vector3d vecDDMs = vecDimDir; vecDDMs.transformBy(ps2ms);

Point3d pntsMs[0]; // define array of points in MS

//List of all beams
Beam arBm[] = el.beam();
Sheet arSh[] = el.sheet();
Sheet arShs5[0];
for(int i=0;i<arSh.length();i++){
  if(arSh[i].myZoneIndex() == 5) arShs5.append(arSh[i]);
}

//Debug
if(_bOnDebug){
  Display dp(-1);
  GenBeam arGBm[] = el.genBeam();
  for(int i=0;i<arGBm.length();i++){
    dp.color(arGBm[i].color());
    Body bd = arGBm[i].realBody();
    bd.transformBy(ms2ps);
    dp.draw(bd);
  }
}

Beam arBmsDimStart[0];
Beam arBmsDimEnd[0];
Beam arBmsPerp[0];
arBmsPerp.append( vecDDMs.filterBeamsPerpendicularSort(arBm) );
Beam arBmsPar[0];
arBmsPar.append( vecDDMs.filterBeamsParallel(arBm) );



//Find the extreme points in the element-X direction.
Point3d ptMinVerBmsX;
Point3d ptMaxVerBmsX;
double dMinVerBmsX;
double dMaxVerBmsX;

int nMinMaxSet = FALSE;
double dDist;

Body body;
for(int i=0;i<arBmsPar.length();i++){
  body = arBmsPar[i].realBody();
  Point3d arPtsX[] = body.extremeVertices(arBmsPar[i].vecX());
  for(int i=0;i<arPtsX.length();i++){
    dDist = arBmsPar[i].vecX().dotProduct(arPtsX[i] - el.ptOrg());
    if(!nMinMaxSet){
      nMinMaxSet = TRUE;
      dMinVerBmsX = dDist;
      dMaxVerBmsX = dDist;
      ptMinVerBmsX = arPtsX[i];
      ptMaxVerBmsX = arPtsX[i];
    }
    else{
      if(dDist<dMinVerBmsX){
        dMinVerBmsX = dDist;
        ptMinVerBmsX = arPtsX[i];
      }
      else if(dDist>dMaxVerBmsX){
        dMaxVerBmsX = dDist;
        ptMaxVerBmsX = arPtsX[i];
      }
      else{
      }
    }
  }
}


int arNBmType[] = {
  _kDakCenterJoist,
  _kDakLeftEdge,
  _kDakRightEdge
};
String arSBmCode[] = {
  "ZY-ZSP-1"
};
double dRafterMin;
double dRafterMax;
int nRafterMinMaxSet = FALSE;
for(int i=0;i<arBm.length();i++){
  Beam bm = arBm[i];
  if( arNBmType.find(bm.type()) == -1 )continue;
  if( arSBmCode.find(bm.name("beamcode").token(0)) != -1 )continue;

  Point3d arPt[] = Body(bm.realBody()).allVertices();
  for(int j=0;j<arPt.length();j++){
    Point3d pt = arPt[j];
    double dDist = el.vecY().dotProduct(pt - el.ptOrg());
    if( !nRafterMinMaxSet ){
      nRafterMinMaxSet = TRUE;
      dRafterMin = dDist;
      dRafterMax = dDist;
    }
    else{
      if( (dRafterMin - dDist) > dEps ){
        dRafterMin = dDist;
      }
      if( (dDist - dRafterMax) > dEps ){
        dRafterMax = dDist;
      }
    }
  }  
}
Point3d ptRafterMin = el.ptOrg() + el.vecY() * dRafterMin;
Point3d ptRafterMax = el.ptOrg() + el.vecY() * dRafterMax;

//Find the extreme points in the element-Y direction.
GenBeam arGBms[] = el.genBeam();
Point3d ptMinGenBmsY;
Point3d ptMaxGenBmsY;
double dMinGenBmsY;
double dMaxGenBmsY;
nMinMaxSet = FALSE;

Point3d arPtsY[0];
for(int i=0;i<arGBms.length();i++){
  body = arGBms[i].realBody();
  Point3d arPtsY[] = body.extremeVertices(el.vecY());
  for(int i=0;i<arPtsY.length();i++){

    dDist = el.vecY().dotProduct(arPtsY[i] - el.ptOrg());
    if(!nMinMaxSet){
      nMinMaxSet = TRUE;
      dMinGenBmsY = dDist;
      dMaxGenBmsY = dDist;
      ptMinGenBmsY = arPtsY[i];
      ptMaxGenBmsY = arPtsY[i];
    }
    else{
      if(dDist<dMinGenBmsY){
        dMinGenBmsY = dDist;
        ptMinGenBmsY = arPtsY[i];
      }
      else if(dDist>dMaxGenBmsY){
        dMaxGenBmsY = dDist;
        ptMaxGenBmsY = arPtsY[i];
      }
      else{
      }
    }
  }
}

if( strBCStart == "F" ){
  for (int i=0; i<arBmsPerp.length(); i++) {
String s = arBmsPerp[i].beamCode().token(0)+";";

    if (arBcMuurplaatAfsteunregel.find(arBmsPerp[i].beamCode().token(0)) != -1) {
      Body bdBmF = arBmsPerp[i].realBody();
      PlaneProfile ppBmF = bdBmF.extractContactFaceInPlane(Plane(el.ptOrg(), el.vecZ()),U(1000));
      PLine arPlBmF[] = ppBmF.allRings();
      Point3d arPtBmF[0];
      for(int i=0;i<arPlBmF.length();i++){
	  arPtBmF.append(arPlBmF[i].vertexPoints(TRUE));
      }
      Line lnSort(el.ptOrg(), el.vecY());
      arPtBmF = lnSort.orderPoints(arPtBmF);
      if(arPtBmF.length() == 0)return;
 
      if(nSideStart == _kLeft){
        pntsMs.append(arPtBmF[0]);
      }
      if(nSideStart == _kRight){
        pntsMs.append(arPtBmF[arPtBmF.length() - 1]);
      }
    }
  }
}
else if( strBCStart == "B" ){
  for (int i=0; i<arBmsPerp.length(); i++) {
String s = arBmsPerp[i].beamCode().token(0)+";";

    if (arBcKnieschotAfsteunregel.find(arBmsPerp[i].beamCode().token(0)) != -1) {
      Body bdBmB = arBmsPerp[i].realBody();
      PlaneProfile ppBmB = bdBmB.extractContactFaceInPlane(Plane(el.ptOrg(), el.vecZ()),U(1000));
      PLine arPlBmB[] = ppBmB.allRings();
      Point3d arPtBmB[0];
      for(int i=0;i<arPlBmB.length();i++){
	  arPtBmB.append(arPlBmB[i].vertexPoints(TRUE));
      }
      Line lnSort(el.ptOrg(), el.vecY());
      arPtBmB = lnSort.orderPoints(arPtBmB);
      if(arPtBmB.length() == 0)return;
 
      if(nSideStart == _kLeft){
        pntsMs.append(arPtBmB[0]);
      }
      if(nSideStart == _kRight){
        pntsMs.append(arPtBmB[arPtBmB.length() - 1]);
      }
    }
  }
}
else if( strBCStart == "RafterO" ){
  pntsMs.append(ptRafterMin);
}
else if( strBCStart == "RafterB" ){
  pntsMs.append(ptRafterMax);
}
else if(strBCStart == "ElemO"){
  pntsMs.append(ptMinGenBmsY);
}
else if(strBCStart == "ElemB"){
  pntsMs.append(ptMaxGenBmsY);
}
else if(strBCStart =="PanlatO"){
  Sheet shDim;
  double dMinSh;
  int nSheetSet = FALSE;
  for(int i=0;i<arShs5.length();i++){
    if( arShs5[i].material() == "PANLAT_O" ) continue;
    dDist = el.vecY().dotProduct(arShs5[i].ptCen() - el.ptOrg());
    if(!nSheetSet){
      nSheetSet = TRUE;
      dMinSh = dDist;
      shDim = arShs5[i];
    }
    else{
      if(dDist<dMinSh && dDist>0){
        dMinSh = dDist;
        shDim = arShs5[i];
      }
    }
  }
  pntsMs.append(shDim.dimPoints(lnMs, nSideStart));
}
else if(strBCStart =="PanlatB"){
  Sheet shDim;
  double dMaxSh;
  int nSheetSet = FALSE;
  for(int i=0;i<arShs5.length();i++){
    if( arShs5[i].material() == "PANLAT_O" ) continue;
    dDist = el.vecY().dotProduct(arShs5[i].ptCen() - el.ptOrg());
    if(!nSheetSet){
      nSheetSet = TRUE;
      dMaxSh = dDist;
      shDim = arShs5[i];
    }
    else{
      if((dDist-dMaxSh)>0.5 && dDist>0){
        dMaxSh = dDist;
        shDim = arShs5[i];
      }
    }
  }
  pntsMs.append(shDim.dimPoints(lnMs, nSideStart));
}
else{
  for (int i=0; i<arBmsPerp.length(); i++) {
    if (strBCStart == "M" && arBcRuiter.find(arBmsPerp[i].beamCode().token(0)) != -1)  {
      arBmsDimStart.append(arBmsPerp[i]);
      pntsMs.append(lnMs.collectDimPoints(arBmsDimStart,nSideStart));
    }
    else if (strBCStart == "A" && arBcEindregel.find(arBmsPerp[i].beamCode().token(0)) != -1)  {
      arBmsDimStart.append(arBmsPerp[i]);
      pntsMs.append(lnMs.collectDimPoints(arBmsDimStart,nSideStart));
    }
    else if (strBCStart == "N" && arBcGootklosEindregel.find(arBmsPerp[i].beamCode().token(0)) != -1)  {
      arBmsDimStart.append(arBmsPerp[i]);
      pntsMs.append(lnMs.collectDimPoints(arBmsDimStart,nSideStart));
    }
//    else if (strBCStart == "B" && arBcKnieschotAfsteunregel.find(arBmsPerp[i].beamCode().token(0)) != -1)  {
//    arBmsDimStart.append(arBmsPerp[i]);
//      pntsMs.append(lnMs.collectDimPoints(arBmsDimStart,nSideStart));
//    }
    else if (strBCStart == "C" && arBcOnderslagregel.find(arBmsPerp[i].beamCode().token(0)) != -1)  {
      arBmsDimStart.append(arBmsPerp[i]);
      pntsMs.append(lnMs.collectDimPoints(arBmsDimStart,nSideStart));
    }
  }
}

if( strBCEnd == "F" ){
  for (int i=0; i<arBmsPerp.length(); i++) {
    if( arBcMuurplaatAfsteunregel.find(arBmsPerp[i].beamCode().token(0)) != -1) {
      Body bdBmF = arBmsPerp[i].realBody();
      PlaneProfile ppBmF = bdBmF.extractContactFaceInPlane(Plane(el.ptOrg(), el.vecZ()),U(1000));
      PLine arPlBmF[] = ppBmF.allRings();
      Point3d arPtBmF[0];
      for(int i=0;i<arPlBmF.length();i++){
	  arPtBmF.append(arPlBmF[i].vertexPoints(TRUE));
      }
      Line lnSort(el.ptOrg(), el.vecY());
      arPtBmF = lnSort.orderPoints(arPtBmF);
      if(arPtBmF.length() == 0)return;
 
      if(nSideEnd == _kLeft){
        pntsMs.append(arPtBmF[0]);
      }
      if(nSideEnd == _kRight){
        pntsMs.append(arPtBmF[arPtBmF.length() - 1]);
      }
    }
  }
}
else if( strBCEnd == "B" ){
  for (int i=0; i<arBmsPerp.length(); i++) {
    if( arBcKnieschotAfsteunregel.find(arBmsPerp[i].beamCode().token(0)) != -1) {
      Body bdBmB = arBmsPerp[i].realBody();
      PlaneProfile ppBmB = bdBmB.extractContactFaceInPlane(Plane(el.ptOrg(), el.vecZ()),U(1000));
      PLine arPlBmB[] = ppBmB.allRings();
      Point3d arPtBmB[0];
      for(int i=0;i<arPlBmB.length();i++){
	  arPtBmB.append(arPlBmB[i].vertexPoints(TRUE));
      }
      Line lnSort(el.ptOrg(), el.vecY());
      arPtBmB = lnSort.orderPoints(arPtBmB);
      if(arPtBmB.length() == 0)return;
 
      if(nSideEnd == _kLeft){
        pntsMs.append(arPtBmB[0]);
      }
      if(nSideEnd == _kRight){
        pntsMs.append(arPtBmB[arPtBmB.length() - 1]);
      }
    }
  }
}
else if( arBcRuiter.find(strBCEnd) != -1 ){
  pntsMs.append(ptMaxVerBmsX);
}
else if( arBcGootklosEindregel.find(strBCEnd) != -1 ){
  pntsMs.append(ptMinVerBmsX);
}
else if( strBCEnd == "RafterO" ){
  pntsMs.append(ptRafterMin);
}
else if( strBCEnd == "RafterB" ){
  pntsMs.append(ptRafterMax);
}
else if(strBCEnd == "ElemO"){
  pntsMs.append(ptMinGenBmsY);
}
else if(strBCEnd == "ElemB"){
  pntsMs.append(ptMaxGenBmsY);
}
else if(strBCEnd =="PanlatO"){
  Sheet shDim;
  double dMinSh;
  int nSheetSet = FALSE;
  for(int i=0;i<arShs5.length();i++){
    if( arShs5[i].material() == "PANLAT_O" ) continue;
    dDist = el.vecY().dotProduct(arShs5[i].ptCen() - el.ptOrg());
    if(!nSheetSet){
      nSheetSet = TRUE;
      dMinSh = dDist;
      shDim = arShs5[i];
    }
    else{
      if(dDist<dMinSh && dDist>0){
        dMinSh = dDist;
        shDim = arShs5[i];
      }
    }
  }
  pntsMs.append(shDim.dimPoints(lnMs, nSideEnd));
}
else if(strBCEnd =="PanlatB"){
  Sheet shDim;
  double dMaxSh;
  int nSheetSet = FALSE;
  for(int i=0;i<arShs5.length();i++){
    if( arShs5[i].material() == "PANLAT_O" ) continue;

    dDist = el.vecY().dotProduct(arShs5[i].ptCen() - el.ptOrg());
    if(!nSheetSet){
      nSheetSet = TRUE;
      dMaxSh = dDist;
      shDim = arShs5[i];
    }
    else{
      if((dDist-dMaxSh)>0.5 && dDist>0){
        dMaxSh = dDist;
        shDim = arShs5[i];
      }
    }
  }
  pntsMs.append(shDim.dimPoints(lnMs, nSideEnd));
}
else{
  for (int i=0; i<arBmsPerp.length(); i++) {
    if (strBCEnd == "M" && arBcRuiter.find(arBmsPerp[i].beamCode().token(0)) != -1)  {
      arBmsDimEnd.append(arBmsPerp[i]);
      pntsMs.append(lnMs.collectDimPoints(arBmsDimEnd,nSideEnd));
    }
    else if (strBCEnd == "A" && arBcEindregel.find(arBmsPerp[i].beamCode().token(0)) != -1)  {
      arBmsDimEnd.append(arBmsPerp[i]);
      pntsMs.append(lnMs.collectDimPoints(arBmsDimEnd,nSideEnd));
    }
    else if (strBCEnd == "N" && arBcGootklosEindregel.find(arBmsPerp[i].beamCode().token(0)) != -1)  {
      arBmsDimEnd.append(arBmsPerp[i]);
      pntsMs.append(lnMs.collectDimPoints(arBmsDimEnd,nSideEnd));
    }
    else if (strBCEnd == "B" && arBcKnieschotAfsteunregel.find(arBmsPerp[i].beamCode().token(0)) != -1)  {
      arBmsDimEnd.append(arBmsPerp[i]);
      pntsMs.append(lnMs.collectDimPoints(arBmsDimEnd,nSideEnd));
    }
    else if (strBCEnd == "C" && arBcOnderslagregel.find(arBmsPerp[i].beamCode().token(0)) != -1)  {
      arBmsDimEnd.append(arBmsPerp[i]);
      pntsMs.append(lnMs.collectDimPoints(arBmsDimEnd,nSideEnd));
    }
  }
}

//Check the number of points. At least two. If less draw a small cross.
if(pntsMs.length() < 2){
  Point3d ptPl = el.ptOrg() - (el.dBeamWidth()+dDimOff)*el.vecZ();
  PLine pl1(ptPl - el.vecZ() * U(10), ptPl + el.vecZ() * U(10));
  pl1.transformBy(ms2ps);
  PLine pl2(ptPl - el.vecY() * U(10), ptPl + el.vecY() * U(10));
  pl2.transformBy(ms2ps);
  dp.draw(pl1);
  dp.draw(pl2);

  return;
}

Dim dim(lnMs,pntsMs,"<>","<>",_kDimDelta); // def in MS
dim.transformBy(ms2ps); // transfrom the dim from MS to PS
dp.draw(dim); 

//place text at bottom of dimline
ptDim.transformBy(ps2ms);
Point3d ptStartText = ptMinGenBmsY;
if(nSideText == _kRight) ptStartText = ptMaxGenBmsY;
Point3d ptTxt =	ptStartText  +
					el.vecZ()*el.vecZ().dotProduct(ptDim - ptMinGenBmsY) +
					dTextOff*el.vecY()*nSideText;
ptTxt.transformBy(ms2ps);
if(pntsMs.length() == 0)return;
if( (pntsMs[0]-pntsMs[pntsMs.length()-1]).length()>0 ){
  dp.draw(bmCodeEnd,ptTxt,_YW,-_XW,nSideText,0);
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"XW3\10-"T""@`H`*`"@`H
M`*`$;[I^E*6S&MQ*R`8O0_4_SIC%H`*`"@`H`*`"@`H`*`"@`H`9)_!]?Z&F
MB9;#H?X_][^@JT)$M,84`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`C=/Q%`T+0(*`"@`H`*`"@`H`1ONGZ4I;,:W$K(!B]#]3_.F,6@`H
M`*`"@`H`*`"@`H`*`"@!DG\'U_H::)EL.A_C_P![^@JT)$M,84`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`C=/Q%`T+0(*`"@`H`*`"@`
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
86D5T^_\`0?3)"@`H`*`"@`H`*`"@`/_9
`























#End
