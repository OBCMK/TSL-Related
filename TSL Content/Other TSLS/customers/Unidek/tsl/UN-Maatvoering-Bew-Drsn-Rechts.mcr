#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
30.06.2008  -  version 1.0









#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 0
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
* Revised: Anno Sportel 041021
* Change:  Make tsl indepent of orientation of the element in the viewport.
*
* Revised: Anno Sportel 050203
* Change:  Add filtering for visualization and dimensioning.
*
* modified by Anno Sportel
* date: 30.06.2008
* version 1.0: 	Update for MultiElements
*
*/


Unit(1,"mm"); // script uses mm


//Filter beams with specific beamcodes.
//Filter from visualisation
String arBmFilterVis[] = {
  "AL1A",
  "AL1B",
  "AL1C",
  "AL2A",
  "AL2B",
  "AL2C",
  "AL3A",
  "AL3B",
  "AL3C",
  "AS1A",
  "BB1A",
  "PL1A",
  "FS1A",
  "GP1A",
  "HK1A",
  "KK1A",
  "KL1A",
  "KS1A",
  "KS1B",
  "LW1A",
  "MP1A",
  "MP3A",
  "NK1A",
  "OR1A",
  "SC1A",
  "WS1A",
  "ZL1A",
  "MP1B",
  "MP2A",
  "WP1A"
};
//Filter from dimsioning
String arBmFilterDim[] = {
  "AL1A",
  "AL1B",
  "AL1C",
  "AL2A",
  "AL2B",
  "AL2C",
  "AL3A",
  "AL3B",
  "AL3C",
  "AS1A",
  "BB1A",
  "PL1A",
  "FS1A",
  "GP1A",
  "HK1A",
  "KK1A",
  "KL1A",
  "KS1A",
  "KS1B",
  "LW1A",
  "MP1A",
  "MP3A",
  "NK1A",
  "OR1A",
  "SC1A",
  "WS1A",
  "ZL1A",
  "MP1B",
  "MP2A",
  "WP1A"
};
//Filter beams with specific beamcodes.
//Filter from visualisation
int arShFilterVis[] = {
  4,
  5
};
//Filter from dimsioning
int arShFilterDim[] = {
  2,
  3,
  4,
  5,
  -2,
  -3,
  -4,
  -5
};

//Used to set the distance to the element.
PropDouble dDimOff(0,U(250),T("Distance dimension line to element"));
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

//Determine in which direction the element is shown in the viewport. Act accordingly.
Vector3d vx;
Vector3d vy;
Vector3d vz;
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

//Calculate extreme points in vy and vz direction. Exclude zone 4 and 5.
Point3d ptMaxX, ptMinX;
Point3d ptMaxY, ptMinY;
double dMaxX, dMinX;
double dMaxY, dMinY;
int nXSet = FALSE;
int nYSet = FALSE;
for(int i=0; i<arGenBm.length(); i++){
  //skip zone 4 and 5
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
ptMaxY = csEl.ptOrg() + vy * dMaxY + vx * dMinX;
ptMinY = csEl.ptOrg() + vy * dMinY + vx * dMinX;
//extreme points calculated

Point3d ptMinYInPs = ptMinX + vy * (dMinY - U(300)) - vx * U(50);
ptMinYInPs.transformBy(csPreTransformation);
dp.draw(T("Inner plate"), ptMinYInPs, _YW, -_XW, -1, 1);
Point3d ptMinYOutPs = ptMaxX + vy * (dMinY - U(300)) + vx * U(50);
ptMinYOutPs.transformBy(csPreTransformation);
dp.draw(T("Outer plate"), ptMinYOutPs, _YW, -_XW, -1, 1);

//Lines to order points
Line lnMsX(csEl.ptOrg(), vx);

//Distance to element. 
double dDimBottom = dDimOff;

//Dim element
if( TRUE ){//Always drawn
  //Dim on bottom
  Point3d arPtDimBottom[0];
  //Add extreme points
  arPtDimBottom.append(ptMaxX);
  arPtDimBottom.append(ptMinX);

  //Order points
  arPtDimBottom = lnMsX.orderPoints(arPtDimBottom);
  //Define dimline
  DimLine dimLnBottom(ptMinY - vy * dDimBottom, vx, vy);
  Dim dimBottom(dimLnBottom, arPtDimBottom, "<>", "<>", _kDimDelta);
  dimBottom.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimBottom);
  //Draw name of dimline
  Point3d ptNameBottom = ptMinX - vy * dDimBottom - vx * dTextOff;
  ptNameBottom.transformBy(csPreTransformation);
  dp.draw(T("Total length"), ptNameBottom, vxps, vyps, -1, 0);

  //Increase distance for next dimline.
  dDimBottom = dDimBottom + dBetweenDim;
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







#End
