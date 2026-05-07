#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
02.03.2009  -  version 1.05



















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Dimensions an element seen from the back. All measurements to for the adjustments which are needed are placed. 
/// Its also possible to dimension multi-elements with this tsl.
/// </summary>

/// <insert>
/// Select a viewport
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.03" date="17.08.2009"></version>

/// <history>
/// AS - 0.01 - 03.08.2004 - Pilot version
/// AS - 0.02 - 27.10.2004 - Update inner sheet dimensioning
/// AS - 0.03 - 04.11.2004 - Update inner sheet dimensioning
/// AS - 0.04 - 09.11.2004 - Add AL drill dimensioning
/// AS - 0.05 - 03.02.2005 - Add filtering for visualization and dimensioning
/// AS - 0.06 - 03.02.2005 - Add dimensioning for isolation.
/// AS - 0.07 - 07.04.2009 - Add dimensioning for default mill
/// AS - 0.08 - 03.05.2005 - Add dimensioning for mill AS
/// AS - 0.09 - 19.05.2005 - Update beamcode filter
/// AS - 0.10 - 14.11.2005 - Add Centroid point
/// AS - 1.00 - 30.06.2008 - Update for MultiElements
/// AS - 1.01 - 14.08.2009 - Turn off centroid point
///							Turn off dimension line for insulation
///							Always dimension outside of outer sheeting
/// AS - 1.02 - 14.08.2009 - Combine dimline of rafers and beamcode
///							Set a maximum for the dimension of beams "624 + rest"
/// AS - 1.03 - 17.08.2009 - Add opening dimension
/// AS - 1.04 - 04.02.2010 - Filter points on opening dimensioning
/// AS - 1.05 - 02.03.2010 - Use sh.profShape instead of extractContactFaceInPlane
/// </history>

Unit(1,"mm"); // script uses mm
double dEps = U(0.05);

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
  "KLOS",
  "RH2A"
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
  "KS1A",
  "KS1B",
  "KL1A",
  "LW1A",
  "MP1A",
  "NK1A",
  "OR1A",
  "SC1A",
  "WS1A",
  "ZL1A",
  "MP1B",
  "MP2A",
  "MP3A",
  "KLOS",
  "RH2A"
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
  -4
};

//Used to set the distance to the element.
PropDouble dDimOff(0,U(300),T("Distance dimension line to element"));
PropDouble dBetweenDim(1,U(200),T("Distance between dimlines"));
PropDouble dTextOff(2,U(100),T("Distance text"));

//Used to set the dimensioning layout.
PropString sDimLayout(0,_DimStyles,"Dimension layout");

//Flag for dimension lines <TRUE/FLASE>
int bShowCentroid = FALSE;
int bDimInsulation = FALSE;

//Size of EPS
double dSizeEPS = U(624);
String sSizeEPS = "624";


//Insert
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
if (!vp.element().bIsValid())return;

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

//Vectors in paper space
Vector3d vxps = _XW;//vx; vxps.transformBy(csPreTransformation);
Vector3d vyps = _YW;//vy; vyps.transformBy(csPreTransformation);
Vector3d vzps = _ZW;//vz; vzps.transformBy(csPreTransformation);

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

//Lines to order points
Line lnMsX(csEl.ptOrg(), -vx);
Line lnMsY(csEl.ptOrg(), vy);

//array's with dimpoints/objects.
//inner plate
Point3d arPtShIn[0];
//outer plate
Point3d arPtShOut[0];
//opening
Point3d arPtOpening[0];
//insulation
Point3d arPtShInsulation[0];
//zone zero
Beam arBmToDim[0];
Point3d arPtZnZero[0];
Beam arBmToDimHor[0];
Point3d arPtZnZeroHor[0];
Beam arBmToDimVer[0];
Point3d arPtZnZeroVer[0];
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
//refernce points (NL: verklikpunten)
Point3d arPtRef[0];
//drill MP
Point3d arPtDrillMp[0];
int nMpDiamSet = FALSE;
double dMpDiam;
//drill KS
Point3d arPtDrillKs[0];
int nKsDiamSet = FALSE;
double dKsDiam;
//drill NK
Point3d arPtDrillNk[0];
int nNkDiamSet = FALSE;
double dNkDiam;
//drill AL
Point3d arPtDrillAl[0];
int nAlDiamSet = FALSE;
double dAlDiam;
//Centroid
Point3d arPtCentroid[0];

String arSBeamCodeHor[] = 
{
  "GL1A",
  "NL1A",
  "RB1A"
};
String arSBeamCodeVer[] = 
{
  "RH1A",
  "SL1A"
};
for(int i=0; i<arBm.length(); i++){
  Beam bm = arBm[i];
  if( arSBeamCodeHor.find(bm.name("beamcode").token(0)) != -1 ){
    arBmToDimHor.append(bm);
  }
  else if( arSBeamCodeVer.find(bm.name("beamcode").token(0)) != -1 ){
    arBmToDimVer.append(bm);
  }
  else{
    arBmToDim.append(bm);
  }
}

