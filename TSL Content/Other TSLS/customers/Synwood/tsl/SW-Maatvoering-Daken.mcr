#Version 7
#BeginDescription


















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 11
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
* Revised: Anno Sportel 041110 (v1.0)
* Change:  First revision
*
* Revised: Anno Sportel 041110 (v1.1)
* Change:  Add extra dimensioning
*
* Revised: Anno Sportel 050121 (v1.2)
* Change:  rework for final release
*
* Revised: Anno Sportel 050125 (v1.3)
* Change:  place square meters
*
* Revised: Anno Sportel 050210 (v1.4)
* Change:  Update DPC dimensioning. (add ptMaxX as extreme point)
*
* Revised: Anno Sportel 050214 (v1.5)
* Change:  Filter out 0-points.
*
* Revised: Anno Sportel 050217 (v1.6)
* Change:  Exclude zone 5 from calculation of extreme points.
*
* Revised: Anno Sportel 050419 (v1.7)
* Change: Add readdirections to dimlines with cumm dimensioning
*
* Revised: Anno Sportel 060124 (v1.8)
* Change: Skip beams/sheets marked with an "X"
*
* Revised: Anno Sportel 060201 (v1.9)
* Change: Dim only extreme vertices of sheets
*
* Revised: Anno Sportel 060207 (v1.10)
* Change: Correct dim for SW-Dakdoorvoer
*
* Revised: Anno Sportel 060425 (v1.11)
* Change: Correct dim for SW-Dakdoorvoer, remove centerpoint from dimline.
*
*/


Unit(1,"mm"); // script uses mm
double dEps = U(0.05);

String arBmFilterM2[] = {
  "NP"
};

String arSSubLabel[] = {
  "X",
  "x"
};

//Used to set the distance to the element.
PropDouble dDimOff(0,U(300),T("Distance dimension line to element"));
PropDouble dBetweenDim(1,U(200),T("Distance between dimlines"));
PropDouble dTextOffset(2,U(100),T("Distance text"));
//dTextOff is lateron adjusted.
double dTextOff = dTextOffset;


//Used to set the dimensioning layout.
PropString sDimLayout(0,_DimStyles,"Dimension layout");

