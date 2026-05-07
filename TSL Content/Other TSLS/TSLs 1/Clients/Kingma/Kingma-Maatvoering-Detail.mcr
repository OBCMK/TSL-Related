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
*
* REVISION HISTORY
* ----------------
*
* Revised: Anno Sportel 050527
* Change: First revision
*
* Revised: Anno Sportel 050711
* Change: Add beamcode/label filter
*
*/


Unit(1,"mm"); // script uses mm

double dEps = U(0.1);

PropDouble dDimStart(0,U(100),T("Distance dimension line to element"));
double dDimOff = dDimStart;
PropDouble dDimBetween(1,U(50),T("Distance between dimlines"));
PropDouble dTextOff(2,U(100),T("Distance text"));

String arSDescr[] = {"Zone", "Material"};
int arNDescr[] = {TRUE, FALSE};
PropString sDescr(0, arSDescr, "Description");
int nDescrIsZone = arNDescr[arSDescr.find(sDescr,0)];

String arSAlignment[] = {"Horizontal left", "Horizontal right", "Vertical top", "Vertical bottom" };
int arNAlignment[] = {0, 1, 2, 3};
PropString sAlignment(1, arSAlignment, "Alignment");
int nAlignment = arNAlignment[arSAlignment.find(sAlignment,0)];

//Used to set the dimensioning layout.
PropString sDimLayout(2,_DimStyles,"Dimension layout");

// filter beams with beamcode
PropString sFilterBC(3,"",T("Filter beams with beamcode"));
String sFBC = sFilterBC + ";";
String arSFBC[0];
int nIndexBC = 0; 
int sIndexBC = 0;
while(sIndexBC < sFBC.length()-1){
  String sTokenBC = sFBC.token(nIndexBC);
  nIndexBC++;
  if(sTokenBC.length()==0){
    sIndexBC++;
    continue;
  }
  sIndexBC = sFBC.find(sTokenBC,0);

  arSFBC.append(sTokenBC);
}

// filter GenBeams with label
PropString sFilterLabel(4,"",T("Filter beams/sheets with label"));
String sFLabel = sFilterLabel + ";";
String arSFLabel[0];
int nIndexLabel = 0; 
int sIndexLabel = 0;
while(sIndexLabel < sFLabel.length()-1){
  String sTokenLabel = sFLabel.token(nIndexLabel);
  nIndexLabel++;
  if(sTokenLabel.length()==0){
    sIndexLabel++;
    continue;
  }
  sIndexLabel = sFilterLabel.find(sTokenLabel,0);

  arSFLabel.append(sTokenLabel);
}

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
dp.dimStyle(sDimLayout); // dimstyle was adjusted for display in paper space, sets textHeight

Vector3d vx = el.vecX();
Vector3d vy = el.vecY();
Vector3d vz = el.vecZ();

//Define a plane Profile with the shape of the Viewport
Point3d ptCenterVp=vp.ptCenPS();
double dWidthVp=vp.widthPS();
double dHeight=vp.heightPS();
PLine plVp(ms2ps.vecZ());
double d1=ms2ps.vecX().length();
Vector3d vecXVp=_XW;//ms2ps.vecX();
vecXVp.normalize();
Vector3d vecYVp=_YW;//ms2ps.vecY();
vecYVp.normalize();
	
plVp.addVertex(ptCenterVp-vecXVp*dWidthVp*0.5+vecYVp*dHeight*0.5);
plVp.addVertex(ptCenterVp+vecXVp*dWidthVp*0.5+vecYVp*dHeight*0.5);
plVp.addVertex(ptCenterVp+vecXVp*dWidthVp*0.5-vecYVp*dHeight*0.5);
plVp.addVertex(ptCenterVp-vecXVp*dWidthVp*0.5-vecYVp*dHeight*0.5);
plVp.close();

PlaneProfile ppVp (plVp);
//ppVp.joinRing(plVp, FALSE);

//
Plane plnZVp (ptCenterVp, _ZW);

Beam arBm[] = el.beam();

int nMinMaxXSet = FALSE;
double dMinX;
double dMaxX;