Point3d arPtExcl[0];
Point3d arPtIncl[0];
for(int i=0; i<arTsl.length(); i++){
  if(arTsl[i].scriptName() == "UN-Frees"){
    if( (el.vecZ().dotProduct(csEl.ptOrg() - arTsl[i].ptOrg()) - el.zone(0).dH()) > dEps ){
      arPtMill.append(arTsl[i].gripPoint(1));

      arPtExcl.append(arTsl[i].gripPoint(1));
    }
    else{
      arPtMill.append(arTsl[i].gripPoint(0));

      arPtIncl.append(arTsl[i].gripPoint(0));
    }
  }
  else if(arTsl[i].scriptName() == "UN-Frees-SC"){
    if( (el.vecZ().dotProduct(csEl.ptOrg() - arTsl[i].ptOrg()) - el.zone(0).dH()) > dEps ){
      Point3d pt = arTsl[i].gripPoint(1);
      if( el.vecX().dotProduct(pt - ptMaxX) > 0 ){
        pt = pt + el.vecX() *  el.vecX().dotProduct(ptMaxX - pt);
      }
      arPtMillSC.append(pt);

      arPtExcl.append(arTsl[i].gripPoint(1));
    }
    else{
      arPtMillSC.append(arTsl[i].gripPoint(0));
      Point3d pt = arTsl[i].gripPoint(0);
      if( el.vecX().dotProduct(pt - ptMaxX) > 0 ){
        pt = pt + el.vecX() *  el.vecX().dotProduct(ptMaxX - pt);
      }
      arPtMillSC.append(pt);

      arPtIncl.append(arTsl[i].gripPoint(0));
    }

    //arPtExcl.append(arPtMillSC);
  }
  else if(arTsl[i].scriptName() == "UN-Frees-NK"){
    arPtMillNK.append(arTsl[i].ptOrg());
    arPtMillNK.append(arTsl[i].gripPoint(0));
    arPtMillNK.append(arTsl[i].gripPoint(1));

    //arPtExcl.append(arPtMillNK);
  }
  else if(arTsl[i].scriptName() == "UN-Frees-MP"){
    arPtMillMP.append(arTsl[i].ptOrg());
    arPtMillMP.append(arTsl[i].gripPoint(0));
    arPtMillMP.append(arTsl[i].gripPoint(1));

    arPtExcl.append(arPtMillMP);
  }
  else if(arTsl[i].scriptName() == "UN-Frees-KS"){
    arPtMillKS.append(arTsl[i].ptOrg());
    arPtMillKS.append(arTsl[i].gripPoint(0));
    arPtMillKS.append(arTsl[i].gripPoint(1));
    
    Plane pn(arTsl[i].gripPoint(1), Vector3d(arTsl[i].ptOrg() - arTsl[i].gripPoint(1)));
    Line ln(arTsl[i].ptOrg(), vy);
    arPtMillKS.append(ln.intersect(pn,0));

    
    arPtExcl.append(arPtMillKS);
  }
  else if(arTsl[i].scriptName() == "UN-Frees-AL1A"){
    arPtMillAL1A.append(arTsl[i].ptOrg());
    arPtMillAL1A.append(arTsl[i].gripPoint(0));
    arPtMillAL1A.append(arTsl[i].gripPoint(1));

    arPtExcl.append(arPtMillAL1A);
  }
  else if(arTsl[i].scriptName() == "UN-Frees-AL1B"){
    arPtMillAL1B.append(arTsl[i].ptOrg());
    arPtMillAL1B.append(arTsl[i].gripPoint(0));
    arPtMillAL1B.append(arTsl[i].gripPoint(1));

    arPtExcl.append(arPtMillAL1B);
  }
  else if(arTsl[i].scriptName() == "UN-Frees-AL1C"){
    arPtMillAL1C.append(arTsl[i].ptOrg());
    arPtMillAL1C.append(arTsl[i].gripPoint(0));
    arPtMillAL1C.append(arTsl[i].gripPoint(1));

    arPtExcl.append(arPtMillAL1C);
  }
  else if(arTsl[i].scriptName() == "UN-Frees-AL2A"){
    arPtMillAL2A.append(arTsl[i].ptOrg());
    arPtMillAL2A.append(arTsl[i].gripPoint(0));
    arPtMillAL2A.append(arTsl[i].gripPoint(1));

    arPtExcl.append(arPtMillAL2A);
  }
  else if(arTsl[i].scriptName() == "UN-Frees-AL2B"){
    arPtMillAL2B.append(arTsl[i].ptOrg());
    arPtMillAL2B.append(arTsl[i].gripPoint(0));
    arPtMillAL2B.append(arTsl[i].gripPoint(1));

    arPtExcl.append(arPtMillAL2B);
  }
  else if(arTsl[i].scriptName() == "UN-Frees-AL2C"){
    arPtMillAL2C.append(arTsl[i].ptOrg());
    arPtMillAL2C.append(arTsl[i].gripPoint(0));
    arPtMillAL2C.append(arTsl[i].gripPoint(1));

    arPtExcl.append(arPtMillAL2C);
  }
  else if(arTsl[i].scriptName() == "UN-Frees-AL3A"){
    arPtMillAL3A.append(arTsl[i].ptOrg());
    arPtMillAL3A.append(arTsl[i].gripPoint(0));
    arPtMillAL3A.append(arTsl[i].gripPoint(1));

    arPtExcl.append(arPtMillAL3A);
  }
  else if(arTsl[i].scriptName() == "UN-Frees-AL3B"){
    arPtMillAL3B.append(arTsl[i].ptOrg());
    arPtMillAL3B.append(arTsl[i].gripPoint(0));
    arPtMillAL3B.append(arTsl[i].gripPoint(1));

    arPtExcl.append(arPtMillAL3B);
  }
  else if(arTsl[i].scriptName() == "UN-Frees-AL3C"){
    arPtMillAL3C.append(arTsl[i].ptOrg());
    arPtMillAL3C.append(arTsl[i].gripPoint(0));
    arPtMillAL3C.append(arTsl[i].gripPoint(1));

    arPtExcl.append(arPtMillAL3C);
  }
  else if(arTsl[i].scriptName() == "UN-Frees-AS"){
    Point3d arPtTmp[0];
    arPtTmp.append(arTsl[i].ptOrg());
    arPtTmp.append(arTsl[i].gripPoint(0));
    arPtTmp.append(arTsl[i].gripPoint(1));

    for(int j=0;j<arPtTmp.length();j++){
      Point3d pt = arPtTmp[j];
      if( el.vecY().dotProduct(pt - ptMinX) > 0 ){
        arPtMillAS.append(pt);
      }
    }

    arPtExcl.append(arPtMillAS);
  }
  else if(arTsl[i].scriptName() == "UN-Verklikpunt"){
    arPtRef.append(arTsl[i].ptOrg());
    int p = 0;
    while( Vector3d(arTsl[i].gripPoint(p) - _PtW).length() > 0 ){
      arPtRef.append(arTsl[i].gripPoint(p));
      p++;
    }
  }
  else if(arTsl[i].scriptName() == "UN-Boring-MP"){
    arPtDrillMp.append(arTsl[i].ptOrg());
    if( !nMpDiamSet ){
      dMpDiam = arTsl[i].propDouble(0);
      nMpDiamSet = TRUE;
    }
    arPtExcl.append(arPtDrillMp);
  }
  else if(arTsl[i].scriptName() == "UN-Boring-KS"){
    arPtDrillKs.append(arTsl[i].ptOrg());
    if( !nKsDiamSet ){
      dKsDiam = arTsl[i].propDouble(0);
      nKsDiamSet = TRUE;
    }
    arPtExcl.append(arPtDrillKs);
  }
  else if(arTsl[i].scriptName() == "UN-Boring-NK"){
    arPtDrillNk.append(arTsl[i].ptOrg());
    if( !nKsDiamSet ){
      dNkDiam = arTsl[i].propDouble(0);
      nNkDiamSet = TRUE;
    }
    arPtExcl.append(arPtDrillNk);
  }
  else if(arTsl[i].scriptName() == "UN-Boring-AL"){
    arPtDrillAl.append(arTsl[i].ptOrg());
    if( !nAlDiamSet ){
      dAlDiam = arTsl[i].propDouble(0);
      nAlDiamSet = TRUE;
    }
    arPtExcl.append(arPtDrillAl);
  }
  else{
  }
}