if (_bOnInsert) {
  Viewport vp = getViewport(T("Select a viewport.")); // select viewport
  _Viewport.append(vp);

  _Pt0 = getPoint(T("Select insertion point for m2 element, beams and opening."));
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

//Calculate extreme points in vx and vy direction.
int arNZonesToExclude[] = { -5, -4, -3, -2, -1, 1, 2, 3, 4, 5 };
Point3d ptMaxX, ptMinX;
Point3d ptMaxY, ptMinY;
double dMaxX, dMinX;
double dMaxY, dMinY;
int nXSet = FALSE;
int nYSet = FALSE;
GenBeam arGenBm[] = el.genBeam();
for(int i=0; i<arGenBm.length(); i++){
  GenBeam gBm = arGenBm[i];
  if( arSSubLabel.find(gBm.subLabel()) != -1 ) continue;
  //Don not take NOKPLANK: NK, in account.
  if(gBm.name("beamCode").token(0) == "NP" || gBm.name("beamCode").token(0) == "HK")continue;
  if( arNZonesToExclude.find(gBm.myZoneIndex()) != -1 )continue;
  Body bd = gBm.realBody();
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

//adjust offset text
dTextOff = dTextOff + abs(dMinX);

Point3d p1,p2,p3,p4;
p1 = ptMinX; p1.transformBy(ms2ps);p1.vis(1);
p2 = ptMaxX; p2.transformBy(ms2ps);p2.vis(2);
p3 = ptMinY; p3.transformBy(ms2ps);p3.vis(3);
p4 = ptMaxY; p4.transformBy(ms2ps);p4.vis(4);
//extreme points calculated

//Lines to order points
Line lnMsX(el.ptOrg(), vx);
Line lnMsY(el.ptOrg(), vy);

//array's with dimpoints/objects.
//Block
Point3d arPtBlock[0];
//Element
Point3d arPtEl[0];
//Hoist anchors/ropes 
Point3d arPtHoist[0];
//Slabbes 
Point3d arPtDPCLeft[0];
//zone zero
Beam arBmToDimVer[0];
Beam arBmToDimHor[0];
//Point3d arPtZnZero[0];
//zone one
Point3d arPtSh01[0];
String sMat01;
//zone two
Point3d arPtSh02[0];
String sMat02;
//zone five
Point3d arPtSh05[0];
String sMat05;
//zone six
Point3d arPtSh06[0];
String sMat06;
//zone seven
Point3d arPtSh07[0];
String sMat07;
//zone eight
Point3d arPtSh08[0];
String sMat08;
//zone nine
Point3d arPtSh09[0];
String sMat09;
//zone ten
Point3d arPtSh10[0];
String sMat10;
//windows
Point3d arPtWindowVer[0];
Point3d arPtWindowHor[0];
//electra
Point3d arPtElectra[0];
//doorvoersparingen
Point3d arPtDVS[0];


//Dimpoints element.
// ***
// Start finding the points for diagonal dimensioning.
// ***
Beam arBmTmp[] = el.beam();
Beam arBm[0];
for(int i=0;i<arBmTmp.length();i++){
  if( arSSubLabel.find(arBmTmp[i].subLabel()) != -1 ) continue; 
  if( arBmTmp[i].name("beamcode").token(0) == "HK" ) continue;

  arBm.append(arBmTmp[i]);
}

Body arBd[0];
for(int i=0;i<arBm.length();i++){
  arBd.append(arBm[i].realBody());
}

Point3d ptsMinX[0];
Point3d ptsMaxX[0];
Point3d ptsMinY[0];
Point3d ptsMaxY[0];
   
double dMinimumX;
double dMaximumX;
double dMinimumY;
double dMaximumY;

int boundXSet = FALSE;  
int boundYSet = FALSE;
for (int i=0; i<arBd.length();i++){
  /*  
  if (_bOnDebug) {
    Body drBd = arBd[i];
    drBd.transformBy(ms2ps);
    dp.color(3);
    dp.draw(drBd);
  }
  */
  Point3d pts[] = arBd[i].allVertices();
  for (int j=0;j<pts.length();j++){
    //Place all points in the same plane
    double dCorr = vz.dotProduct(pts[j]-el.ptOrg());
    pts[j] = pts[j]-dCorr*vz;
    
    double dDist = vx.dotProduct(pts[j]-el.ptOrg());
    if(!boundXSet){
      boundXSet = TRUE;
      dMinimumX = dDist;
      dMaximumX = dDist;
      ptsMinX.append(pts[j]);
      ptsMaxX.append(pts[j]);
    }
    else{
      if( (dDist - dMinimumX)<=0.05 && (dDist - dMinimumX)>=-0.05 ){ //is dDist between -0.05 and 0.05?
        ptsMinX.append(pts[j]);
      }
      else if( (dDist - dMaximumX)<=0.05 && (dDist -dMaximumX)>=-0.05 ){
        ptsMaxX.append(pts[j]);
      }
      else if( (dDist - dMinimumX)<-0.05 ){
        dMinimumX = dDist;
        ptsMinX.setLength(0);
        ptsMinX.append(pts[j]);
      }
      else if( (dDist - dMaximumX)>0.05 ){
        dMaximumX = dDist;
        ptsMaxX.setLength(0);
        ptsMaxX.append(pts[j]);
      }
      else{
      }
    }
  
    dDist = vy.dotProduct(pts[j]-el.ptOrg());
    if(!boundYSet){
      boundYSet = TRUE;
      dMinimumY = dDist;
      dMaximumY = dDist;
      ptsMinY.append(pts[j]);
      ptsMaxY.append(pts[j]);
    }
    else{
      if( (dDist - dMinimumY)<=0.05 && (dDist - dMinimumY)>=-0.05 ){
        ptsMinY.append(pts[j]);
      }
      else if( (dDist - dMaximumY)<=0.05 && (dDist - dMaximumY)>=-0.05 ){
        ptsMaxY.append(pts[j]);
      }
      else if( (dDist - dMinimumY)<-0.05 ){
        dMinimumY = dDist;
        ptsMinY.setLength(0);
        ptsMinY.append(pts[j]);
      }
      else if( (dDist - dMaximumY)>0.05 ){
        dMaximumY = dDist;
        ptsMaxY.setLength(0);
        ptsMaxY.append(pts[j]);
      }
      else{
      }
    }
  }
}
Point3d ptMinXMinY;
Point3d ptMinXMaxY;

double dMin;
double dMax;
 
int boundSet = FALSE;
for(int i=0;i<ptsMinX.length();i++){
  double dDist = ptsMinX[i].dotProduct(vy);
  if(!boundSet){
    boundSet = TRUE;
    dMin = dDist;
    dMax = dDist;
    ptMinXMinY = ptsMinX[i];
    ptMinXMaxY = ptsMinX[i];
  }
  else{
    if(dDist<dMin){
      dMin = dDist;
      ptMinXMinY = ptsMinX[i];
    }
    else if(dDist>dMax){
      dMax = dDist;
      ptMinXMaxY = ptsMinX[i];
    }
    else{
    }
  }
}

Point3d ptMaxXMinY;
Point3d ptMaxXMaxY; 
boundSet = FALSE;
for(int i=0;i<ptsMaxX.length();i++){
  double dDist = ptsMaxX[i].dotProduct(vy);
  if(!boundSet){
    boundSet = TRUE;
    dMin = dDist;
    dMax = dDist;
    ptMaxXMinY = ptsMaxX[i];
    ptMaxXMaxY = ptsMaxX[i];
  }
  else{
    if(dDist<dMin){
      dMin = dDist;
      ptMaxXMinY = ptsMaxX[i];
    }
    else if(dDist>dMax){
      dMax = dDist;
      ptMaxXMaxY = ptsMaxX[i];
    }
    else{
    }
  }
}

Point3d ptMinYMinX;
Point3d ptMinYMaxX;
boundSet = FALSE;
for(int i=0;i<ptsMinY.length();i++){
  double dDist = ptsMinY[i].dotProduct(vx);
  if(!boundSet){
    boundSet = TRUE;
    dMin = dDist;
    dMax = dDist;
    ptMinYMinX = ptsMinY[i];
    ptMinYMaxX = ptsMinY[i];
  }
  else{
    if(dDist<dMin){
      dMin = dDist;
      ptMinYMinX = ptsMinY[i];
    }
    else if(dDist>dMax){
      dMax = dDist;
      ptMinYMaxX = ptsMinY[i];
    }
    else{
    }
  }
}

Point3d ptMaxYMinX;
Point3d ptMaxYMaxX;
boundSet = FALSE;
for(int i=0;i<ptsMaxY.length();i++){
  double dDist = ptsMaxY[i].dotProduct(vx);
  if(!boundSet){
    boundSet = TRUE;
    dMin = dDist;
    dMax = dDist;
    ptMaxYMinX = ptsMaxY[i];
    ptMaxYMaxX = ptsMaxY[i];
  }
  else{
    if(dDist<dMin){
      dMin = dDist;
      ptMaxYMinX = ptsMaxY[i];
    }
    else if(dDist>dMax){
      dMax = dDist;
      ptMaxYMaxX = ptsMaxY[i];
    }
    else{
    }
  }
}
// ***
// End of finding points element dimensioning.
// ***
arPtEl.append(ptMinXMinY);
arPtEl.append(ptMinYMinX);
arPtEl.append(ptMinYMaxX);
arPtEl.append(ptMaxXMinY);
arPtEl.append(ptMaxXMaxY);
arPtEl.append(ptMaxYMaxX);
arPtEl.append(ptMaxYMinX);
arPtEl.append(ptMinXMaxY);

int arNBmType[0];
arNBmType.append(_kDakCenterJoist);
int arNBmHsbId[0];
arNBmHsbId.append(4104);
String arSBmCodes[0];
arSBmCodes.append("A");
arSBmCodes.append("B");
arSBmCodes.append("C");
arSBmCodes.append("B1");
arSBmCodes.append("B2");
arSBmCodes.append("D1");
arSBmCodes.append("D2");
String arSBmCodeOpening[0];
arSBmCodeOpening.append("RVL");
arSBmCodeOpening.append("RVR");
arSBmCodeOpening.append("RVB");
arSBmCodeOpening.append("RVO");
Beam arBmVer[0];
Beam arBmWindow[0];
for(int i=0; i<arBm.length(); i++){
  if( arNBmType.find(arBm[i].type()) != -1 || arNBmHsbId.find(arBm[i].hsbId().atoi()) != -1 ){
    arBmVer.append(arBm[i]);
  }
  if( arBm[i].vecX().isPerpendicularTo(vy) && arSBmCodes.find(arBm[i].name("beamcode").token(0)) != -1 ){
    arBmToDimHor.append(arBm[i]);
  }
  if(arBm[i].name("hsbId").atoi() == 4109 || arBm[i].name("hsbId").atoi() == 4110 ){
    arPtBlock.append(arBm[i].ptCen());
  }
  if( arSBmCodeOpening.find(arBm[i].name("beamcode").token(0)) != -1){
    arBmWindow.append(arBm[i]);
  }
}

arBmVer = el.vecX().filterBeamsPerpendicularSort(arBmVer);
for(int i=0;i<arBmVer.length();i++){
//  if( (i==0) || (i==arBmVer.length()-1) )continue;
  arBmToDimVer.append(arBmVer[i]);
}

for(int i=0;i<arBmWindow.length();i++){
  Beam bm = arBmWindow[i];

  if(bm.name("beamcode").token(0) == "RVL"){
    arPtWindowHor.append(bm.ptCen() + el.vecX() * 0.5 * bm.dD(el.vecX()));
  }
  else if(bm.name("beamcode").token(0) == "RVR"){
    arPtWindowHor.append(bm.ptCen() - el.vecX() * 0.5 * bm.dD(el.vecX()));
  }
  else if(bm.name("beamcode").token(0) == "RVB"){
    arPtWindowVer.append(bm.ptCen() - el.vecY() * 0.5 * bm.dD(el.vecY()));
  }
  else if(bm.name("beamcode").token(0) == "RVO"){
    arPtWindowVer.append(bm.ptCen() + el.vecY() * 0.5 * bm.dD(el.vecY()));
  }
  else{
    reportWarning("Error in opening dimensioning.\nContact HSB; as@hsb-cad.com.");
  }
}

Sheet arShTmp[] = el.sheet();
Sheet arSh[0];
for(int i=0; i<arShTmp.length(); i++){
  if( arSSubLabel.find(arShTmp[i].subLabel()) != -1 ) continue; 
  arSh.append(arShTmp[i]);
}
for(int i=0; i<arSh.length(); i++){
	
	Body bdSh = arSh[i].realBody();
	Point3d arPt[] = bdSh.allVertices();
	double dMinX;
	double dMaxX;
	double dMinY;
	double dMaxY;
	int nMinMaxSet = FALSE;
	for( int p=0;p<arPt.length();p++ ){
		Point3d pt = arPt[p];
		double dDistX = vx.dotProduct(pt - el.ptOrg());
		double dDistY = vy.dotProduct(pt - el.ptOrg());
		
		if( !nMinMaxSet ){
			nMinMaxSet = TRUE;
			dMinX = dDistX;
			dMaxX = dDistX;
			dMinY = dDistY;
			dMaxY = dDistY;
		}
		else{
			if( (dMinX - dDistX) > dEps ){
				dMinX = dDistX;
			}
			if( (dDistX - dMaxX) > dEps ){
				dMaxX = dDistX;
			}
			if( (dMinY - dDistY) > dEps ){
				dMinY = dDistY;
			}
			if( (dDistY - dMaxY) > dEps ){
				dMaxY = dDistY;
			}
		}
	}

  if( arSh[i].myZoneIndex() == 1 ){// Zone 1
    if(sMat01 == "") sMat01 = arSh[i].material();

    arPtSh01.append( el.ptOrg() + vx * dMinX + vy * dMinY );
    arPtSh01.append( el.ptOrg() + vx * dMinX + vy * dMaxY );
    arPtSh01.append( el.ptOrg() + vx * dMaxX + vy * dMinY );
    arPtSh01.append( el.ptOrg() + vx * dMaxX + vy * dMaxY );
  }
  else if( arSh[i].myZoneIndex() == 2 ){// Zone 2
    if(sMat02 == "") sMat02 = arSh[i].material();

    arPtSh02.append( el.ptOrg() + vx * dMinX + vy * dMinY );
    arPtSh02.append( el.ptOrg() + vx * dMinX + vy * dMaxY );
    arPtSh02.append( el.ptOrg() + vx * dMaxX + vy * dMinY );
    arPtSh02.append( el.ptOrg() + vx * dMaxX + vy * dMaxY );    
  }
  else if( arSh[i].myZoneIndex() == 5 ){// Zone 5
    if(sMat05 == "") sMat05 = arSh[i].material();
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
    arPtSh05.append(el.ptOrg() + vy * dTop);
  }
  else if( arSh[i].myZoneIndex() == -1 ){// Zone -1
    if(sMat06 == "") sMat06 = arSh[i].material();

    arPtSh06.append( el.ptOrg() + vx * dMinX + vy * dMinY );
    arPtSh06.append( el.ptOrg() + vx * dMinX + vy * dMaxY );
    arPtSh06.append( el.ptOrg() + vx * dMaxX + vy * dMinY );
    arPtSh06.append( el.ptOrg() + vx * dMaxX + vy * dMaxY );
  }
  else if( arSh[i].myZoneIndex() == -2 ){// Zone -2
    if(sMat07 == "") sMat07 = arSh[i].material();

    arPtSh07.append( el.ptOrg() + vx * dMinX + vy * dMinY );
    arPtSh07.append( el.ptOrg() + vx * dMinX + vy * dMaxY );
    arPtSh07.append( el.ptOrg() + vx * dMaxX + vy * dMinY );
    arPtSh07.append( el.ptOrg() + vx * dMaxX + vy * dMaxY );    
  }
  else if( arSh[i].myZoneIndex() == -3 ){// Zone -3
    if(sMat08 == "") sMat08 = arSh[i].material();

    arPtSh08.append( el.ptOrg() + vx * dMinX + vy * dMinY );
    arPtSh08.append( el.ptOrg() + vx * dMinX + vy * dMaxY );
    arPtSh08.append( el.ptOrg() + vx * dMaxX + vy * dMinY );
    arPtSh08.append( el.ptOrg() + vx * dMaxX + vy * dMaxY );    
  }
  else if( arSh[i].myZoneIndex() == -4 ){// Zone -4
    if(sMat09 == "") sMat09 = arSh[i].material();

    arPtSh09.append( el.ptOrg() + vx * dMinX + vy * dMinY );
    arPtSh09.append( el.ptOrg() + vx * dMinX + vy * dMaxY );
    arPtSh09.append( el.ptOrg() + vx * dMaxX + vy * dMinY );
    arPtSh09.append( el.ptOrg() + vx * dMaxX + vy * dMaxY );    
  }
  else if( arSh[i].myZoneIndex() == -5 ){// Zone -5
    if(sMat10 == "") sMat10 = arSh[i].material();

    arPtSh10.append( el.ptOrg() + vx * dMinX + vy * dMinY );
    arPtSh10.append( el.ptOrg() + vx * dMinX + vy * dMaxY );
    arPtSh10.append( el.ptOrg() + vx * dMaxX + vy * dMinY );
    arPtSh10.append( el.ptOrg() + vx * dMaxX + vy * dMaxY );
  }
}

TslInst arTsl[] = el.tslInst();
for(int i=0; i<arTsl.length(); i++){
  if(arTsl[i].scriptName() == "SW-Hijsvoorziening"){
    arPtHoist.append(arTsl[i].gripPoint(0));
    arPtHoist.append(arTsl[i].gripPoint(1));
  }
  if(arTsl[i].scriptName() == "SW-Dakdoorvoer"){
    //arPtDVS.append(arTsl[i].ptOrg());
    ElemText arElTxt[] = el.elemTexts();
    for(int j=0;j<arElTxt.length();j++){
      if(arElTxt[j].text() == "DVS" && arElTxt[j].idRef() == arTsl[i]){
        arPtDVS.append(arElTxt[j].ptOrg());
      }
    }    
  }
  if(arTsl[i].scriptName() == "SW-Loodstroken" || arTsl[i].scriptName() == "SW-DPC-Slabbe"){
    arPtDPCLeft.append(arTsl[i].ptOrg());
  }
}

//Distance to element. 
double dDimLeft = dDimOff;
//Distance to element. 
double dDimBottom = dDimOff;

//Dim blocks.
if( arPtBlock.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtBlock);
  //Add extreme points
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
  dp.draw(T("Klossen"), ptNameLeft, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;
}

//Dim Hoist anchors/ropes.
if( arPtHoist.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtHoist);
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
  dp.draw(T("SW-Hijsvoorziening"), ptNameLeft, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;

  if(arBmToDimVer.length()==0)return;
  Beam bmRef = arBmToDimVer[0];
  if(el.vecX().isParallelTo(bmRef.vecX())){
    //Dim on bottom
    Point3d arPtDimBottom[0];
    arPtDimBottom.append(arPtHoist);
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
    Point3d ptNameBottom = ptMinY + vx * (dMaxX + dTextOff) - vy * dDimBottom;
    ptNameBottom.transformBy(ms2ps);
    dp.draw(T("SW-Hijsvoorziening"), ptNameBottom, vxps, vyps, 1, 0);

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
      //Project points
      arPtDimBottom = lnMsX.projectPoints(arPtDimBottom);
      Point3d arPtDimB[0];
      for(int j=0; j<(arPtDimBottom.length() - 1);j++){
        if(j==0){
          arPtDimB.append(arPtDimBottom[j]);
        }
        double dBetweenPoints = (arPtDimBottom[j+1] - arPtDimBottom[j]).length();
        if( dBetweenPoints > dEps ){
          arPtDimB.append(arPtDimBottom[j+1]);
        }
      }
      arPtDimBottom = arPtDimB;

      //Define dimline
      DimLine dimLnBottom(arTsl[i].ptOrg() + vy * U(50), vx, vy);
      Dim dimBottom(dimLnBottom, arPtDimBottom, "<>", "<>", _kDimDelta);
      dimBottom.transformBy(ms2ps);
      //Draw dimline
      dp.draw(dimBottom);
      //Draw name of dimline
      
      Point3d ptNameBottom = arTsl[i].ptOrg() + vx * (vx.dotProduct(ptMaxX - arTsl[i].ptOrg()) + dTextOff) + vy * U(50);
      ptNameBottom.transformBy(ms2ps);ptNameBottom.vis(1);
      dp.draw(arTsl[i].scriptName(), ptNameBottom, vxps, vyps, 1, 0);
    }
  }
}

//Dim zone 0
DimLine dimTempLeft(ptMinX, vy, vx);
Point3d arPtDimTemp[0];
arPtDimTemp.append(dimTempLeft.collectDimPoints(arBmToDimHor, _kLeftAndRight));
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
  dp.draw(T("Steunregels"), ptName, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;
}

DimLine dimTempBottom(ptMaxY, vx, -vy);
arPtDimTemp.setLength(0);
arPtDimTemp.append(dimTempBottom.collectDimPoints(arBmToDimVer, _kCenter));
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
  Dim dimBottom(dimLnBottom, arPtDimBottom, "<>", "(<>)", _kDimPar, _kDimPerp);
  dimBottom.setDeltaOnTop(TRUE);
  dimBottom.setReadDirection(-vx+vy);
  dimBottom.transformBy(ms2ps);


  //Draw dimline
  dp.draw(dimBottom);
  //Draw name of dimline
  Point3d ptNameBottom = ptMinY + vx * (dMaxX + dTextOff) - vy * dDimBottom;
  ptNameBottom.transformBy(ms2ps);
  dp.draw(T("Center spacing rafters"), ptNameBottom, vxps, vyps, 1, 0);

  //Increase distance for next dimline.
  dDimBottom = dDimBottom + 2.5 * dBetweenDim;
}