int nMinMaxYSet = FALSE;
double dMinY;
double dMaxY;
for(int i=0;i<arBm.length();i++){
  Beam bm = arBm[i];
  if( arSFBC.find( bm.name("beamcode").token(0) ) != -1 )continue;
  if( arSFLabel.find( bm.label() ) != -1 )continue;

  Point3d arPtBm[] = bm.realBody().allVertices();
  for(int j=0;j<arPtBm.length();j++){
    Point3d pt = arPtBm[j];
    double dDistX = el.vecX().dotProduct(pt - el.ptOrg());
    if( !nMinMaxXSet ){
      nMinMaxXSet = TRUE;
      dMinX = dDistX;
      dMaxX = dDistX;
    }
    else{
      if( (dMinX - dDistX) > dEps ){
        dMinX = dDistX;
      }
      if( (dDistX - dMaxX) > dEps ){
        dMaxX = dDistX;
      }
    }

    double dDistY = el.vecY().dotProduct(pt - el.ptOrg());
    if( !nMinMaxYSet ){
      nMinMaxYSet = TRUE;
      dMinY = dDistY;
      dMaxY = dDistY;
    }
    else{
      if( (dMinY - dDistY) > dEps ){
        dMinY = dDistY;
      }
      if( (dDistY - dMaxY) > dEps ){
        dMaxY = dDistY;
      }
    }
  }
}
Point3d ptMinX = el.ptOrg() + vx * dMinX;
Point3d ptMaxX = el.ptOrg() + vx * dMaxX;
Point3d ptMinY = el.ptOrg() + vy * dMinY;
Point3d ptMaxY = el.ptOrg() + vy * dMaxY;

Sheet arSh[] = el.sheet();