Body bdShInside;
Plane pnInside(csEl.ptOrg() - csEl.vecZ() * U(500), -csEl.vecZ());
PlaneProfile ppInside(csEl);
Plane pnOutside(csEl.ptOrg() + csEl.vecZ() * U(500), csEl.vecZ());
PlaneProfile ppOutside(csEl);
for(int i=0; i<arSh.length(); i++){
	Body bdSh = arSh[i].realBody();
	if( arSh[i].myZoneIndex() == -1 ){// Zone -1
		PlaneProfile pProfSh = bdSh.extractContactFaceInPlane(pnInside, U(1000));
		ppInside.unionWith(pProfSh);
		
		bdShInside.addPart(arSh[i].envelopeBody());
	}
	else if( arSh[i].myZoneIndex() == 1 ){// Zone 1
		PlaneProfile pProfSh = arSh[i].profShape();//bdSh.extractContactFaceInPlane(pnOutside, U(1000));
		pProfSh.vis();
		ppOutside.unionWith(pProfSh);
	}
}
for(int i=0; i<arSh.length(); i++){
	if( arSh[i].myZoneIndex() == -1 ){// Zone -1
		//Centroid point
		if( bShowCentroid ){
			dp.color(7);
			double dHCentroid = U(10);
			Point3d ptCentroid = bdShInside.ptCen();
			arPtCentroid.append(ptCentroid);
			Point3d ptCentroidPS = ptCentroid;
			ptCentroidPS.transformBy(csPreTransformation);
			PLine plCentroid1(vzps);
			plCentroid1.addVertex(ptCentroidPS + vxps * 0.5 * dHCentroid);
			plCentroid1.addVertex(ptCentroidPS - vxps * 0.5 * dHCentroid);
			dp.draw( plCentroid1 );
			PLine plCentroid2(vzps);
			plCentroid2.addVertex(ptCentroidPS + vyps * 0.5 * dHCentroid);
			plCentroid2.addVertex(ptCentroidPS - vyps * 0.5 * dHCentroid);
			dp.draw( plCentroid2 );
			PLine plCentroid3(vzps);
			plCentroid3.addVertex(ptCentroidPS);ptCentroidPS.vis();
			plCentroid3.addVertex(ptCentroidPS + vyps * 0.25 * dHCentroid);
			plCentroid3.addVertex(ptCentroidPS + vxps * 0.25 * dHCentroid, 0.25 * dHCentroid, _kCWise);
			plCentroid3.close();
			dp.draw(plCentroid3);
			PLine plCentroid4(vzps);
			plCentroid4.addVertex(ptCentroidPS);ptCentroidPS.vis();
			plCentroid4.addVertex(ptCentroidPS - vyps * 0.25 * dHCentroid);
			plCentroid4.addVertex(ptCentroidPS - vxps * 0.25 * dHCentroid, 0.25 * dHCentroid, _kCWise);
			plCentroid4.close();
			dp.draw(plCentroid4);
			PLine plCentroid5(vzps);
			plCentroid5.addVertex(ptCentroidPS);ptCentroidPS.vis();
			plCentroid5.addVertex(ptCentroidPS - vxps * 0.25 * dHCentroid);
			plCentroid5.addVertex(ptCentroidPS + vyps * 0.25 * dHCentroid, 0.25 * dHCentroid, _kCWise);
			plCentroid5.close();
			PlaneProfile ppCentroid5(plCentroid5);
			dp.draw(ppCentroid5, _kDrawFilled);
			PLine plCentroid6(vzps);
			plCentroid6.addVertex(ptCentroidPS);ptCentroidPS.vis();
			plCentroid6.addVertex(ptCentroidPS + vxps * 0.25 * dHCentroid);
			plCentroid6.addVertex(ptCentroidPS - vyps * 0.25 * dHCentroid, 0.25 * dHCentroid, _kCWise);
			plCentroid6.close();
			PlaneProfile ppCentroid6(plCentroid6);
			dp.draw(ppCentroid6, _kDrawFilled);
		}

		PLine arPlPlaneProf[] = ppInside.allRings();
		int nPlIsOpening[] = ppInside.ringIsOpening();
		Point3d pts[0];
		for(int j=0;j<arPlPlaneProf.length();j++){
			Point3d arPtPLine[] = arPlPlaneProf[j].vertexPoints(FALSE);
			if(nPlIsOpening[j])
				continue;
			
			//Add points of this ring
			pts.append(arPtPLine);
		}
		
		//Filter points close to the points to exclude
		for(int j=0;j<pts.length();j++){
			int nNotDimmed = TRUE;
			for(int k=0;k<arPtExcl.length();k++){
				if( abs(el.vecY().dotProduct(pts[j] - arPtExcl[k])) < U(10) ){
					nNotDimmed = FALSE;
				}
			}
			if( nNotDimmed ){
				arPtShIn.append(pts[j]);
			}
			for(int k=0;k<arPtIncl.length();k++){
				arPtShIn.append(arPtIncl[k]);
			}
		}
	}
	else if( arSh[i].myZoneIndex() == 1 ){// Zone 1
		PLine arPlPlaneProf[] = ppOutside.allRings();
		ppOutside.vis(3);
		
		int nPlIsOpening[] = ppOutside.ringIsOpening();
		for(int j=0;j<arPlPlaneProf.length();j++){
			arPlPlaneProf[j].vis(j);
			if(nPlIsOpening[j])
				continue;
			//Add points of this ring
			arPtShOut.append(arPlPlaneProf[j].vertexPoints(FALSE));
		}
	}
	else if( arSh[i].myZoneIndex() == -5 ){// Zone -5
		PLine pLine(arSh[i].plEnvelope());
		arPtShInsulation.append(pLine.vertexPoints(FALSE));
	}
}