//Dim zone 1
if( arPtSh01.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtSh01);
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
  dp.draw(sMat01, ptName, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;

  
  //Dim on Bottom
  Point3d arPtDimBottom[0];
  arPtDimBottom.append(arPtSh01);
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
  Point3d ptNameBottom = ptMinY + vx * (dMaxX + dTextOff) - vy * dDimBottom;
  ptNameBottom.transformBy(ms2ps);
  dp.draw(sMat01, ptNameBottom, vxps, vyps, 1, 0);

  //Increase distance for next dimline.
  dDimBottom = dDimBottom + dBetweenDim;
}

//Dim zone 2
if( arPtSh02.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtSh02);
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
  dp.draw(sMat02, ptName, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;

  
  //Dim on Bottom
  Point3d arPtDimBottom[0];
  arPtDimBottom.append(arPtSh02);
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
  Point3d ptNameBottom = ptMinY + vx * (dMaxX + dTextOff) - vy * dDimBottom;
  ptNameBottom.transformBy(ms2ps);
  dp.draw(sMat02, ptNameBottom, vxps, vyps, 1, 0);

  //Increase distance for next dimline.
  dDimBottom = dDimBottom + dBetweenDim;
}

//Dim zone 5
if( arPtSh05.length() > 0 ){
  //Increase distance for this dimline because of cumm dim.
  dDimLeft = dDimLeft + 1.5 * dBetweenDim;
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtSh05);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.projectPoints(arPtDimLeft);
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  if( abs(vx.dotProduct(ptMinYMaxX - ptMinYMinX)) < dEps){
    Line ln(el.ptOrg(), -vy);
    arPtDimLeft = ln.orderPoints(arPtDimLeft);
  }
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
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "(<>)", _kDimPar, _kDimPerp);
  dimLeft.setDeltaOnTop(TRUE);
  dimLeft.setReadDirection(vy-vx);
  dimLeft.transformBy(ms2ps);

  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptName = dimLnLeft.ptOrg() - vy * dTextOff;
  ptName.transformBy(ms2ps);
  dp.draw(sMat05, ptName, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;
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
  dp.draw(sMat06, ptNameLeft, vyps, -vxps, -1, 0);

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
  Point3d ptNameBottom = ptMinY + vx * (dMaxX + dTextOff) - vy * dDimBottom;
  ptNameBottom.transformBy(ms2ps);
  dp.draw(sMat06, ptNameBottom, vxps, vyps, 1, 0);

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
  dp.draw(sMat07, ptName, vyps, -vxps, -1, 0);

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
  Point3d ptNameBottom = ptMinY + vx * (dMaxX + dTextOff) - vy * dDimBottom;
  ptNameBottom.transformBy(ms2ps);
  dp.draw(sMat07, ptNameBottom, vxps, vyps, 1, 0);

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
  dp.draw(sMat08, ptName, vyps, -vxps, -1, 0);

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
  Point3d ptNameBottom = ptMinY + vx * (dMaxX + dTextOff) - vy * dDimBottom;
  ptNameBottom.transformBy(ms2ps);
  dp.draw(sMat08, ptNameBottom, vxps, vyps, 1, 0);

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
  dp.draw(sMat09, ptName, vyps, -vxps, -1, 0);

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
  Point3d ptNameBottom = ptMinY + vx * (dMaxX + dTextOff) - vy * dDimBottom;
  ptNameBottom.transformBy(ms2ps);
  dp.draw(sMat09, ptNameBottom, vxps, vyps, 1, 0);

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
  dp.draw(sMat10, ptName, vyps, -vxps, -1, 0);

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
  Point3d ptNameBottom = ptMinY + vx * (dMaxX + dTextOff) - vy * dDimBottom;
  ptNameBottom.transformBy(ms2ps);
  dp.draw(sMat10, ptNameBottom, vxps, vyps, 1, 0);

  //Increase distance for next dimline.
  dDimBottom = dDimBottom + dBetweenDim;
}