//Back of element
for(int zn=-1;zn>=-5;zn--){
  int nMinMaxShXSet = FALSE;
  double dMinShX;
  double dMaxShX;

  int nMinMaxShYSet = FALSE;
  double dMinShY;
  double dMaxShY;
  for(int i=0;i<arSh.length();i++){
    Sheet sh = arSh[i];
    if(sh.myZoneIndex() != zn)continue;
    if( arSFLabel.find( sh.label() ) != -1 )continue;

    Point3d arPtSh[] = sh.realBody().allVertices();
    for(int j=0;j<arPtSh.length();j++){
      Point3d pt = arPtSh[j];
      double dDistX = el.vecX().dotProduct(pt - el.ptOrg());
      if( !nMinMaxShXSet ){
        nMinMaxShXSet = TRUE;
        dMinShX = dDistX;
        dMaxShX = dDistX;
      }
      else{
        if( (dMinShX - dDistX) > dEps ){
          dMinShX = dDistX;
        }
        if( (dDistX - dMaxShX) > dEps ){
          dMaxShX = dDistX;
        }
      }

      double dDistY = el.vecY().dotProduct(pt - el.ptOrg());
      if( !nMinMaxShYSet ){
        nMinMaxShYSet = TRUE;
        dMinShY = dDistY;
        dMaxShY = dDistY;
      }
      else{
        if( (dMinShY - dDistY) > dEps ){
          dMinShY = dDistY;
        }
        if( (dDistY - dMaxShY) > dEps ){
          dMaxShY = dDistY;
        }
      }
    }
  }
  
  //Check if there are sheetings available in this zone.
  if( !nMinMaxShXSet || !nMinMaxShYSet )continue;

  Point3d ptDimLine;
  Vector3d vDimX;
  Vector3d vDimY;
  Point3d arPtDim[0];
  Point3d ptText;
  String sText = el.zone(zn).material();
  if( nDescrIsZone ) sText = "Zone "+zn;
  Vector3d vTextX;
  Vector3d vTextY;
  int nTextX;
  
  if( nAlignment == 0 ){//horizontal left
    ptDimLine = ptMinX + vz * (el.dPosZOutlineBack() - dDimOff);
    vDimX = _XW;vDimX.transformBy(ps2ms);
    vDimY = _YW;vDimY.transformBy(ps2ms);
    arPtDim.append(el.ptOrg() + vx * dMinShX);
    arPtDim.append(ptMinX);
    ptText = ptDimLine - vx * dTextOff;
    ptText.transformBy(ms2ps);
    vTextX = vDimX; vTextX.transformBy(ms2ps);
    vTextY = vDimY; vTextY.transformBy(ms2ps);
    nTextX = -1;
  }
  else if( nAlignment == 1 ){//horizontal right
    ptDimLine = ptMaxX + vz * (el.dPosZOutlineBack() - dDimOff);
    vDimX = _XW;vDimX.transformBy(ps2ms);
    vDimY = _YW;vDimY.transformBy(ps2ms);
    arPtDim.append(el.ptOrg() + vx * dMaxShX);
    arPtDim.append(ptMaxX);
    ptText = ptDimLine + vx * dTextOff;
    ptText.transformBy(ms2ps);
    vTextX = vDimX; vTextX.transformBy(ms2ps);
    vTextY = vDimY; vTextY.transformBy(ms2ps);
    nTextX = 1;
  }
  else if( nAlignment == 2 ){//vertical top
    ptDimLine = ptMaxY + vz * (el.dPosZOutlineBack() - dDimOff);
    vDimX = _YW;vDimX.transformBy(ps2ms);
    vDimY = -_XW;vDimY.transformBy(ps2ms);
    arPtDim.append(el.ptOrg() + vy * dMaxShY);
    arPtDim.append(ptMaxY);
    ptText = ptDimLine + vy * dTextOff;
    ptText.transformBy(ms2ps);
    vTextX = vDimX; vTextX.transformBy(ms2ps);
    vTextY = vDimY; vTextY.transformBy(ms2ps);
    nTextX = 1;
  }
  else if( nAlignment == 3 ){//vertical bottom
    ptDimLine = ptMinY + vz * (el.dPosZOutlineBack() - dDimOff);
    vDimX = _YW;vDimX.transformBy(ps2ms);
    vDimY = -_XW;vDimY.transformBy(ps2ms);
    arPtDim.append(el.ptOrg() + vy * dMinShY);
    arPtDim.append(ptMinY);
    ptText = ptDimLine - vy * dTextOff;
    ptText.transformBy(ms2ps);
    vTextX = vDimX; vTextX.transformBy(ms2ps);
    vTextY = vDimY; vTextY.transformBy(ms2ps);
    nTextX = -1;
  }
  else{
    //should be impossible to end up here
    reportError("\nContact hsb: as@hsb-cad.com.");
  }
  
	//Check if the dimension line is into the viewport
	Point3d arPtDimAux[0];
	arPtDimAux=arPtDim;
	for (int i=0; i<arPtDimAux.length();i++)
	{
		arPtDimAux[i].transformBy(ms2ps);
	}
	
	arPtDimAux=plnZVp.projectPoints(arPtDimAux);
	
	int nFlag=TRUE;
	Point3d ptToShowDim;
	Point3d ptVerticalMark;
	for (int i=0; i<arPtDimAux.length();i++)
	{
		if (ppVp.pointInProfile(arPtDimAux[i]))
		{
			nFlag=FALSE;
			arPtDimAux[i]=ppVp.closestPointTo(arPtDimAux[i]);
			ptToShowDim=arPtDimAux[i];
		}
		else
		{
			ptVerticalMark=arPtDimAux[i];
		}

	}
	
	//Show the dimension if the points are into the viewport
	if (nFlag)
	{
		

		DimLine dimLine(ptDimLine, vDimX, vDimY);
  		Dim dim(dimLine, arPtDim, "<>", "<>", _kDimDelta);
		dim.transformBy(ms2ps);
		dp.draw(dim);
	}
	else	//Show the dimension if the points are out of the viewport
	{
		Point3d ptToLine = ptDimLine;
		ptToLine .transformBy(ms2ps);
		Line lnX (ptToLine, _XW);
		arPtDimAux=lnX.projectPoints(arPtDimAux);
		ptToShowDim=lnX.closestPointTo(ptToShowDim);
		ptVerticalMark=lnX.closestPointTo(ptVerticalMark);
		int nDist=(arPtDim[0]-arPtDim[arPtDim.length()-1]).length();
		LineSeg ls(arPtDimAux[0], arPtDimAux[arPtDimAux.length()-1]);
		LineSeg ls1(ptVerticalMark+_YW*U(2), ptVerticalMark-_YW*U(2));
		if (nDist>0)
		{
			dp.draw(nDist, ptToShowDim, vTextX, vTextY, -nTextX, 1.5, _kDevice);
			dp.draw(ls);
			dp.draw(ls1);
		}
		ptText=ptText-_YW*U(5);
	}

  dp.draw(sText, ptText, vTextX, vTextY, nTextX, 0, _kDevice);
  
  dDimOff = dDimOff + dDimBetween;
}