//Opening
ppInside.shrink(-U(5));
ppInside.shrink(U(5));
PLine arPlInside[] = ppInside.allRings();
int arBInsideRingIsOpening[] = ppInside.ringIsOpening();
for( int i=0;i<arPlInside.length();i++ ){
	PLine plInside =  arPlInside[i];
PLine p = plInside;
p.transformBy(ms2ps);
p.vis(1);
	int bIsOpening = arBInsideRingIsOpening[i];
	if( !bIsOpening )
		continue;

	Point3d arPtThisOpening[0];
	Point3d arPtTmp[] = plInside.vertexPoints(FALSE);
	arPtTmp.append(arPtTmp[1]);
	Point3d ptPrev = arPtTmp[0];
	for( int j=1;j<(arPtTmp.length() - 1);j++ ){
		Point3d ptThis = arPtTmp[j];
		Point3d ptNext = arPtTmp[j+1];
		
		Vector3d vTo(ptThis - ptPrev);
		Vector3d vFrom(ptNext - ptThis);
		if( vTo.length() < U(5) || vFrom.length() < U(5) )
			continue;
		vTo.normalize();
		vFrom.normalize();
//Point3d p = ptThis;
//p.transformBy(ms2ps);
//p.vis(4);
//Vector3d v1 = vTo;
//v1.transformBy(ms2ps);
//v1.vis(p,3);
//Vector3d v2 = vFrom;
//v2.transformBy(ms2ps);
//v2.vis(p,5);
//double d = abs(vTo.crossProduct(vFrom).length());	
		if( abs(vTo.crossProduct(vFrom).length()) > dEps ){

			arPtThisOpening.append(ptThis);
			ptPrev = ptThis;
		}
	}

	//Filter points close to the points to exclude
	for(int j=0;j<arPtThisOpening.length();j++){
Point3d pt = arPtThisOpening[j];
pt.transformBy(ms2ps);
pt.vis(j);
		int nNotDimmed = TRUE;
		for(int k=0;k<arPtExcl.length();k++){
			if( abs(el.vecY().dotProduct(arPtThisOpening[j] - arPtExcl[k])) < U(10) ){
				nNotDimmed = FALSE;
			}
		}
		if( nNotDimmed ){
			arPtOpening.append(arPtThisOpening[j]);
		}
	}
}

ppOutside.shrink(-U(5));
ppOutside.shrink(U(5));
PLine arPlOutside[] = ppOutside.allRings();
int arBOutsideRingIsOpening[] = ppOutside.ringIsOpening();
for( int i=0;i<arPlOutside.length();i++ ){
	int bIsOpening = arBOutsideRingIsOpening[i];
	if( !bIsOpening )
		continue;
	
	Point3d arPtThisOpening[] = arPlOutside[i].vertexPoints(TRUE);
	//Filter points close to the points to exclude
	for(int j=0;j<arPtThisOpening.length();j++){
		int nNotDimmed = TRUE;
		for(int k=0;k<arPtExcl.length();k++){
			if( abs(el.vecY().dotProduct(arPtThisOpening[j] - arPtExcl[k])) < U(10) ){
				nNotDimmed = FALSE;
			}
		}
		if( nNotDimmed ){
			arPtOpening.append(arPtThisOpening[j]);
		}
	}
}

//Distance to element in minus x direction of element. 
double dDimLeft = dDimOff;
//Distance to element in y direction of element. 
double dDimTop = dDimOff;

//Dim zone -1.
if( arPtShIn.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtShIn);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptNameLeft = dimLnLeft.ptOrg() - vy * dTextOff;
  ptNameLeft.transformBy(csPreTransformation);
  dp.draw(T("Inner plate"), ptNameLeft, vxps, vyps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;


  //Dim on top
  Point3d arPtDimTop[0];
  arPtDimTop.append(arPtShIn);
  //Add extreme points
  arPtDimTop.append(ptMaxX);
  arPtDimTop.append(ptMinX);

  //Order points
  arPtDimTop = lnMsX.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxY + vy * dDimTop, vx, -vy);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = dimLnTop.ptOrg() - vx * dTextOff;
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Inner plate"), ptNameTop, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}

//Dim zone 1
if( arPtShOut.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtShOut);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptName = dimLnLeft.ptOrg() - vy * dTextOff;
  ptName.transformBy(csPreTransformation);
  dp.draw(T("Outer plate"), ptName, vxps, vyps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;

  
  //Dim on top
  Point3d arPtDimTop[0];
  arPtDimTop.append(arPtShOut);
  //Add extreme points
  arPtDimTop.append(ptMaxX);
  arPtDimTop.append(ptMinX);

  //Order points
  arPtDimTop = lnMsX.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxY + vy * dDimTop, vx, -vy);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = dimLnTop.ptOrg() - vx * dTextOff;
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Outer plate"), ptNameTop, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}