//Dim element
if( TRUE ){//Always drawn
  //Increase distance for this dimline because of cumm dim.
  dDimLeft = dDimLeft + 1.5 * dBetweenDim;
  Point3d arPtDimLeft[0];
  //Add extreme points
  arPtDimLeft.append(arPtEl);
  arPtDimLeft.append(ptMaxY);
//  arPtDimLeft.append(ptMinY);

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
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "(<>)", _kDimPar, _kDimPerp);
  dimLeft.setDeltaOnTop(TRUE);
  dimLeft.setReadDirection(vy-vx);
  dimLeft.transformBy(ms2ps);

  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptName = dimLnLeft.ptOrg() - vy * dTextOff;
  ptName.transformBy(ms2ps);
  dp.draw(T("Total length"), ptName, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;

  
  //Dim on Bottom
  Point3d arPtDimBottom[0];
  //Add extreme points
  arPtDimBottom.append(arPtEl);
//  arPtDimBottom.append(ptMaxX);
//  arPtDimBottom.append(ptMinX);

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
  Dim dimBottom(dimLnBottom, arPtDimBottom, "<>", "(<>)", _kDimPar, _kDimPerp);
  dimBottom.setDeltaOnTop(TRUE);
  dimBottom.setReadDirection(-vx+vy);
  dimBottom.transformBy(ms2ps);

  //Draw dimline
  dp.draw(dimBottom);
  //Draw name of dimline
  Point3d ptNameBottom = ptMinY + vx * (dMaxX + dTextOff) - vy * dDimBottom;
  ptNameBottom.transformBy(ms2ps);
  dp.draw(T("Total length"), ptNameBottom, vxps, vyps, 1, 0);

  //Increase distance for next dimline.
  dDimBottom = dDimBottom + 2.5 * dBetweenDim;

}

