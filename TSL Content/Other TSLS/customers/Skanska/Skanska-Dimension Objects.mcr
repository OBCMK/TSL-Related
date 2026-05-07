#Version 7
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
16.09.2008  -  version 0.6

























#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 6
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2008 by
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
* REVISION HISTORY
* -------------------------
*
* Created by: Anno Sportel (as@hsb-cad.com)
* date: 09.06.2008
* version 0.1:	Pilot version
* Modified by: Arnoud Pol (ap@hsb-cad.com)
* date: 28.07.2008
* version 0.2: Add extra materials
* Modified by: Anno Sportel (as@hsb-cad.com)
* date: 19.08.2008
* version 0.3: Add extra material
*				Add all sheets with label T,R,B,L to an array instead of last sheet found
* date: 26.08.2008
* version 0.4: Exclude circles
* date: 08.09.2008
* version 0.5: Exclude circles on sheet joints
* date: 16.09.2008
* version 0.6: Solve bug on shrink-deshrink of planeprofile
*
*/

double dEps = U(0.01,"mm"); // script uses mm

//Used to set the distance to the element.
PropDouble dDimOff(0,U(300),T("Distance dimension line to element"));
PropDouble dTextOff(1,U(100),T("Distance text"));

//Used to set the side of the text.
String sArDeltaOnTop[]={T("Above"),T("Below")};
int nArDeltaOnTop[]={TRUE,FALSE};
PropString sDeltaOnTop(0,sArDeltaOnTop,T("Side of delta dimensioning"),0);
int nDeltaOnTop = nArDeltaOnTop[sArDeltaOnTop.find(sDeltaOnTop,0)];
 
String sArTextSide[]={T("Left"),T("Right")};
int nArTextSide[]={1,-1};
PropString sTextSide(1,sArTextSide,T("Side of dimensioning text"),0);
int nTextSide = nArTextSide[sArTextSide.find(sTextSide,0)];

String sArStartDim[]={T("Left"),T("Right")};
int nArStartDim[]={1,-1};
PropString sStartDim(2,sArStartDim,T("Start dimensionsing"));
int nStartDim = nArStartDim[sArStartDim.find(sStartDim,0)];

//Used to define what needs tobe dimensioned
String sArObject[]={"Gipsskiva GF","Rambräda","Monarflex","SPÅNSKIVA","Tak-ess","VINDSKYDDSPAPP","Glasroc GHU"};
PropString sObject(3,sArObject,T("Dimension object"));

// filter beams with beamcode
PropString sFilterBC(4,"",T("Filter beams with beamcode"));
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
	sTokenBC.trimLeft();
	sTokenBC.trimRight();
	arSFBC.append(sTokenBC);
}



// filter GenBeams with label
PropString sFilterLabel(5,"",T("Filter beams/sheets with label/material"));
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
	sTokenLabel.trimLeft();
	sTokenLabel.trimRight();
	arSFLabel.append(sTokenLabel);
}

//Used as a reference
String sArReference[] = {T("Origin of element") + " + " + T("Dimension object"),T("Origin of zone") + " + " + T("Dimension object"),T("Dimension object")};
PropString sReference(6,sArReference,T("Reference"));
int nReference = sArReference.find(sReference,0);

//Used to set the dimension line to specific side of the element.
String sArAlignment[] = {T("Vertical left"),T("Vertical right"), T("Horizontal bottom"), T("Horizontal top")};
PropString sAlignment(7,sArAlignment,T("Alignment"));
int nAlignment = sArAlignment.find(sAlignment,0);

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
PropString sDimStyle(8,sArDimStyle,T("Dimension style"));
int nArDimStyleDelta[] = {_kDimPerp, _kDimPar,_kDimNone,_kDimNone,_kDimPerp,_kDimPar,_kDimPar,_kDimPerp};
int nArDimStyleCum[] = {_kDimNone,_kDimNone,_kDimPerp, _kDimPar,_kDimPerp,_kDimPar,_kDimPerp,_kDimPar};
int nDimStyleDelta = nArDimStyleDelta[sArDimStyle.find(sDimStyle,0)];
int nDimStyleCum = nArDimStyleCum[sArDimStyle.find(sDimStyle,0)];