//Dim insulation
if( arPtShInsulation.length() > 0 && bDimInsulation){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtShInsulation);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptName = dimLnLeft.ptOrg() - vy * dTextOff;
  ptName.transformBy(csPreTransformation);
  dp.draw(T("Insulation"), ptName, vxps, vyps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;

  
  //Dim on top
  Point3d arPtDimTop[0];
  arPtDimTop.append(arPtShInsulation);
  //Add extreme points
  arPtDimTop.append(ptMaxX);
  arPtDimTop.append(ptMinX);

  //Order points
  arPtDimTop = lnMsX.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxY + vy * dDimTop, vx, -vy);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = dimLnTop.ptOrg() - vx * dTextOff;
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Insulation"), ptNameTop, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}

//Dim element
if( TRUE ){//Always drawn
  Point3d arPtDimLeft[0];
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptName = dimLnLeft.ptOrg() - vy * dTextOff;
  ptName.transformBy(csPreTransformation);
  dp.draw(T("Total length"), ptName, vxps, vyps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;

  
  //Dim on top
  Point3d arPtDimTop[0];
  //Add extreme points
  arPtDimTop.append(ptMaxX);
  arPtDimTop.append(ptMinX);

  //Order points
  arPtDimTop = lnMsX.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxY + vy * dDimTop, vx, -vy);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = dimLnTop.ptOrg() - vx * dTextOff;
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Total length"), ptNameTop, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;

}

//Dim zone 0; rafters
DimLine dimTempLeft(ptMinX, vy, vx);
Point3d arPtDimTemp[0];
arPtDimTemp.append(dimTempLeft.collectDimPoints(arBmToDim, _kLeftAndRight));
if( arPtDimTemp.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtDimTemp);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptName = dimLnLeft.ptOrg() - vy * dTextOff;
  ptName.transformBy(csPreTransformation);
  dp.draw(T("Beams"), ptName, vxps, vyps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;
}

//Dim zone 0; beams with beamcode
DimLine dimBCTempLeft(ptMinX, vy, vx);
Point3d arPtBCDimTemp[0];
arPtBCDimTemp.append(dimBCTempLeft.collectDimPoints(arBmToDimHor, _kLeftAndRight));
if( arPtBCDimTemp.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtBCDimTemp);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptName = dimLnLeft.ptOrg() - vy * dTextOff;
  ptName.transformBy(csPreTransformation);
  dp.draw(T("Beamcode"), ptName, vxps, vyps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;
}

//Beams: Rafers & Beams with beamcode
DimLine dimTempTop(ptMaxY, vx, -vy);
arPtDimTemp.setLength(0);
arPtDimTemp.append(dimTempTop.collectDimPoints(arBmToDim, _kLeftAndRight));
arPtDimTemp.append(dimTempTop.collectDimPoints(arBmToDimVer, _kLeftAndRight));
if( arPtDimTemp.length() > 0 ){
	
	//Dim on top
	Point3d arPtDimTop[0];
	arPtDimTop.append(arPtDimTemp);
	//Add extreme points
	arPtDimTop.append(ptMaxX);
	arPtDimTop.append(ptMinX);

	//Order points
	arPtDimTop = lnMsX.projectPoints(arPtDimTop);
	arPtDimTop = lnMsX.orderPoints(arPtDimTop, U(0.5));
	//Define dimline
	DimLine dimLnTop(ptMaxY + vy * dDimTop, vx, -vy);
	Point3d arPtEmpty[0];
	Dim dimTop(dimLnTop, arPtEmpty, "<>", "<>", _kDimDelta);
	//Add dimpoints with text
	Point3d ptPrev = arPtDimTop[0];
	dimTop.append(ptPrev);
	for( int i=1;i<arPtDimTop.length();i++ ){
		Point3d pt = arPtDimTop[i];
		//Calculate distance to previous point
		double dDist = abs(vx.dotProduct(pt - ptPrev));
		if( dDist > dSizeEPS ){
			double dRest = dDist - dSizeEPS;
			String sRest;
			sRest.formatUnit(dRest, 2,0);
			dimTop.append(pt, sSizeEPS + " + "+sRest, "");
		}
		else{
			dimTop.append(pt);
		}
		ptPrev = pt;
	}
	
	dimTop.transformBy(csPreTransformation);
	//Draw dimline
	dp.draw(dimTop);
	//Draw name of dimline
	Point3d ptNameTop = dimLnTop.ptOrg() - vx * dTextOff;
	ptNameTop.transformBy(csPreTransformation);
	dp.draw(T("Beams"), ptNameTop, vyps, -vxps, -1, 0);

	//Increase distance for next dimline.
	dDimTop = dDimTop + dBetweenDim;
}

//Dim mill.
if( arPtMill.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtMill);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptNameLeft = dimLnLeft.ptOrg() - vy * dTextOff;
  ptNameLeft.transformBy(csPreTransformation);
  dp.draw(T("Mill"), ptNameLeft, vxps, vyps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;


  //Dim on top
  Point3d arPtDimTop[0];
  arPtDimTop.append(arPtMill);
  //Add extreme points
  arPtDimTop.append(ptMaxX);
  arPtDimTop.append(ptMinX);

  //Order points
  arPtDimTop = lnMsX.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxY + vy * dDimTop, vx, -vy);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = dimLnTop.ptOrg() - vx * dTextOff;
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Mill"), ptNameTop, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}



//Dim mill SC.
if( arPtMillSC.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtMillSC);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptNameLeft = dimLnLeft.ptOrg() - vy * dTextOff;
  ptNameLeft.transformBy(csPreTransformation);
  dp.draw(T("Mill SC"), ptNameLeft, vxps, vyps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;


  //Dim on top
  Point3d arPtDimTop[0];
  arPtDimTop.append(arPtMillSC);
  //Add extreme points
  arPtDimTop.append(ptMaxX);
  arPtDimTop.append(ptMinX);

  //Order points
  arPtDimTop = lnMsX.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxY + vy * dDimTop, vx, -vy);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = dimLnTop.ptOrg() - vx * dTextOff;
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Mill SC"), ptNameTop, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}

