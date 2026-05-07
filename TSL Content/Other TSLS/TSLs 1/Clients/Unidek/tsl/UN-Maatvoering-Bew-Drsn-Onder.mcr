#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
18.08.2009  -  version 1.1















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Adds information to a production drawing for the section
/// </summary>

/// <insert>
/// Select a viewport
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.01" date="18.08.2009"></version>

/// <history>
/// AS - 0.01 - 03.08.2004 - Pilot version
/// AS - 0.02 - 20.10.2004 - Add horizontal saw dimensioning
/// AS - 0.03 - 21.10.2004 - Make tsl indepent of orientation of the element in the viewport
/// AS - 0.04 - 03.02.2005 - Add filtering for visualization and dimensioning
/// AS - 0.05 - 07.04.2005 - Add dimensioning for default mill
/// AS - 0.06 - 03.05.2005 - Add dimensioning for mill AS
/// AS - 1.00 - 30.06.2008 - Update for MultiElements
/// AS - 1.01 - 18.08.2009 - Display roofangle for each ALxx beam
/// </history>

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
  "LW1A",
  "MP1A",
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
Point3d arPtRoofAngle[0];
for(int i=0;i<arBmTmp.length();i++){
	Beam bm = arBmTmp[i];
	String sBmCode = bm.beamCode().token(0);
	if( sBmCode.left(2) == "AL" ){
		arPtRoofAngle.append(bm.ptCen());
	}
	
	if( arBmFilterVis.find(sBmCode) == -1 ){
		dp.color(bm.color());
		Body bd(bm.realBody());
		bd.transformBy(csPreTransformation);
//		dp.draw(bd);
	}
	if( arBmFilterDim.find(sBmCode) == -1 ){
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

//Calculate extreme points in vy and vx direction. Exclude zone 4 and 5.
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
															Point3d p0 = csEl.ptOrg();	p0.transformBy(csPreTransformation);	p0.vis(0);
ptMaxX = csEl.ptOrg() + vx * dMaxX + vy * dMinY;		Point3d p1 = ptMaxX;			p1.transformBy(csPreTransformation);	p1.vis(1);
ptMinX = csEl.ptOrg() + vx * dMinX + vy * dMinY;		Point3d p2 = ptMinX;			p2.transformBy(csPreTransformation);	p2.vis(2);
ptMaxY = csEl.ptOrg() + vy * dMaxY + vx * dMinX;		Point3d p3 = ptMaxY;			p3.transformBy(csPreTransformation);	p3.vis(3);
ptMinY = csEl.ptOrg() + vy * dMinY + vx * dMinX;		Point3d p4 = ptMinX;			p4.transformBy(csPreTransformation);	p4.vis(4);
//extreme points calculated

Point3d ptMinXInPs = ptMinY + vx * (dMinX - U(100)) - vy * U(50);
ptMinXInPs.transformBy(csPreTransformation);
dp.draw(T("Outer plate"), ptMinXInPs, _XW, _YW, -1, -1);
Point3d ptMinXOutPs = ptMaxY + vx * (dMinX - U(100)) + vy * U(50);
ptMinXOutPs.transformBy(csPreTransformation);
dp.draw(T("Inner plate"), ptMinXOutPs, _XW, _YW, -1, 1);

//Roofangle
double dRoofAngle = _ZW.angleTo(csEl.vecZ());
String sRoofAngle;
sRoofAngle.formatUnit(dRoofAngle, 2,0);
sRoofAngle += "°";

//Draw roofangle for each ALxx beam
for( int i=0;i<arPtRoofAngle.length();i++ ){
	Point3d ptRoofAngle = arPtRoofAngle[i];
	ptRoofAngle += vy * vy.dotProduct(ptMaxY + vy * U(50) - ptRoofAngle);
	ptRoofAngle.transformBy(csPreTransformation);
	
	dp.draw(sRoofAngle, ptRoofAngle, _XW, _YW, 0, 1);
}

//Lines to order points
Line lnMsY(ptMinY, vy);

//array's with dimpoints/objects.
//mill
Point3d arPtMill[0];
//mill SC
Point3d arPtMillSC[0];
//mill NK
Point3d arPtMillNK[0];
//mill MP
Point3d arPtMillMP[0];
//mill KS
Point3d arPtMillKS[0];
//mill AL1A
Point3d arPtMillAL1A[0];
//mill AL1B
Point3d arPtMillAL1B[0];
//mill AL1C
Point3d arPtMillAL1C[0];
//mill AL2A
Point3d arPtMillAL2A[0];
//mill AL2B
Point3d arPtMillAL2B[0];
//mill AL2C
Point3d arPtMillAL2C[0];
//mill AL3A
Point3d arPtMillAL3A[0];
//mill AL3B
Point3d arPtMillAL3B[0];
//mill AL3C
Point3d arPtMillAL3C[0];
//mill AS
Point3d arPtMillAS[0];
//horizontal saw WS
Point3d arPtHorizontalSaw[0];

for(int i=0; i<arTsl.length(); i++){
  if(arTsl[i].scriptName() == "UN-Frees"){
    arPtMill.append(arTsl[i].ptOrg());
    arPtMill.append(arTsl[i].gripPoint(0));
    arPtMill.append(arTsl[i].gripPoint(1));
  }
  else if(arTsl[i].scriptName() == "UN-Frees-SC"){
    arPtMillSC.append(arTsl[i].ptOrg());
    arPtMillSC.append(arTsl[i].gripPoint(0));
    arPtMillSC.append(arTsl[i].gripPoint(1));
  }
  else if(arTsl[i].scriptName() == "UN-Frees-NK"){
    arPtMillNK.append(arTsl[i].ptOrg());
    arPtMillNK.append(arTsl[i].gripPoint(0));
    arPtMillNK.append(arTsl[i].gripPoint(1));
  }
  else if(arTsl[i].scriptName() == "UN-Frees-MP"){
    arPtMillMP.append(arTsl[i].ptOrg());
    arPtMillMP.append(arTsl[i].gripPoint(0));
    arPtMillMP.append(arTsl[i].gripPoint(1));
  }
  else if(arTsl[i].scriptName() == "UN-Frees-KS"){
    arPtMillKS.append(arTsl[i].ptOrg());
    arPtMillKS.append(arTsl[i].gripPoint(0));
    arPtMillKS.append(arTsl[i].gripPoint(1));
  }
  else if(arTsl[i].scriptName() == "UN-Frees-AL1A"){
    arPtMillAL1A.append(arTsl[i].ptOrg());
    arPtMillAL1A.append(arTsl[i].gripPoint(0));
    arPtMillAL1A.append(arTsl[i].gripPoint(1));
  }
  else if(arTsl[i].scriptName() == "UN-Frees-AL1B"){
    arPtMillAL1B.append(arTsl[i].ptOrg());
    arPtMillAL1B.append(arTsl[i].gripPoint(0));
    arPtMillAL1B.append(arTsl[i].gripPoint(1));
  }
  else if(arTsl[i].scriptName() == "UN-Frees-AL1C"){
    arPtMillAL1C.append(arTsl[i].ptOrg());
    arPtMillAL1C.append(arTsl[i].gripPoint(0));
    arPtMillAL1C.append(arTsl[i].gripPoint(1));
  }
  else if(arTsl[i].scriptName() == "UN-Frees-AL2A"){
    arPtMillAL2A.append(arTsl[i].ptOrg());
    arPtMillAL2A.append(arTsl[i].gripPoint(0));
    arPtMillAL2A.append(arTsl[i].gripPoint(1));
  }
  else if(arTsl[i].scriptName() == "UN-Frees-AL2B"){
    arPtMillAL2B.append(arTsl[i].ptOrg());
    arPtMillAL2B.append(arTsl[i].gripPoint(0));
    arPtMillAL2B.append(arTsl[i].gripPoint(1));
  }
  else if(arTsl[i].scriptName() == "UN-Frees-AL2C"){
    arPtMillAL2C.append(arTsl[i].ptOrg());
    arPtMillAL2C.append(arTsl[i].gripPoint(0));
    arPtMillAL2C.append(arTsl[i].gripPoint(1));
  }
  else if(arTsl[i].scriptName() == "UN-Frees-AL3A"){
    arPtMillAL3A.append(arTsl[i].ptOrg());
    arPtMillAL3A.append(arTsl[i].gripPoint(0));
    arPtMillAL3A.append(arTsl[i].gripPoint(1));
  }
  else if(arTsl[i].scriptName() == "UN-Frees-AL3B"){
    arPtMillAL3B.append(arTsl[i].ptOrg());
    arPtMillAL3B.append(arTsl[i].gripPoint(0));
    arPtMillAL3B.append(arTsl[i].gripPoint(1));
  }
  else if(arTsl[i].scriptName() == "UN-Frees-AL3C"){
    arPtMillAL3C.append(arTsl[i].ptOrg());
    arPtMillAL3C.append(arTsl[i].gripPoint(0));
    arPtMillAL3C.append(arTsl[i].gripPoint(1));
  }
  else if(arTsl[i].scriptName() == "UN-Frees-AS"){
    arPtMillAS.append(arTsl[i].ptOrg());
    arPtMillAS.append(arTsl[i].gripPoint(0));
    arPtMillAS.append(arTsl[i].gripPoint(1));
  }
  else if(arTsl[i].scriptName() == "UN-PbaZaagHorizontaal"){
    arPtHorizontalSaw.append(arTsl[i].ptOrg());
    arPtHorizontalSaw.append(arTsl[i].gripPoint(0));
    arPtHorizontalSaw.append(arTsl[i].gripPoint(1));
  }
  else{
  }
}

//Distance to element.
double dDimTop = dDimOff;

//Dim element
if( TRUE ){//Always drawn
  //Dim on right
  Point3d arPtDimTop[0];
  //Add extreme points
  arPtDimTop.append(ptMaxY);
  arPtDimTop.append(ptMinY);

  //Order points
  arPtDimTop = lnMsY.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxX + vx * dDimTop, vy, -vx);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = ptMaxX + vx * dDimTop + vy * (dTextOff + dMaxY);
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Total length"), ptNameTop, vyps, -vxps, 1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;

}

//Dim mill.
if( arPtMill.length() > 0 ){
  //Dim on top
  Point3d arPtDimTop[0];
  //Add extreme points
  arPtDimTop.append(ptMaxY);

  arPtDimTop.append(arPtMill);
  
  //Order points
  arPtDimTop = lnMsY.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxX + vx * dDimTop, vy, -vx);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = ptMaxX + vx * dDimTop + vy * (dTextOff + dMaxY);
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Mill"), ptNameTop, vyps, -vxps, 1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}

//Dim mill SC.
if( arPtMillSC.length() > 0 ){
  //Dim on top
  Point3d arPtDimTop[0];
  //Add extreme points
  arPtDimTop.append(ptMaxY);

  arPtDimTop.append(arPtMillSC);
  
  //Order points
  arPtDimTop = lnMsY.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxX + vx * dDimTop, vy, -vx);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = ptMaxX + vx * dDimTop + vy * (dTextOff + dMaxY);
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Mill SC"), ptNameTop, vyps, -vxps, 1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}

//Dim mill NK.
if( arPtMillNK.length() > 0 ){
  //Dim on top
  Point3d arPtDimTop[0];
  //Add extreme points
  arPtDimTop.append(ptMaxY);

  arPtDimTop.append(arPtMillNK);
  
  //Order points
  arPtDimTop = lnMsY.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxX + vx * dDimTop, vy, -vx);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = ptMaxX + vx * dDimTop + vy * (dTextOff + dMaxY);
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Mill NK"), ptNameTop, vyps, -vxps, 1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}

//Dim mill MP.
if( arPtMillMP.length() > 0 ){
  //Dim on top
  Point3d arPtDimTop[0];
  //Add extreme points
  arPtDimTop.append(ptMaxY);

  arPtDimTop.append(arPtMillMP);
  
  //Order points
  arPtDimTop = lnMsY.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxX + vx * dDimTop, vy, -vx);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = ptMaxX + vx * dDimTop + vy * (dTextOff + dMaxY);
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Mill MP"), ptNameTop, vyps, -vxps, 1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}

//Dim mill KS.
if( arPtMillKS.length() > 0 ){
  //Dim on top
  Point3d arPtDimTop[0];
  //Add extreme points
  arPtDimTop.append(ptMaxY);

  arPtDimTop.append(arPtMillKS);
  
  //Order points
  arPtDimTop = lnMsY.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxX + vx * dDimTop, vy, -vx);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = ptMaxX + vx * dDimTop + vy * (dTextOff + dMaxY);
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Mill KS"), ptNameTop, vyps, -vxps, 1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}

//Dim mill AL1A.
if( arPtMillAL1A.length() > 0 ){
  //Dim on top
  Point3d arPtDimTop[0];
  //Add extreme points
  arPtDimTop.append(ptMaxY);

  arPtDimTop.append(arPtMillAL1A);
  
  //Order points
  arPtDimTop = lnMsY.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxX + vx * dDimTop, vy, -vx);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = ptMaxX + vx * dDimTop + vy * (dTextOff + dMaxY);
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Mill AL1A"), ptNameTop, vyps, -vxps, 1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}
//Dim mill AL1B.
if( arPtMillAL1B.length() > 0 ){
  //Dim on top
  Point3d arPtDimTop[0];
  //Add extreme points
  arPtDimTop.append(ptMaxY);

  arPtDimTop.append(arPtMillAL1B);
  
  //Order points
  arPtDimTop = lnMsY.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxX + vx * dDimTop, vy, -vx);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = ptMaxX + vx * dDimTop + vy * (dTextOff + dMaxY);
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Mill AL1B"), ptNameTop, vyps, -vxps, 1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}
//Dim mill AL1C.
if( arPtMillAL1C.length() > 0 ){
  //Dim on top
  Point3d arPtDimTop[0];
  //Add extreme points
  arPtDimTop.append(ptMaxY);

  arPtDimTop.append(arPtMillAL1C);
  
  //Order points
  arPtDimTop = lnMsY.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxX + vx * dDimTop, vy, -vx);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = ptMaxX + vx * dDimTop + vy * (dTextOff + dMaxY);
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Mill AL1C"), ptNameTop, vyps, -vxps, 1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}
//Dim mill AL2A.
if( arPtMillAL2A.length() > 0 ){
  //Dim on top
  Point3d arPtDimTop[0];
  //Add extreme points
  arPtDimTop.append(ptMaxY);

  arPtDimTop.append(arPtMillAL2A);
  
  //Order points
  arPtDimTop = lnMsY.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxX + vx * dDimTop, vy, -vx);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = ptMaxX + vx * dDimTop + vy * (dTextOff + dMaxY);
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Mill AL2A"), ptNameTop, vyps, -vxps, 1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}
//Dim mill AL2B.
if( arPtMillAL2B.length() > 0 ){
  //Dim on top
  Point3d arPtDimTop[0];
  //Add extreme points
  arPtDimTop.append(ptMaxY);

  arPtDimTop.append(arPtMillAL2B);
  
  //Order points
  arPtDimTop = lnMsY.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxX + vx * dDimTop, vy, -vx);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = ptMaxX + vx * dDimTop + vy * (dTextOff + dMaxY);
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Mill AL2B"), ptNameTop, vyps, -vxps, 1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}
//Dim mill AL2C.
if( arPtMillAL2C.length() > 0 ){
  //Dim on top
  Point3d arPtDimTop[0];
  //Add extreme points
  arPtDimTop.append(ptMaxY);

  arPtDimTop.append(arPtMillAL2C);
  
  //Order points
  arPtDimTop = lnMsY.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxX + vx * dDimTop, vy, -vx);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = ptMaxX + vx * dDimTop + vy * (dTextOff + dMaxY);
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Mill AL2C"), ptNameTop, vyps, -vxps, 1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}
//Dim mill AL3A.
if( arPtMillAL3A.length() > 0 ){
  //Dim on top
  Point3d arPtDimTop[0];
  //Add extreme points
  arPtDimTop.append(ptMaxY);

  arPtDimTop.append(arPtMillAL3A);
  
  //Order points
  arPtDimTop = lnMsY.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxX + vx * dDimTop, vy, -vx);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = ptMaxX + vx * dDimTop + vy * (dTextOff + dMaxY);
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Mill AL3A"), ptNameTop, vyps, -vxps, 1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}
//Dim mill AL3B.
if( arPtMillAL3B.length() > 0 ){
  //Dim on top
  Point3d arPtDimTop[0];
  //Add extreme points
  arPtDimTop.append(ptMaxY);

  arPtDimTop.append(arPtMillAL3B);
  
  //Order points
  arPtDimTop = lnMsY.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxX + vx * dDimTop, vy, -vx);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = ptMaxX + vx * dDimTop + vy * (dTextOff + dMaxY);
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Mill AL3B"), ptNameTop, vyps, -vxps, 1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}
//Dim mill AL3C.
if( arPtMillAL3C.length() > 0 ){
  //Dim on top
  Point3d arPtDimTop[0];
  //Add extreme points
  arPtDimTop.append(ptMaxY);

  arPtDimTop.append(arPtMillAL3C);
  
  //Order points
  arPtDimTop = lnMsY.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxX + vx * dDimTop, vy, -vx);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = ptMaxX + vx * dDimTop + vy * (dTextOff + dMaxY);
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Mill AL3C"), ptNameTop, vyps, -vxps, 1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}

//Dim mill AS.
if( arPtMillAS.length() > 0 ){
  //Dim on top
  Point3d arPtDimTop[0];
  //Add extreme points
  arPtDimTop.append(ptMaxY);

  arPtDimTop.append(arPtMillAS);
  
  //Order points
  arPtDimTop = lnMsY.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxX + vx * dDimTop, vy, -vx);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = ptMaxX + vx * dDimTop + vy * (dTextOff + dMaxY);
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Mill AS"), ptNameTop, vyps, -vxps, 1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}

//Dim horizontal saw.
if( arPtHorizontalSaw.length() > 0 ){
  //Dim on top
  Point3d arPtDimTop[0];
  //Add extreme points
  arPtDimTop.append(ptMaxY);

  arPtDimTop.append(arPtHorizontalSaw);
  
  //Order points
  arPtDimTop = lnMsY.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxX + vx * dDimTop, vy, -vx);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = ptMaxX + vx * dDimTop + vy * (dTextOff + dMaxY);
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Horizontal saw"), ptNameTop, vyps, -vxps, 1, 0);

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













#End