//Front of element
for(int zn=1;zn<=5;zn++){
  int nMinMaxShXSet = FALSE;
  double dMinShX;
  double dMaxShX;

  int nMinMaxShYSet = FALSE;
  double dMinShY;
  double dMaxShY;
  for(int i=0;i<arSh.length();i++){
    Sheet sh = arSh[i];
    if(sh.myZoneIndex() != zn)continue;
    if( arSFLabel.find( sh.label() ) != -1 )continue;

    Point3d arPtSh[] = sh.realBody().allVertices();
    for(int j=0;j<arPtSh.length();j++){
      Point3d pt = arPtSh[j];
      double dDistX = el.vecX().dotProduct(pt - el.ptOrg());
      if( !nMinMaxShXSet ){
        nMinMaxShXSet = TRUE;
        dMinShX = dDistX;
        dMaxShX = dDistX;
      }
      else{
        if( (dMinShX - dDistX) > dEps ){
          dMinShX = dDistX;
        }
        if( (dDistX - dMaxShX) > dEps ){
          dMaxShX = dDistX;
        }
      }

      double dDistY = el.vecY().dotProduct(pt - el.ptOrg());
      if( !nMinMaxShYSet ){
        nMinMaxShYSet = TRUE;
        dMinShY = dDistY;
        dMaxShY = dDistY;
      }
      else{
        if( (dMinShY - dDistY) > dEps ){
          dMinShY = dDistY;
        }
        if( (dDistY - dMaxShY) > dEps ){
          dMaxShY = dDistY;
        }
      }
    }
  }
  
  //Check if there are sheetings available in this zone.
  if( !nMinMaxShXSet || !nMinMaxShYSet )continue;

  Point3d ptDimLine;
  Vector3d vDimX;
  Vector3d vDimY;
  Point3d arPtDim[0];
  Point3d ptText;
  String sText = el.zone(zn).material();
  if( nDescrIsZone ) sText = "Zone "+zn;
  Vector3d vTextX;
  Vector3d vTextY;
  int nTextX;
  
  if( nAlignment == 0 ){//horizontal left
    ptDimLine = ptMinX + vz * (el.dPosZOutlineFront() + dDimOff);
    vDimX = _XW;vDimX.transformBy(ps2ms);
    vDimY = _YW;vDimY.transformBy(ps2ms);
    arPtDim.append(el.ptOrg() + vx * dMinShX);
    arPtDim.append(ptMinX);
    ptText = ptDimLine - vx * dTextOff;
    ptText.transformBy(ms2ps);
    vTextX = vDimX; vTextX.transformBy(ms2ps);
    vTextY = vDimY; vTextY.transformBy(ms2ps);
    nTextX = -1;
  }
  else if( nAlignment == 1 ){//horizontal right
    ptDimLine = ptMaxX + vz * (el.dPosZOutlineFront() + dDimOff);
    vDimX = _XW;vDimX.transformBy(ps2ms);
    vDimY = _YW;vDimY.transformBy(ps2ms);
    arPtDim.append(el.ptOrg() + vx * dMaxShX);
    arPtDim.append(ptMaxX);
    ptText = ptDimLine + vx * dTextOff;
    ptText.transformBy(ms2ps);
    vTextX = vDimX; vTextX.transformBy(ms2ps);
    vTextY = vDimY; vTextY.transformBy(ms2ps);
    nTextX = 1;
  }
  else if( nAlignment == 2 ){//vertical top
    ptDimLine = ptMaxY + vz * (el.dPosZOutlineFront() + dDimOff);
    vDimX = _YW;vDimX.transformBy(ps2ms);
    vDimY = -_XW;vDimY.transformBy(ps2ms);
    arPtDim.append(el.ptOrg() + vy * dMaxShY);
    arPtDim.append(ptMaxY);
    ptText = ptDimLine + vy * dTextOff;
    ptText.transformBy(ms2ps);
    vTextX = vDimX; vTextX.transformBy(ms2ps);
    vTextY = vDimY; vTextY.transformBy(ms2ps);
    nTextX = 1;
  }
  else if( nAlignment == 3 ){//vertical bottom
    ptDimLine = ptMinY + vz * (el.dPosZOutlineFront() + dDimOff);
    vDimX = _YW;vDimX.transformBy(ps2ms);
    vDimY = -_XW;vDimY.transformBy(ps2ms);
    arPtDim.append(el.ptOrg() + vy * dMinShY);
    arPtDim.append(ptMinY);
    ptText = ptDimLine - vy * dTextOff;
    ptText.transformBy(ms2ps);
    vTextX = vDimX; vTextX.transformBy(ms2ps);
    vTextY = vDimY; vTextY.transformBy(ms2ps);
    nTextX = -1;
  }
  else{
    //should be impossible to end up here
    reportError("\nContact hsb: as@hsb-cad.com.");
  }
  
	
	//Check if the dimension line is into the viewport
	Point3d arPtDimAux[0];
	arPtDimAux=arPtDim;
	for (int i=0; i<arPtDimAux.length();i++)
	{
		arPtDimAux[i].transformBy(ms2ps);
	}
	
	arPtDimAux=plnZVp.projectPoints(arPtDimAux);
	
	int nFlag=TRUE;
	Point3d ptToShowDim;
	Point3d ptVerticalMark;
	for (int i=0; i<arPtDimAux.length();i++)
	{
		if (ppVp.pointInProfile(arPtDimAux[i]))
		{
			nFlag=FALSE;
			arPtDimAux[i]=ppVp.closestPointTo(arPtDimAux[i]);
			ptToShowDim=arPtDimAux[i];
		}
		else
		{
			ptVerticalMark=arPtDimAux[i];
		}
	}
	
	//Show the dimension if the points are into the viewport
	if (nFlag)
	{
		DimLine dimLine(ptDimLine, vDimX, vDimY);
		Dim dim(dimLine, arPtDim, "<>", "<>", _kDimDelta);
		dim.transformBy(ms2ps);
		dp.draw(dim);
	}
	else	//Show the dimension if the points are out of the viewport
	{
		Point3d ptToLine = ptDimLine;
		ptToLine .transformBy(ms2ps);
		Line lnX (ptToLine, _XW);
		arPtDimAux=lnX.projectPoints(arPtDimAux);
		ptToShowDim=lnX.closestPointTo(ptToShowDim);
		ptVerticalMark=lnX.closestPointTo(ptVerticalMark);
		int nDist=(arPtDim[0]-arPtDim[arPtDim.length()-1]).length();
		LineSeg ls(arPtDimAux[0], arPtDimAux[arPtDimAux.length()-1]);
		LineSeg ls1(ptVerticalMark+_YW*U(2), ptVerticalMark-_YW*U(2));
		if (nDist>0)
		{
			dp.draw(nDist, ptToShowDim, vTextX, vTextY, nTextX, 1.5, _kDevice);
			dp.draw(ls);
			dp.draw(ls1);
		}
		ptText=ptText-_YW*U(5);
	}
	
	dp.draw(sText, ptText, vTextX, vTextY, nTextX, 0, _kDevice);
  
	dDimOff = dDimOff + dDimBetween;
}

if(_bOnDebug){
  GenBeam arGBm[] = el.genBeam();
  Display dpDebug(-1);
  for(int i=0;i<arGBm.length();i++){
    GenBeam gBm = arGBm[i];
    if(gBm.myZoneIndex() != 0)continue;
    dpDebug.color(gBm.color());
    Body bd(gBm.realBody());
    bd.transformBy(ms2ps);
    dpDebug.draw( bd );
  }
}

#End
#BeginThumbnail



#End