//Dim mill NK.
if( arPtMillNK.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtMillNK);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptNameLeft = dimLnLeft.ptOrg() - vy * dTextOff;
  ptNameLeft.transformBy(csPreTransformation);
  dp.draw(T("Mill NK"), ptNameLeft, vxps, vyps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;


  //Dim on top
  Point3d arPtDimTop[0];
  arPtDimTop.append(arPtMillNK);
  //Add extreme points
  arPtDimTop.append(ptMaxX);
  arPtDimTop.append(ptMinX);

  //Order points
  arPtDimTop = lnMsX.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxY + vy * dDimTop, vx, -vy);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = dimLnTop.ptOrg() - vx * dTextOff;
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Mill NK"), ptNameTop, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}

//Dim mill MP.
if( arPtMillMP.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtMillMP);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptNameLeft = dimLnLeft.ptOrg() - vy * dTextOff;
  ptNameLeft.transformBy(csPreTransformation);
  dp.draw(T("Mill MP"), ptNameLeft, vxps, vyps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;


  //Dim on top
  Point3d arPtDimTop[0];
  arPtDimTop.append(arPtMillMP);
  //Add extreme points
  arPtDimTop.append(ptMaxX);
  arPtDimTop.append(ptMinX);

  //Order points
  arPtDimTop = lnMsX.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxY + vy * dDimTop, vx, -vy);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = dimLnTop.ptOrg() - vx * dTextOff;
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Mill MP"), ptNameTop, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}

//Dim mill KS.
if( arPtMillKS.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtMillKS);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptNameLeft = dimLnLeft.ptOrg() - vy * dTextOff;
  ptNameLeft.transformBy(csPreTransformation);
  dp.draw(T("Mill KS"), ptNameLeft, vxps, vyps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;


  //Dim on top
  Point3d arPtDimTop[0];
  arPtDimTop.append(arPtMillKS);
  //Add extreme points
  arPtDimTop.append(ptMaxX);
  arPtDimTop.append(ptMinX);

  //Order points
  arPtDimTop = lnMsX.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxY + vy * dDimTop, vx, -vy);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = dimLnTop.ptOrg() - vx * dTextOff;
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Mill KS"), ptNameTop, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}

//Dim mill AL1A.
if( arPtMillAL1A.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtMillAL1A);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptNameLeft = dimLnLeft.ptOrg() - vy * dTextOff;
  ptNameLeft.transformBy(csPreTransformation);
  dp.draw(T("Mill AL1A"), ptNameLeft, vxps, vyps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;


  //Dim on top
  Point3d arPtDimTop[0];
  arPtDimTop.append(arPtMillAL1A);
  //Add extreme points
  arPtDimTop.append(ptMaxX);
  arPtDimTop.append(ptMinX);

  //Order points
  arPtDimTop = lnMsX.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxY + vy * dDimTop, vx, -vy);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = dimLnTop.ptOrg() - vx * dTextOff;
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Mill AL1A"), ptNameTop, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}
//Dim mill AL1B.
if( arPtMillAL1B.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtMillAL1B);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptNameLeft = dimLnLeft.ptOrg() - vy * dTextOff;
  ptNameLeft.transformBy(csPreTransformation);
  dp.draw(T("Mill AL1B"), ptNameLeft, vxps, vyps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;


  //Dim on top
  Point3d arPtDimTop[0];
  arPtDimTop.append(arPtMillAL1B);
  //Add extreme points
  arPtDimTop.append(ptMaxX);
  arPtDimTop.append(ptMinX);

  //Order points
  arPtDimTop = lnMsX.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxY + vy * dDimTop, vx, -vy);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = dimLnTop.ptOrg() - vx * dTextOff;
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Mill AL1B"), ptNameTop, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}
//Dim mill AL1C.
if( arPtMillAL1C.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtMillAL1C);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptNameLeft = dimLnLeft.ptOrg() - vy * dTextOff;
  ptNameLeft.transformBy(csPreTransformation);
  dp.draw(T("Mill AL1C"), ptNameLeft, vxps, vyps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;


  //Dim on top
  Point3d arPtDimTop[0];
  arPtDimTop.append(arPtMillAL1C);
  //Add extreme points
  arPtDimTop.append(ptMaxX);
  arPtDimTop.append(ptMinX);

  //Order points
  arPtDimTop = lnMsX.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxY + vy * dDimTop, vx, -vy);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = dimLnTop.ptOrg() - vx * dTextOff;
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Mill AL1C"), ptNameTop, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}