//Dim windows
if( arPtWindowVer.length() > 0 ){
  //Increase distance for this dimline because of cumm dim.
  dDimLeft = dDimLeft + 1.5 * dBetweenDim;
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtWindowVer);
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
  dp.draw(T("Opening"), ptNameLeft, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;
}
if( arPtWindowHor.length() > 0 ){
  //Dim on bottom
  Point3d arPtDimBottom[0];
  arPtDimBottom.append(arPtWindowHor);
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
  Point3d ptNameBottom = ptMinY + vx * (dMaxX + dTextOff) - vy * dDimBottom;
  ptNameBottom.transformBy(ms2ps);
  dp.draw(T("Opening"), ptNameBottom, vxps, vyps, 1, 0);

  //Increase distance for next dimline.
  dDimBottom = dDimBottom + 2.5*dBetweenDim;
}

//Dim DVS
if( arPtDVS.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtDVS);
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
  //Increase distance for next dimline.
  dDimLeft = dDimLeft + 1.5 * dBetweenDim;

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
  dp.draw(T("Doorvoersparing"), ptNameLeft, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;


  //Dim on bottom
  Point3d arPtDimBottom[0];
  arPtDimBottom.append(arPtDVS);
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
  Point3d ptNameBottom = ptMinY + vx * (dMaxX + dTextOff) - vy * dDimBottom;
  ptNameBottom.transformBy(ms2ps);
  dp.draw(T("Doorvoersparing"), ptNameBottom, vxps, vyps, 1, 0);

  //Increase distance for next dimline.
  dDimBottom = dDimBottom + 2.5*dBetweenDim;
}
double dTextHeight = dp.textHeightForStyle("Textheight", sDimLayout);
double dTextLength = dp.textLengthForStyle(el.dFloorGroupHeight() + "+", sDimLayout);
//Calculate Square meters.
//Calculate m2 beams
double dM2Bm;
//Loop over all beams
for(int i=0;i<arBm.length();i++){
  //assign current beam to bm.
  Beam bm = arBm[i];
  if(	(el.vecZ().dotProduct(bm.ptCen() - el.ptOrg()) > 0) ||
	(el.vecZ().dotProduct(el.ptOrg() - bm.ptCen()) > el.zone(0).dH()) ||
	(arBmFilterM2.find(bm.name("beamcode").token(0)) != -1) ) {
		continue;
  }
  Plane plEle(el.ptOrg(), vz);// = el.profBrutto(0);
  Body bdBm=bm.realBody();
  PlaneProfile ppEl = el.profBrutto(0);
  PLine arPlEl[] = ppEl.allRings();
  if(arPlEl.length() == 0)return;
  PLine plEl = arPlEl[0];
  Body bdEl(plEl, U(500) * el.vecZ(), 0);
  Point3d ptM=bdEl.ptCen();
  Body bdWorld(ptM, el.vecX(), el.vecY(), el.vecZ(), U(10000), U(15000), U(1000), 0, 0, 0);
  bdWorld.subPart(bdEl);
  bdBm.subPart(bdWorld);
  PlaneProfile profBody = bdBm.extractContactFaceInPlane(plEle, 500);
  dM2Bm=profBody.area()/1000000 + dM2Bm;
}

