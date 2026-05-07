#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
30.06.2008  -  version 1.5











#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 5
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
* Revised: Anno Sportel 040803
* Change:  First revision
*
* Revised: Anno Sportel 050203
* Change:  Add filtering for visualization and dimensioning.
*
* Revised: Anno Sportel 050207
* Change:  Add zone 1 as reference zone for zone 4 and 5.
*
* Revised: Anno Sportel 070227
* Change:  Create a version for horizontal elements
*
* Revised: Anno Sportel 080404 (v1.4)
* Change: Update layout
*
* modified by Anno Sportel
* date: 30.06.2008
* version 1.5: 	Update for MultiElements
*
*/


Unit(1,"mm"); // script uses mm

//Filter beams with specific beamcodes.
//Filter from visualisation
String arBmFilterVis[] = {
  "AS1A",
  "BB1A",
  "FS1A",
  "HK1A",
  "KS1A",
  "MP1A",
  "NK1A",
  "OR1A",
  "WS1A",
  "MP1B",
  "MP2A"
};
//Filter from dimsioning
String arBmFilterDim[] = {
  "AS1A",
  "BB1A",
  "FS1A",
  "GL1A",
  "HK1A",
  "KS1A",
  "MP1A",
  "NK1A",
  "NL1A",
  "OR1A",
  "RH1A",
  "RB1A",
  "SC1A",
  "SL1A",
  "WS1A",
  "MP1B",
  "MP2A"
};
//Filter beams with specific beamcodes.
//Filter from visualisation
int arShFilterVis[] = {
  
};
//Filter from dimsioning
int arShFilterDim[] = {
  2,
  3,
  -2,
  -3,
  -4,
  -5
};

//Used to set the distance to the element.
PropDouble dDimOff(0,U(300),T("Distance dimension line to element"));
PropDouble dBetweenDim(1,U(200),T("Distance between dimlines"));
PropDouble dTextOff(2,U(100),T("Distance text"));

//Used to set the dimensioning layout.
PropString sDimLayout(0,_DimStyles,"Dimension layout");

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

Beam arBmTmp[] = el.beam();
Sheet arShTmp[] = el.sheet();
TslInst arTslInstTmp[] = el.tslInst();

String sElNumber = el.number();
CoordSys csPreTransformation;
Element elPreTransformation = el;
if( sElNumber.token(0, "-") == "ME" ){
	TslInst arTsl[] = el.tslInst();
	Element arSubElements[0];
	for( int i=0;i<arTsl.length();i++ ){
		TslInst tsl = arTsl[i];
		
		if( tsl.scriptName() == "UN_Cmb-MultiElement" ){
			Entity arEnt[] = tsl.entity();
			for( int j=0;j<arEnt.length();j++ ){
				Entity ent = arEnt[j];
				Element elSub = (Element)ent;
				if( elSub.bIsValid() ){
					arSubElements.append(elSub);
					if( arSubElements.length() == 1 ){
						csEl = elSub.coordSys();
						elPreTransformation = elSub;
						
						arBmTmp.setLength(0);
						arShTmp.setLength(0);
						arTslInstTmp.setLength(0);
					}
					arBmTmp.append(elSub.beam());
					arShTmp.append(elSub.sheet());
					arTslInstTmp.append(elSub.tslInst());
				}
			}
		}
	}
}
csPreTransformation.setToAlignCoordSys(
	elPreTransformation.ptOrg(), 
	elPreTransformation.vecX(), elPreTransformation.vecY(), elPreTransformation.vecZ(), 
	el.ptOrg(), 
	el.vecX(), el.vecY(), el.vecZ()
);
csPreTransformation.transformBy(ms2ps);

Display dp(-1);
dp.dimStyle(sDimLayout); // dimstyle was adjusted for display in paper space, sets textHeight

//Vectors in model space
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();

Vector3d vxTemp = csEl.vecX();
vxTemp.transformBy(csPreTransformation);
vxTemp.normalize();
Vector3d vyTemp = csEl.vecY();
vyTemp.transformBy(csPreTransformation);
vyTemp.normalize();
Vector3d vzTemp = csEl.vecZ();
vzTemp.transformBy(csPreTransformation);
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