//Dim mill AL2A.
if( arPtMillAL2A.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtMillAL2A);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptNameLeft = dimLnLeft.ptOrg() - vy * dTextOff;
  ptNameLeft.transformBy(csPreTransformation);
  dp.draw(T("Mill AL2A"), ptNameLeft, vxps, vyps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;


  //Dim on top
  Point3d arPtDimTop[0];
  arPtDimTop.append(arPtMillAL2A);
  //Add extreme points
  arPtDimTop.append(ptMaxX);
  arPtDimTop.append(ptMinX);

  //Order points
  arPtDimTop = lnMsX.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxY + vy * dDimTop, vx, -vy);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = dimLnTop.ptOrg() - vx * dTextOff;
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Mill AL2A"), ptNameTop, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}
//Dim mill AL2B.
if( arPtMillAL2B.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtMillAL2B);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptNameLeft = dimLnLeft.ptOrg() - vy * dTextOff;
  ptNameLeft.transformBy(csPreTransformation);
  dp.draw(T("Mill AL2B"), ptNameLeft, vxps, vyps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;


  //Dim on top
  Point3d arPtDimTop[0];
  arPtDimTop.append(arPtMillAL2B);
  //Add extreme points
  arPtDimTop.append(ptMaxX);
  arPtDimTop.append(ptMinX);

  //Order points
  arPtDimTop = lnMsX.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxY + vy * dDimTop, vx, -vy);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = dimLnTop.ptOrg() - vx * dTextOff;
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Mill AL2B"), ptNameTop, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}
//Dim mill AL2C.
if( arPtMillAL2C.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtMillAL2C);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptNameLeft = dimLnLeft.ptOrg() - vy * dTextOff;
  ptNameLeft.transformBy(csPreTransformation);
  dp.draw(T("Mill AL2C"), ptNameLeft, vxps, vyps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;


  //Dim on top
  Point3d arPtDimTop[0];
  arPtDimTop.append(arPtMillAL2C);
  //Add extreme points
  arPtDimTop.append(ptMaxX);
  arPtDimTop.append(ptMinX);

  //Order points
  arPtDimTop = lnMsX.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxY + vy * dDimTop, vx, -vy);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = dimLnTop.ptOrg() - vx * dTextOff;
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Mill AL2C"), ptNameTop, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}
//Dim mill AL3A.
if( arPtMillAL3A.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtMillAL3A);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptNameLeft = dimLnLeft.ptOrg() - vy * dTextOff;
  ptNameLeft.transformBy(csPreTransformation);
  dp.draw(T("Mill AL3A"), ptNameLeft, vxps, vyps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;


  //Dim on top
  Point3d arPtDimTop[0];
  arPtDimTop.append(arPtMillAL3A);
  //Add extreme points
  arPtDimTop.append(ptMaxX);
  arPtDimTop.append(ptMinX);

  //Order points
  arPtDimTop = lnMsX.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxY + vy * dDimTop, vx, -vy);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = dimLnTop.ptOrg() - vx * dTextOff;
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Mill AL3A"), ptNameTop, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}
//Dim mill AL3B.
if( arPtMillAL3B.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtMillAL3B);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptNameLeft = dimLnLeft.ptOrg() - vy * dTextOff;
  ptNameLeft.transformBy(csPreTransformation);
  dp.draw(T("Mill AL3B"), ptNameLeft, vxps, vyps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;


  //Dim on top
  Point3d arPtDimTop[0];
  arPtDimTop.append(arPtMillAL3B);
  //Add extreme points
  arPtDimTop.append(ptMaxX);
  arPtDimTop.append(ptMinX);

  //Order points
  arPtDimTop = lnMsX.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxY + vy * dDimTop, vx, -vy);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = dimLnTop.ptOrg() - vx * dTextOff;
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Mill AL3B"), ptNameTop, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}
//Dim mill AL3C.
if( arPtMillAL3C.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtMillAL3C);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptNameLeft = dimLnLeft.ptOrg() - vy * dTextOff;
  ptNameLeft.transformBy(csPreTransformation);
  dp.draw(T("Mill AL3C"), ptNameLeft, vxps, vyps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;


  //Dim on top
  Point3d arPtDimTop[0];
  arPtDimTop.append(arPtMillAL3C);
  //Add extreme points
  arPtDimTop.append(ptMaxX);
  arPtDimTop.append(ptMinX);

  //Order points
  arPtDimTop = lnMsX.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxY + vy * dDimTop, vx, -vy);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = dimLnTop.ptOrg() - vx * dTextOff;
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Mill AL3C"), ptNameTop, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}


//Dim mill AS.
if( arPtMillAS.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtMillAS);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptNameLeft = dimLnLeft.ptOrg() - vy * dTextOff;
  ptNameLeft.transformBy(csPreTransformation);
  dp.draw(T("Mill AS"), ptNameLeft, vxps, vyps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;


  //Dim on top
  Point3d arPtDimTop[0];
  arPtDimTop.append(arPtMillAS);
  //Add extreme points
  arPtDimTop.append(ptMaxX);
  arPtDimTop.append(ptMinX);

  //Order points
  arPtDimTop = lnMsX.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxY + vy * dDimTop, vx, -vy);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = dimLnTop.ptOrg() - vx * dTextOff;
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Mill AS"), ptNameTop, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}


//Dim reference points.
if( arPtRef.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtRef);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptNameLeft = dimLnLeft.ptOrg() - vy * dTextOff;
  ptNameLeft.transformBy(csPreTransformation);
  dp.draw(T("Reference points"), ptNameLeft, vxps, vyps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;


  //Dim on top
  Point3d arPtDimTop[0];
  arPtDimTop.append(arPtRef);
  //Add extreme points
  arPtDimTop.append(ptMaxX);
  arPtDimTop.append(ptMinX);

  //Order points
  arPtDimTop = lnMsX.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxY + vy * dDimTop, vx, -vy);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = dimLnTop.ptOrg() - vx * dTextOff;
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Reference points"), ptNameTop, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}

//Dim drill MP points.
if( arPtDrillMp.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtDrillMp);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptNameLeft = dimLnLeft.ptOrg() - vy * dTextOff;
  ptNameLeft.transformBy(csPreTransformation);
  dp.draw(T("Drills MP,")+" Ø"+dMpDiam, ptNameLeft, vxps, vyps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;


  //Dim on top
  Point3d arPtDimTop[0];
  arPtDimTop.append(arPtDrillMp);
  //Add extreme points
  arPtDimTop.append(ptMaxX);
  arPtDimTop.append(ptMinX);

  //Order points
  arPtDimTop = lnMsX.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxY + vy * dDimTop, vx, -vy);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = dimLnTop.ptOrg() - vx * dTextOff;
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Drills MP,")+" Ø"+dMpDiam, ptNameTop, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}