//Calculate m2 element
double dM2El;
PlaneProfile profNe = el.profNetto(0);
profNe.transformBy(ms2ps);
profNe.vis(3);
profNe.transformBy(ps2ms);
dM2El = profNe.area()/1000000;

//Calculate m2 opening
PlaneProfile profBr = el.profBrutto(0);
profBr.transformBy(ms2ps);
profBr.vis(1);
profBr.transformBy(ps2ms);
double dM2Op =  profBr.area()/1000000  - profNe.area()/1000000;
String strM2El; strM2El.formatUnit(dM2El,2,2);
String strM2Bm; strM2Bm.formatUnit(dM2Bm,2,2);
String strM2Op; strM2Op.formatUnit(dM2Op,2,2);
Point3d ptM2 = _Pt0 - _YW * 0.25 * dTextHeight + _XW * 0.25 * dTextHeight;
dp.draw(T("Square meters element: ") + strM2El + " m2",ptM2, _XW, _YW, 1,-1);
dp.draw(T("Square meters timbers: ") + strM2Bm + " m2",ptM2 - _YW * 2 * dTextHeight, _XW, _YW, 1,-1);
dp.draw(T("Square meters opening: ") + strM2Op + " m2",ptM2 - _YW * 4 * dTextHeight, _XW, _YW, 1,-1);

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
//    dp.draw(bdSh6);
  }
  dp.color(1);
}   









#End
#BeginThumbnail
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
4`!1110`4444`%%%%`!1110!__]D`
`






#End