//Used to set the dimensioning layout.
PropString sDimLayout(9,_DimStyles,"Dimension layout",1);

int arZone[]={-5,-4,-3,-2,-1,0,1,2,3,4,5};
PropInt nZoneRef(1,arZone,T("Reference-zone"),5); // index 5 is default
PropInt nDimColor(2,1,T("Color"));
if (nDimColor < 0 || nDimColor > 255) nDimColor.set(0);

String sArTrueFalse[] = {T("Yes"), T("No")};
int nArTrueFalse[] = {TRUE, FALSE};
PropString sExtLines(10,sArTrueFalse,T("Place extension lines"),1);
int nExtLines = nArTrueFalse[sArTrueFalse.find(sExtLines,1)];

PropString sDescription(11, "", T("Overrule description"));

if (_bOnInsert) {
  Viewport vp = getViewport(T("Select a viewport.")); // select viewport
  _Viewport.append(vp);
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

if(_bOnInsert){
  showDialogOnce();
  return;
}

// set the diameter of the 3 circles, shown during dragging
setMarbleDiameter(U(4));
Display dp(nDimColor);
dp.dimStyle(sDimLayout, ps2ms.scale()); // dimstyle was adjusted for display in paper space, sets textHeight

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

int nZoneIndex = vp.activeZoneIndex();
GenBeam arGBeamsTmp[] = el.genBeam(); // collect all 
GenBeam arGBeams[0];
for(int i=0;i<arGBeamsTmp.length();i++){
	if( arGBeamsTmp[i].bIsDummy() )continue;
	if( 	(arSFBC.find(arGBeamsTmp[i].name("beamcode").token(0)) == -1) && 
			(arSFLabel.find(arGBeamsTmp[i].label()) == -1) && 
			(arSFLabel.find(arGBeamsTmp[i].hsbId()) == -1) && 
			(arSFLabel.find(arGBeamsTmp[i].material()) == -1))
	{
		arGBeams.append(arGBeamsTmp[i]);
	}
}


Beam arBmsTmp[] = el.beam();
Beam arBms[0];
for(int i=0;i<arBmsTmp.length();i++){
	if( arBmsTmp[i].bIsDummy() )continue;
	if( arBmsTmp[i].myZoneIndex() != 0 )continue;
	if( 	(arSFBC.find(arBmsTmp[i].name("beamcode").token(0)) == -1) && 
			(arSFLabel.find(arBmsTmp[i].label()) == -1) && 
			(arSFLabel.find(arBmsTmp[i].hsbId()) == -1) && 
			(arSFLabel.find(arBmsTmp[i].material()) == -1))
	{
		arBms.append(arBmsTmp[i]);
	}
}

Body arBd[0];
for(int i=0;i<arBms.length();i++){
  //if(! (arBms[i].vecX().isPerpendicularTo(vx) || arBms[i].vecX().isPerpendicularTo(vy)) ){
    arBd.append(arBms[i].realBody());// collect diagonal beams.
  //}
}

Point3d ptsMinX[0];
Point3d ptsMaxX[0];
Point3d ptsMinY[0];
Point3d ptsMaxY[0];
   
double dMinX;
double dMaxX;
double dMinY;
double dMaxY;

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
			dMinX = dDist;
			dMaxX = dDist;
			ptsMinX.append(pts[j]);
			ptsMaxX.append(pts[j]);
		}
		else{
			if( (dDist - dMinX)<=0.05 && (dDist - dMinX)>=-0.05 ){ //is dDist between -0.05 and 0.05?
				ptsMinX.append(pts[j]);
			}
			else if( (dDist - dMaxX)<=0.05 && (dDist -dMaxX)>=-0.05 ){
				ptsMaxX.append(pts[j]);
			}
			else if( (dDist - dMinX)<-0.05 ){
				dMinX = dDist;
				ptsMinX.setLength(0);
				ptsMinX.append(pts[j]);
			}
			else if( (dDist - dMaxX)>0.05 ){
				dMaxX = dDist;
				ptsMaxX.setLength(0);
				ptsMaxX.append(pts[j]);
			}
			else{
			}
		}
  
		dDist = vy.dotProduct(pts[j]-el.ptOrg());
		if(!boundYSet){
			boundYSet = TRUE;
			dMinY = dDist;
			dMaxY = dDist;
			ptsMinY.append(pts[j]);
			ptsMaxY.append(pts[j]);
		}
		else{
			if( (dDist - dMinY)<=0.05 && (dDist - dMinY)>=-0.05 ){
				ptsMinY.append(pts[j]);
			}
			else if( (dDist - dMaxY)<=0.05 && (dDist - dMaxY)>=-0.05 ){
				ptsMaxY.append(pts[j]);
			}
			else if( (dDist - dMinY)<-0.05 ){
				dMinY = dDist;
				ptsMinY.setLength(0);
				ptsMinY.append(pts[j]);
			}
			else if( (dDist - dMaxY)>0.05 ){
				dMaxY = dDist;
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
// End of finding points for diagonal dimensioning.
// ***


// direction of dim 
Vector3d  vDimX, vDimY;
if (nAlignment == 0) { vDimX = _YW; vDimY = -_XW;}
else if (nAlignment == 1) { vDimX = _YW; vDimY = -_XW;}
else if (nAlignment == 2) { vDimX = _XW; vDimY = _YW;}
else if (nAlignment == 3) { vDimX = _XW; vDimY = _YW;}
else  { vDimX = _XW; vDimY = _YW;}
//draw description

Point3d ptTemp1 = ptMaxXMinY - vy*vy.dotProduct(ptMaxXMinY-ptMinYMaxX);
Point3d ptTemp2 = ptMinXMinY - vy*vy.dotProduct(ptMinXMinY-ptMinYMinX);
double dElemLength = (ptTemp1-ptTemp2).length();
Point3d ptTemp3 = ptMaxYMinX - vx*vx.dotProduct(ptMaxYMinX - ptMinXMaxY);
Point3d ptTemp4 = ptMinYMinX - vx*vx.dotProduct(ptMinYMinX - ptMinXMinY);
double dElemHeight = (ptTemp3-ptTemp4).length();

double dxOff[] = {  -dDimOff,(dDimOff + dElemLength),0,0};
double dyOff[] = { 0, 0, -dDimOff,dElemHeight+dDimOff};
double dxTextOff[0];
double dyTextOff[0];
if(nTextSide == 1){
  dxTextOff.append(0);
  dxTextOff.append(0);
  dxTextOff.append( -(dElemLength + dTextOff) );
  dxTextOff.append( -(dElemLength + dTextOff) );

  dyTextOff.append( -(dElemHeight + dTextOff) );
  dyTextOff.append( -(dElemHeight + dTextOff) );
  dyTextOff.append(0);
  dyTextOff.append(0);
}
else if(nTextSide == -1){
  dxTextOff.append(0);
  dxTextOff.append(0);
  dxTextOff.append( dTextOff );
  dxTextOff.append( dTextOff );

  dyTextOff.append( dTextOff );
  dyTextOff.append( dTextOff );
  dyTextOff.append(0);
  dyTextOff.append(0);
}
Point3d ptStrt = ptMinXMinY - vy*vy.dotProduct(ptMinXMinY-ptMinYMinX);
Point3d pElZero =	ptStrt + vx *( dxOff[nAlignment] + dxTextOff[nAlignment] )+ vy *( dyOff[nAlignment] + dyTextOff[nAlignment] );

Point3d pel0 = pElZero;
pel0.transformBy(ms2ps);

//Start description of dimline
String sDescText = sObject;
Vector3d vxDim;

if(sDescription != "") sDescText = sDescription;
sDescText.makeUpper();

if (vxps.isCodirectionalTo(vx)) {
  if (nAlignment < 2){
    dp.draw(sDescText,pel0 + dElemHeight * vyps,_YW,-_XW,-1*nTextSide,0);//vertical
    vxDim = csEl.vecY();
  }
  else if (nAlignment < 4){
    dp.draw(sDescText,pel0 + dElemLength * vxps,_XW,_YW,-1*nTextSide,0);//horizontal
    vxDim = csEl.vecX();
  }
}
else{
	
  if (nAlignment < 2){
    dp.draw(sDescText,pel0 + dElemHeight * vyps,_YW,-_XW,-1*nTextSide,0);//vertical
    vxDim = csEl.vecY();
  }
  else if (nAlignment < 4){
    dp.draw(sDescText,pel0 + dElemLength * vxps,_XW,_YW,-1*nTextSide,0);//horizontal
    vxDim = csEl.vecX();
  }
  else{
    dp.draw(sDescText,pel0 - U(200) * vxps,_XW,_YW,-1*nTextSide,0);
  }
}

DimLine lnPs; // dimline in PS (Paper Space)
lnPs = DimLine(pel0, vDimX, vDimY );
DimLine lnMs = lnPs; lnMs.transformBy(ps2ms); // dimline in MS (Model Space)

// End description dimline
Point3d pntsMs[0]; // define array of points in MS

//set reference to origin of element
if (nReference == 0){
	pntsMs.append(ptMinXMinY - vy*vy.dotProduct(ptMinXMinY-ptMinYMinX)); // append origin of element as reference point
}
//set reference to origin of zone
if (nReference == 1) {
  GenBeam gh[0];
  for (int i = 0; i < arGBeams.length(); i++) {	
    if(arGBeams[i].bIsDummy()) continue;
    if (arGBeams[i].myZoneIndex() == nZoneRef) gh.append(arGBeams[i]);
  }
  Point3d pBodies[0];
  for (int i = 0; i < gh.length(); i++) {
    Body bd0 = gh[i].realBody();
    Point3d pBd0[] = bd0.allVertices();
    pBodies.append(pBd0);
  }
  Line lnBodies (pel0, vDimX);
  lnBodies.transformBy(ps2ms);
  pBodies = lnBodies.orderPoints(pBodies);
  if (pBodies.length() == 0) pBodies.append(el.ptOrg());
  pntsMs.append(pBodies[0]);	
  pntsMs.append(pBodies[pBodies.length() - 1]);
}


Sheet arSh[] = el.sheet();
Line lnX(csEl.ptOrg(), csEl.vecX());
Line lnY(csEl.ptOrg(), csEl.vecY());

if (sObject==sArObject[0]) {//Gipsskiva GF
	double dRange = U(500);
	Plane pn(csEl.ptOrg(), csEl.vecZ());
	
	Point3d arPtDim[0];
	for( int i=0;i<arSh.length();i++ ){
		Sheet sh = arSh[i];
		if( sh.name() != "GIPSSKIVA GF" )continue;
		
		Point3d arPt[0];// = sh.realBody().allVertices();
		PlaneProfile ppSh = sh.realBody().shadowProfile(Plane(el.ptOrg(), vz));
		PLine arPlSh[] = ppSh.allRings();
		int arBPlShIsOpening[] = ppSh.ringIsOpening();
		for( int j=0;j<arPlSh.length();j++ ){
			PLine plSh = arPlSh[j];
			int bPlShIsOpening = arBPlShIsOpening[j];
			Point3d arPtThisPlSh[] = plSh.vertexPoints(TRUE);
			
			if( bPlShIsOpening && arPtThisPlSh.length()>7 )continue;
			
			arPt.append(arPtThisPlSh);
		}
		
		arPt = pn.projectPoints(arPt);
		arPt = lnY.orderPoints(arPt, U(1));
		
		for( int j=0;j<arPt.length();j++ ){
			Point3d pt = arPt[j];
			
			Point3d ptReference;
			Vector3d vReference;
			if( nAlignment == 0 ){
				ptReference = ptMinXMinY;
				vReference = vx;
			}
			else if( nAlignment == 1 ){
				ptReference = ptMaxXMaxY;
				vReference = vx;
			}
			else if( nAlignment == 2 ){
				ptReference = ptMinXMinY;
				vReference = vy;
			}
			else if( nAlignment == 3 ){
				ptReference = ptMaxXMaxY;
				vReference = vy;
			}
			
			if( abs(vReference.dotProduct(pt - ptReference)) < dRange ){
				arPtDim.append(pt);
			}
		}
	}
	
	pntsMs.append(arPtDim);
}
else if (sObject==sArObject[1]) { //Rambräda
	double dRange = U(500);

	Sheet arShL[0];
	Sheet arShB[0];
	Sheet arShR[0];
	Sheet arShT[0];
	int bShLFound = FALSE;
	int bShBFound = FALSE;
	int bShRFound = FALSE;
	int bShTFound = FALSE;

	for( int i=0;i<arSh.length();i++ ){
		Sheet sh = arSh[i];
		if( sh.myZoneIndex() != 1 )continue;

		if( sh.label() == "L" ){
			arShL.append(sh);
			bShLFound = TRUE;
		}
		else if(sh.label() == "B" ){
			arShB.append(sh);
			bShBFound = TRUE;
		}
		else if(sh.label() == "R" ){
			arShR.append(sh);
			bShRFound = TRUE;
		}
		else if(sh.label() == "T" ){
			arShT.append(sh);
			bShTFound = TRUE;
		}
	}
	
	Plane pn(csEl.ptOrg(), csEl.vecZ());
	Point3d arPtLeft[0];
	for( int j=0;j<arShL.length();j++ ){
		Sheet shL = arShL[j];
		PlaneProfile ppSh = shL.realBody().shadowProfile(Plane(el.ptOrg(), vz));
		PLine arPlSh[] = ppSh.allRings();
		int arBPlShIsOpening[] = ppSh.ringIsOpening();
		for( int k=0;k<arPlSh.length();k++ ){
			PLine plSh = arPlSh[k];
			int bPlShIsOpening = arBPlShIsOpening[k];
			Point3d arPtThisPlSh[] = plSh.vertexPoints(TRUE);
			
			if( bPlShIsOpening && arPtThisPlSh.length()>7 )continue;
			
			arPtLeft.append(arPtThisPlSh);
		}
	}
	arPtLeft = pn.projectPoints(arPtLeft);
	arPtLeft = lnY.orderPoints(arPtLeft, U(1));
	Point3d arPtBottom[0];
	for( int j=0;j<arShB.length();j++ ){
		Sheet shB = arShB[j];
		PlaneProfile ppSh = shB.realBody().shadowProfile(Plane(el.ptOrg(), vz));
		PLine arPlSh[] = ppSh.allRings();
		int arBPlShIsOpening[] = ppSh.ringIsOpening();
		for( int k=0;k<arPlSh.length();k++ ){
			PLine plSh = arPlSh[k];
			int bPlShIsOpening = arBPlShIsOpening[k];
			Point3d arPtThisPlSh[] = plSh.vertexPoints(TRUE);
			
			if( bPlShIsOpening && arPtThisPlSh.length()>7 )continue;
			
			arPtBottom.append(arPtThisPlSh);
		}
	}
	arPtBottom = pn.projectPoints(arPtBottom);
	arPtBottom = lnX.orderPoints(arPtBottom, U(1));
	Point3d arPtRight[0];
	for( int j=0;j<arShR.length();j++ ){
		Sheet shR = arShR[j];
		PlaneProfile ppSh = shR.realBody().shadowProfile(Plane(el.ptOrg(), vz));
		PLine arPlSh[] = ppSh.allRings();
		int arBPlShIsOpening[] = ppSh.ringIsOpening();
		for( int k=0;k<arPlSh.length();k++ ){
			PLine plSh = arPlSh[k];
			int bPlShIsOpening = arBPlShIsOpening[k];
			Point3d arPtThisPlSh[] = plSh.vertexPoints(TRUE);
			
			if( bPlShIsOpening && arPtThisPlSh.length()>7 )continue;
			
			arPtRight.append(arPtThisPlSh);
		}
	}
	arPtRight = pn.projectPoints(arPtRight);
	arPtRight = lnY.orderPoints(arPtRight, U(1));
	Point3d arPtTop[0];
	for( int j=0;j<arShT.length();j++ ){
		Sheet shT = arShT[j];
		PlaneProfile ppSh = shT.realBody().shadowProfile(Plane(el.ptOrg(), vz));
		PLine arPlSh[] = ppSh.allRings();
		int arBPlShIsOpening[] = ppSh.ringIsOpening();
		for( int k=0;k<arPlSh.length();k++ ){
			PLine plSh = arPlSh[k];
			int bPlShIsOpening = arBPlShIsOpening[k];
			Point3d arPtThisPlSh[] = plSh.vertexPoints(TRUE);
			
			if( bPlShIsOpening && arPtThisPlSh.length()>7 )continue;
			
			arPtTop.append(arPtThisPlSh);
		}
	}
	arPtTop = pn.projectPoints(arPtTop);
	arPtTop = lnX.orderPoints(arPtTop, U(1));
	
	Point3d arPtDim[0];
	if( nAlignment < 2 ){//vert. left or right
		if( nAlignment == 0 && bShLFound ){
			arPtDim.append(arPtLeft);
		}
		else if( nAlignment == 1 && bShRFound ){
			arPtDim.append(arPtRight);
		}
		else{
			return;
		}
		Point3d arPtDimTop[0];
		for( int j=0;j<arPtTop.length();j++ ){
			Point3d pt = arPtTop[j];
			if( abs(csEl.vecX().dotProduct(pt - arPtDim[0])) < dRange ){
				arPtDimTop.append(pt);
			}
		}
		if( arPtDimTop.length() > 2 ){
			arPtDim.append(arPtDimTop);
		}
		
		Point3d arPtDimBottom[0];
		for( int j=0;j<arPtBottom.length();j++ ){
			Point3d pt = arPtBottom[j];
			if( abs(csEl.vecX().dotProduct(pt - arPtDim[0])) < dRange ){
				arPtDimBottom.append(pt);
			}
		}
		if( arPtDimBottom.length() > 2 ){
			arPtDim.append(arPtDimBottom);
		}
		
		pntsMs.append(arPtDim);
	}
	else if( nAlignment < 4 ){//hor. top or bottom
		if( nAlignment == 2 && bShBFound ){
			arPtDim.append(arPtBottom);
		}
		else if( nAlignment == 3 && bShTFound ){
			arPtDim.append(arPtTop);
		}
		
		Point3d arPtDimLeft[0];
		for( int j=0;j<arPtLeft.length();j++ ){
			Point3d pt = arPtLeft[j];
			if( abs(csEl.vecY().dotProduct(pt - arPtDim[0])) < dRange ){
				arPtDimLeft.append(pt);
			}
		}
		if( arPtDimLeft.length() > 2 ){
			arPtDim.append(arPtDimLeft);
		}
		
		Point3d arPtDimRight[0];
		for( int j=0;j<arPtRight.length();j++ ){
			Point3d pt = arPtRight[j];
			if( abs(csEl.vecY().dotProduct(pt - arPtDim[0])) < dRange ){
				arPtDimRight.append(pt);
			}
		}
		if( arPtDimRight.length() > 2 ){
			arPtDim.append(arPtDimRight);
		}
		
		pntsMs.append(arPtDim);
	}
	else{
		//not possible
	}
}
else{
	Plane pn(csEl.ptOrg(), csEl.vecZ());
	Point3d arPtDim[0];
	PlaneProfile ppZn(csEl);
	
	for( int i=0;i<arSh.length();i++ ){
		Sheet sh = arSh[i];
		String sShName = sh.name();
		if( sShName != sDescText )continue;
		
		Point3d arPt[0];// = sh.realBody().allVertices();
		PlaneProfile ppSh = sh.realBody().shadowProfile(Plane(el.ptOrg(), vz));//ppSh.vis();
		PLine arPlSh[] = ppSh.allRings();
		if( arPlSh.length() == 0 )continue;
		int arBPlShIsOpening[] = ppSh.ringIsOpening();
		
		ppZn.unionWith(ppSh);
				
		Point3d arPtSh[] = arPlSh[0].vertexPoints(TRUE);
		Point3d arPtShSorted[] = Line(_Pt0, vxDim).orderPoints(arPtSh);
		
		if( arPtShSorted.length() < 2 )continue;
		
		arPtDim.append(arPtShSorted[0]);
		arPtDim.append(arPtShSorted[arPtShSorted.length() - 1]);
	}
	//ppZn.vis(3);
	//ppZn.shrink(-U(10));
	//ppZn.vis(2);
	//ppZn.shrink(U(10));
	ppZn.vis(1);
	PlaneProfile p = ppZn; p.transformBy(ms2ps);p.vis();
	PLine arPlZn[] = ppZn.allRings();
	int arBRingIsOpening[] = ppZn.ringIsOpening();
	for( int i=0;i<arPlZn.length();i++ ){
		PLine plRing = arPlZn[i];
		int bRingIsOpening = arBRingIsOpening[i];
		
		Point3d arPtThisRing[] = plRing.vertexPoints(TRUE);
		
		if( bRingIsOpening && arPtThisRing.length() < 7 ){
			arPtDim.append(arPtThisRing);
		}
	}
	
	pntsMs.append(arPtDim);

}

for( int i=0;i<pntsMs.length();i++ ){
	Point3d pt = pntsMs[i];
	pt.transformBy(ms2ps);
	pt.vis(i);
}

//Offset to element. Different for each alignment 
double dxProj[] = {  -dDimOff,dDimOff,0,0};
double dyProj[] = { 0, 0, -dDimOff,dDimOff};
//Define line for projection of points.
Point3d ptProjectMs = pElZero - vx * dxProj[nAlignment] - vy * dyProj[nAlignment];
Point3d ptProjectPs = ptProjectMs;
ptProjectPs.transformBy(ms2ps);
Line lnPSProject (ptProjectPs,vDimX*nStartDim);
Line lnMSProject = lnPSProject;
lnMSProject.transformBy(ps2ms);

//Define line for sorting
Line lnPSSort (pel0,vDimX*nStartDim);
Line lnMSSort = lnPSSort;
lnMSSort.transformBy(ps2ms);

//Project points on one line.
//Order points. First point in array is start of cummulative dimensioning.
if(!nExtLines){
 	pntsMs = lnMSProject.projectPoints(pntsMs);
}
pntsMs = lnMSSort.orderPoints(pntsMs);

Point3d arPtDimLine[0];
for(int i=0; i<(pntsMs.length() - 1);i++){
	Point3d ptThis = pntsMs[i];
	Point3d ptNext = pntsMs[i+1];
	if(i==0){
		arPtDimLine.append(ptThis);
	}
	double dBetweenPoints = (ptNext - ptThis).length();
	if( dBetweenPoints > dEps ){
		arPtDimLine.append(ptNext);
	}
}
pntsMs = arPtDimLine;

if( pntsMs.length() < 2 ){
	return;
}

Dim dim(lnMs,pntsMs,"<>","{<>}",nDimStyleDelta,nDimStyleCum); // def in MS
dim.transformBy(ms2ps); // transfrom the dim from MS to PS
dim.setReadDirection(-_XW + _YW);
dim.setDeltaOnTop(nDeltaOnTop);
dp.draw(dim); 






































#End
#BeginThumbnail







#End