//Vectors in paper space
Vector3d vxps = vx; vxps.transformBy(csPreTransformation);
Vector3d vyps = vy; vyps.transformBy(csPreTransformation);
Vector3d vzps = vz; vzps.transformBy(csPreTransformation);

GenBeam arGenBm[0];
Beam arBm[0];
for(int i=0;i<arBmTmp.length();i++){
  Beam bm = arBmTmp[i];
  if( arBmFilterVis.find(bm.name("beamcode").token(0)) == -1 ){
    dp.color(bm.color());
    Body bd(bm.realBody());
    bd.transformBy(csPreTransformation);
//    dp.draw(bd);
  }
  if( arBmFilterDim.find(bm.name("beamcode").token(0)) == -1 ){
    arBm.append(bm);
    arGenBm.append((GenBeam)bm);
  }
}

Sheet arSh[0];
for(int i=0;i<arShTmp.length();i++){
  Sheet sh = arShTmp[i];
  if( arShFilterVis.find(sh.myZoneIndex()) == -1 ){
    dp.color(sh.color());
    Body bd(sh.realBody());
    bd.transformBy(csPreTransformation);
//    dp.draw(bd);
  }
  if( arShFilterDim.find(sh.myZoneIndex()) == -1 ){
    arSh.append(sh);
    arGenBm.append((GenBeam)sh);
  }
}
TslInst arTsl[0];
arTsl.append(arTslInstTmp);