//Dim drill KS points.
if( arPtDrillKs.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtDrillKs);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptNameLeft = dimLnLeft.ptOrg() - vy * dTextOff;
  ptNameLeft.transformBy(csPreTransformation);
  dp.draw(T("Drills KS,")+" Ø"+dKsDiam, ptNameLeft, vxps, vyps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;


  //Dim on top
  Point3d arPtDimTop[0];
  arPtDimTop.append(arPtDrillKs);
  //Add extreme points
  arPtDimTop.append(ptMaxX);
  arPtDimTop.append(ptMinX);

  //Order points
  arPtDimTop = lnMsX.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxY + vy * dDimTop, vx, -vy);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = dimLnTop.ptOrg() - vx * dTextOff;
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Drills KS,")+" Ø"+dKsDiam, ptNameTop, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}

//Dim drill NK points.
if( arPtDrillNk.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtDrillNk);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptNameLeft = dimLnLeft.ptOrg() - vy * dTextOff;
  ptNameLeft.transformBy(csPreTransformation);
  dp.draw(T("Drills NK,")+" Ø"+dKsDiam, ptNameLeft, vxps, vyps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;


  //Dim on top
  Point3d arPtDimTop[0];
  arPtDimTop.append(arPtDrillNk);
  //Add extreme points
  arPtDimTop.append(ptMaxX);
  arPtDimTop.append(ptMinX);

  //Order points
  arPtDimTop = lnMsX.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxY + vy * dDimTop, vx, -vy);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = dimLnTop.ptOrg() - vx * dTextOff;
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Drills NK,")+" Ø"+dKsDiam, ptNameTop, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}

//Dim drill AL points.
if( arPtDrillAl.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtDrillAl);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptNameLeft = dimLnLeft.ptOrg() - vy * dTextOff;
  ptNameLeft.transformBy(csPreTransformation);
  dp.draw(T("Drills AL,")+" Ø"+dKsDiam, ptNameLeft, vxps, vyps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;


  //Dim on top
  Point3d arPtDimTop[0];
  arPtDimTop.append(arPtDrillAl);
  //Add extreme points
  arPtDimTop.append(ptMaxX);
  arPtDimTop.append(ptMinX);

  //Order points
  arPtDimTop = lnMsX.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxY + vy * dDimTop, vx, -vy);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = dimLnTop.ptOrg() - vx * dTextOff;
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Drills AL,")+" Ø"+dKsDiam, ptNameTop, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}

//Dim centroid point.
if( arPtCentroid.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtCentroid);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft);
  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptNameLeft = dimLnLeft.ptOrg() - vy * dTextOff;
  ptNameLeft.transformBy(csPreTransformation);
  dp.draw(T("Centroid"), ptNameLeft, vxps, vyps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;


  //Dim on top
  Point3d arPtDimTop[0];
  arPtDimTop.append(arPtCentroid);
  //Add extreme points
  arPtDimTop.append(ptMaxX);
  arPtDimTop.append(ptMinX);

  //Order points
  arPtDimTop = lnMsX.orderPoints(arPtDimTop);
  //Define dimline
  DimLine dimLnTop(ptMaxY + vy * dDimTop, vx, -vy);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = dimLnTop.ptOrg() - vx * dTextOff;
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Centroid"), ptNameTop, vyps, -vxps, -1, 0);

  //Increase distance for next dimline.
  dDimTop = dDimTop + dBetweenDim;
}

//Dim opening
if( arPtOpening.length() > 0 ){
  Point3d arPtDimLeft[0];
  arPtDimLeft.append(arPtOpening);
  //Add extreme points
  arPtDimLeft.append(ptMaxY);
  arPtDimLeft.append(ptMinY);

  //Order points
  arPtDimLeft = lnMsY.projectPoints(arPtDimLeft);
  arPtDimLeft = lnMsY.orderPoints(arPtDimLeft, U(1));
  //Define dimline
  DimLine dimLnLeft(ptMinX - vx * dDimLeft, vy, vx);
  Dim dimLeft(dimLnLeft, arPtDimLeft, "<>", "<>", _kDimDelta);
  dimLeft.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimLeft);
  //Draw name of dimline
  Point3d ptNameLeft = dimLnLeft.ptOrg() - vy * dTextOff;
  ptNameLeft.transformBy(csPreTransformation);
  dp.draw(T("Opening"), ptNameLeft, vxps, vyps, -1, 0);

  //Increase distance for next dimline.
  dDimLeft = dDimLeft + dBetweenDim;


  //Dim on top
  Point3d arPtDimTop[0];
  arPtDimTop.append(arPtOpening);
  //Add extreme points
  arPtDimTop.append(ptMaxX);
  arPtDimTop.append(ptMinX);

  //Order points
  arPtDimTop = lnMsX.projectPoints(arPtDimTop);
  arPtDimTop = lnMsX.orderPoints(arPtDimTop, U(1));
  //Define dimline
  DimLine dimLnTop(ptMaxY + vy * dDimTop, vx, -vy);
  Dim dimTop(dimLnTop, arPtDimTop, "<>", "<>", _kDimDelta);
  dimTop.transformBy(csPreTransformation);
  //Draw dimline
  dp.draw(dimTop);
  //Draw name of dimline
  Point3d ptNameTop = dimLnTop.ptOrg() - vx * dTextOff;
  ptNameTop.transformBy(csPreTransformation);
  dp.draw(T("Opening"), ptNameTop, vyps, -vxps, -1, 0);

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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P!U;""@!4ZFDS2.P@Z"F1+=
MA0(*`"@`H`*`"@`H`*``]#0..Z%?J*2+EL)3,PH`*`"@`H`*`"@`H`*``?Q_
M2I6_S_1&T=D(.@HCLC)[BU0@H`*`"@`H`*`"@`H`1ONTG^J_,J'Q(DC_`./C
M_@!_F*3^'YE2Z?/]"Q69`4`%`!0`R3[H^H_F*3*CO]_Y#Z9(4`%`!0`4`5*V
M$%`"IU-)FD=A!T%,B6["@04`%`!0`4`%`!0`4`!Z&@<=T*_44D7+82F9A0`4
M`%`!0`4`%`!0`4``_C^E2M_G^B-H[(0=!1'9&3W%JA!0`4`%`!0`4`%`!0`C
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
0`!0`4`%`!0`4`%`!0`#_V04`
`


































#End