//Calculate extreme points in vx and vy direction. Exclude zone 4 and 5.
Point3d ptMaxX, ptMinX;
Point3d ptMaxY, ptMinY;
double dMaxX, dMinX;
double dMaxY, dMinY;
int nXSet = FALSE;
int nYSet = FALSE;
for(int i=0; i<arGenBm.length(); i++){
  if( (arShFilterVis.find(arGenBm[i].myZoneIndex()) != -1) || (arShFilterVis.find(arGenBm[i].myZoneIndex()) != -1) ) continue;
  if( (arBmFilterVis.find(arGenBm[i].name("beamcode").token(0)) != -1) || (arBmFilterVis.find(arGenBm[i].name("beamcode").token(0)) != -1) ) continue;

  Body bd = arGenBm[i].realBody();
  Point3d arPt[] = bd.allVertices();

  for(int j=0; j<arPt.length(); j++){
    double dDistX = vx.dotProduct(arPt[j] - csEl.ptOrg());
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
    double dDistY = vy.dotProduct(arPt[j] - csEl.ptOrg());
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
ptMaxX = csEl.ptOrg() + vx * dMaxX + vy * dMinY;
ptMinX = csEl.ptOrg() + vx * dMinX + vy * dMinY;
ptMaxY = csEl.ptOrg() + vy * dMaxY + vx * dMaxX;
ptMinY = csEl.ptOrg() + vy * dMinY + vx * dMaxX;
//extreme points calculated
Point3d ptMinXMaxY = csEl.ptOrg() + vx * dMinX + vy * dMaxY;

//Lines to order points
Line lnMsX(ptMinXMaxY, vx);
Line lnMsY(ptMinXMaxY, vy);

//array's with dimpoints/objects.
Point3d arPtShOut[0];
Sheet arShCounterB[0];
Sheet arShTileB[0];

for(int i=0; i<arSh.length(); i++){
  if( arSh[i].myZoneIndex() == 1 ){// Zone 1
    PLine pLine(arSh[i].plEnvelope());
    arPtShOut.append(pLine.vertexPoints(FALSE));
  }
  else if( arSh[i].myZoneIndex() == 4 ){// Zone 4
    arShCounterB.append(arSh[i]);
  }
  else if( arSh[i].myZoneIndex() == 5 ){// Zone 5
    arShTileB.append(arSh[i]);
  }
}

//Calculate extreme points of zone 1
arPtShOut = lnMsY.orderPoints(arPtShOut);
Point3d ptShMinY = arPtShOut[0];
Point3d ptShMaxY = arPtShOut[arPtShOut.length() - 1];
arPtShOut = lnMsX.orderPoints(arPtShOut);
Point3d ptShMinX = arPtShOut[0];
Point3d ptShMaxX = arPtShOut[arPtShOut.length() - 1];

//Distance to element in minus x direction of element. 
double dDimLeft = dDimOff;
//Distance to element in y direction of element. 
double dDimTop = dDimOff;

//Dim zone 1
if( arPtShOut.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtShOut);

  //Order points
  arPtDimLeft = lnMsY.projectPoints(arPtDimLeft);
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  //Define dimline
  DimLine dimLnLeft(ptMaxX + vx * dDimLeft, vy, -vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptName = dimLnLeft.ptOrg() - vy * dTextOff;
  ptName.transformBy(csPreTransformation);
  dp.draw(T("Outer plate"), ptName, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;

  
  //Dim on top
  Point3d arPtDimTop[0];
  arPtDimTop.append(arPtShOut);

  //Order points
  arPtDimTop = lnMsX.projectPoints(arPtDimTop);
  arPtDimTop = lnMsX.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxY + vy * dDimTop, vx, vy);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = dimLnTop.ptOrg() + vx * dTextOff;
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Outer plate"), ptNameTop, vxps, vyps, 1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}

//Dim element
if( TRUE ){//Always drawn
  Point3d arPtDimLeft[0];
  //Add extreme points
  arPtDimLeft.append(ptShMaxY);
  arPtDimLeft.append(ptShMinY);

  //Order points
  arPtDimLeft = lnMsY.projectPoints(arPtDimLeft);
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  //Define dimline
  DimLine dimLnLeft(ptMaxX + vx * dDimLeft, vy, -vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptName = dimLnLeft.ptOrg() - vy * dTextOff;
  ptName.transformBy(csPreTransformation);
  dp.draw(T("Total length"), ptName, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;

  
  //Dim on top
  Point3d arPtDimTop[0];
  //Add extreme points
  arPtDimTop.append(ptShMaxX);
  arPtDimTop.append(ptShMinX);

  //Order points
  arPtDimTop = lnMsX.projectPoints(arPtDimTop);
  arPtDimTop = lnMsX.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxY + vy * dDimTop, vx, vy);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = dimLnTop.ptOrg() + vx * dTextOff;
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Total length"), ptNameTop, vxps, vyps, 1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}

//Dim zone 4
if( arShCounterB.length() > 0 ){
  Point3d arPtDimLeft[0];
  //Add extreme points
  arPtDimLeft.append(ptShMaxY);
  arPtDimLeft.append(ptShMinY);
  
  //Define dimline
  DimLine dimLnLeft(ptMaxX + vx * dDimLeft, vy, -vx);
  
  Point3d ptMin;
  Point3d ptMax;
  double dMin;
  double dMax;
  int nMinMaxSet = FALSE;
  for(int i=0; i<arShCounterB.length(); i++){
    Point3d arPtVertex[] = Body(arShCounterB[i].envelopeBody()).allVertices();
    for(int j=0; j<arPtVertex.length(); j++){
      double dDist = vy.dotProduct(arPtVertex[j] - csEl.ptOrg());
      if( !nMinMaxSet ){
        nMinMaxSet = TRUE;
        dMin = dDist;
        dMax = dDist;
        ptMin = arPtVertex[j];
        ptMax = arPtVertex[j];
      }
      else{
        if( dMin - dDist > U(0.5) ){
          dMin = dDist;
          ptMin = arPtVertex[j];
        }
        else if( dDist - dMax > U(0.5) ){
          dMax = dDist;
          ptMax = arPtVertex[j];
        }
      }
    }
  }
  arPtDimLeft.append(ptMin);
  arPtDimLeft.append(ptMax);

  //Order points
  arPtDimLeft = lnMsY.projectPoints(arPtDimLeft);
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptName = dimLnLeft.ptOrg() - vy * dTextOff;
  ptName.transformBy(csPreTransformation);
  dp.draw(T("Counter batten"), ptName, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;
  
  //Dim on top
  Point3d arPtDimTop[0];
  //Add extreme points
  arPtDimTop.append(ptShMaxX);
  arPtDimTop.append(ptShMinX);

  //Define dimline
  DimLine dimLnTop(ptMaxY + vy * dDimTop, vx, vy);
  for(int i=0; i<arShCounterB.length(); i++){
    arPtDimTop.append(arShCounterB[i].dimPoints(dimLnTop, _kCenter));
  }
  //Order points
  arPtDimTop = lnMsX.projectPoints(arPtDimTop);
  arPtDimTop = lnMsX.orderPoints(arPtDimTop);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = dimLnTop.ptOrg() + vx * dTextOff;
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Counter batten"), ptNameTop, vxps, vyps, 1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}

//Dim zone 5
if( arShTileB.length() > 0 ){
  Point3d arPtDimLeft[0];
  //Add extreme points
  arPtDimLeft.append(ptShMaxY);
  arPtDimLeft.append(ptShMinY);
  
  //Define dimline
  DimLine dimLnLeft1(ptMaxX + vx * dDimLeft, vy, -vx);
  for(int i=0; i<arShTileB.length(); i++){
    if(arShTileB[i].label() == "LOS/VAST"){
      Point3d ptText = arShTileB[i].ptCen() + vy * arShTileB[i].dL();
      ptText.transformBy(csPreTransformation);
      dp.draw("LOS/VAST", ptText, _XW, _YW, 0, 1);
    }
    arPtDimLeft.append(arShTileB[i].dimPoints(dimLnLeft1, _kRight));
  }
  //Order points
  arPtDimLeft = lnMsY.projectPoints(arPtDimLeft);
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  Dim dimLeft1(dimLnLeft1, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft1.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimLeft1);
  //Draw name of dimline
  Point3d ptName1 = dimLnLeft1.ptOrg() - vy * dTextOff;
  ptName1.transformBy(csPreTransformation);
  dp.draw(T("Tile batten delta"), ptName1, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;
  //Define dimline
  DimLine dimLnLeft2(ptMaxX + vx * dDimLeft, vy, -vx);
  Dim dimLeft2(dimLnLeft2, arPtDimLeft, "<>", "<>", _kDimNone, _kDimPerp);
  dimLeft2.setDeltaOnTop(TRUE);
  dimLeft2.setReadDirection(-vx+vy);
  dimLeft2.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimLeft2);
  //Draw name of dimline
  Point3d ptName2 = dimLnLeft2.ptOrg() - vy * dTextOff;
  ptName2.transformBy(csPreTransformation);
  dp.draw(T("Tile batten cumm."), ptName2, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;
  
  //Dim on top
  Point3d arPtDimTop[0];
  //Add extreme points
  arPtDimTop.append(ptShMaxX);
  arPtDimTop.append(ptShMinX);

  //Define dimline
  DimLine dimLnTop(ptMaxY + vy * dDimTop, vx, vy);
  Point3d ptMin;
  Point3d ptMax;
  double dMin;
  double dMax;
  int nMinMaxSet = FALSE;
  for(int i=0; i<arShTileB.length(); i++){
    Point3d arPtVertex[] = Body(arShTileB[i].envelopeBody()).allVertices();
    for(int j=0; j<arPtVertex.length(); j++){
      double dDist = vx.dotProduct(arPtVertex[j] - csEl.ptOrg());
      if( !nMinMaxSet ){
        nMinMaxSet = TRUE;
        dMin = dDist;
        dMax = dDist;
        ptMin = arPtVertex[j];
        ptMax = arPtVertex[j];
      }
      else{
        if( dMin - dDist > U(0.5) ){
          dMin = dDist;
          ptMin = arPtVertex[j];
        }
        else if( dDist - dMax > U(0.5) ){
          dMax = dDist;
          ptMax = arPtVertex[j];
        }
      }
    }
  }
  arPtDimTop.append(ptMin);
  arPtDimTop.append(ptMax);

  //Order points
  arPtDimTop = lnMsX.projectPoints(arPtDimTop);
  arPtDimTop = lnMsX.orderPoints(arPtDimTop);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = dimLnTop.ptOrg() + vx * dTextOff;
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Tile batten"), ptNameTop, vxps, vyps, 1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}


// Debug only
if(_bOnDebug){
  Beam arBm[] = el.beam(); // collect all beams
  Sheet arShs1[] = el.sheet(1);
  Sheet arShs6[] = el.sheet(-1);
  for(int i=0;i<arBm.length();i++){
    Body bd = arBm[i].realBody();
    bd.transformBy(csPreTransformation);
    dp.color(32);
    dp.draw(bd);
  }
  for(int i=0;i<arShs1.length();i++){
    Body bdSh1 = arShs1[i].realBody();
    bdSh1.transformBy(csPreTransformation);
    dp.color(2);
    dp.draw(bdSh1);
  }
  for(int i=0;i<arShs6.length();i++){
    Body bdSh6 = arShs6[i].realBody();
    bdSh6.transformBy(csPreTransformation);
    dp.color(5);
    dp.draw(bdSh6);
  }
  dp.color(1);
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"SY,7_`#S3_OD4`'DQ?\\T
M_P"^10`>3%_SS3_OD4`'DQ?\\T_[Y%`!Y,7_`#S3_OD4`'DQ?\\T_P"^10`>
M3%_SS3_OD4`'DQ?\\T_[Y%`!Y,7_`#S3_OD4`'DQ?\\T_P"^10`>3%_SS3_O
MD4`'DQ?\\T_[Y%`!Y,7_`#S3_OD4`'DQ?\\T_P"^10`>3%_SS3_OD4`'DQ?\
M\T_[Y%`!Y,7_`#S3_OD4`'DQ?\\T_P"^10`>3%_SS3_OD4`'DQ?\\T_[Y%`!
MY,7_`#S3_OD4`'DQ?\\T_P"^10`>3%_SS3_OD4`'DQ?\\T_[Y%`!Y,7_`#S3
M_OD4`'DQ?\\T_P"^10`>3%_SS3_OD4`'DQ?\\T_[Y%`!Y,7_`#S3_OD4`'DQ
M?\\T_P"^10`>3%_SS3_OD4`'DQ?\\T_[Y%`!Y,7_`#S3_OD4`'DQ?\\T_P"^
M10`>3%_SS3_OD4`'DQ?\\T_[Y%`!Y,7_`#S3_OD4`'DQ?\\T_P"^10`>3%_S
MS3_OD4`'DQ?\\T_[Y%`!Y,7_`#S3_OD4`'DQ?\\T_P"^10`>3%_SS3_OD4`'
MDQ?\\T_[Y%`!Y,7_`#S3_OD4`24`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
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
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`$>)?[Z?]\G_
M`!H`,2_WT_[Y/^-`!B7^^G_?)_QH`,2_WT_[Y/\`C0`8E_OI_P!\G_&@`Q+_
M`'T_[Y/^-`!B7^^G_?)_QH`,2_WT_P"^3_C0`8E_OI_WR?\`&@`Q+_?3_OD_
MXT`&)?[Z?]\G_&@`Q+_?3_OD_P"-`!B7^^G_`'R?\:`#$O\`?3_OD_XT`&)?
M[Z?]\G_&@`Q+_?3_`+Y/^-`!B7^^G_?)_P`:`#$O]]/^^3_C0`8E_OI_WR?\
M:`#$O]]/^^3_`(T`&)?[Z?\`?)_QH`,2_P!]/^^3_C0`8E_OI_WR?\:`#$O]
M]/\`OD_XT`&)?[Z?]\G_`!H`,2_WT_[Y/^-`!B7^^G_?)_QH`,2_WT_[Y/\`
MC0`8E_OI_P!\G_&@`Q+_`'T_[Y/^-`!B7^^G_?)_QH`,2_WT_P"^3_C0`8E_
MOI_WR?\`&@`Q+_?3_OD_XT`&)?[Z?]\G_&@`Q+_?3_OD_P"-`!B7^^G_`'R?
M\:`#$O\`?3_OD_XT`&)?[Z?]\G_&@`Q+_?3_`+Y/^-`!B7^^G_?)_P`:`#$O
M]]/^^3_C0`8E_OI_WR?\:`#$O]]/^^3_`(T`&)?[Z?\`?)_QH`DH`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
'`*`"@`#_V0H`
`












#End
