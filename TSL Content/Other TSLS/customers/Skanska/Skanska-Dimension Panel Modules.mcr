#Version 7
#BeginDescription
Modified by: Anno Sportel (as@hsb-cad.com)
date:30.11.2007
version 1.1



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2007 by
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
* date:2007 
* version 1.1: Initial version
* date: 30.11.2007
* version 1.1: Arrow side of element is changed
*
*/

double dEps = U(0.001, "mm");

PropDouble dOffset(0, U(200), T("Offset from dimline"));

//Used to set the side of the text.
String sArDeltaOnTop[]={T("Above"),T("Below")};
int nArDeltaOnTop[]={TRUE,FALSE};
PropString sDeltaOnTop(0,sArDeltaOnTop,T("Side of delta dimensioning"),0);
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
PropString sDimLayout(1,sArDimLayout,T("Dimension layout"));
int nArDimLayoutDelta[] = {_kDimPerp, _kDimPar,_kDimNone,_kDimNone,_kDimPerp,_kDimPar,_kDimPar,_kDimPerp};
int nArDimLayoutCum[] = {_kDimNone,_kDimNone,_kDimPerp, _kDimPar,_kDimPerp,_kDimPar,_kDimPerp,_kDimPar};
int nDimLayoutDelta = nArDimLayoutDelta[sArDimLayout.find(sDimLayout,0)];
int nDimLayoutCum = nArDimLayoutCum[sArDimLayout.find(sDimLayout,0)];

//Used to set the dimensioning layout.
PropString sDimStyle(2,_DimStyles,T("Dimension style"),0);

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


Vector3d vxps = vx; vxps.transformBy(ms2ps);
Vector3d vyps = vy; vyps.transformBy(ms2ps);
Vector3d vzps = vz; vzps.transformBy(ms2ps);


Display dp(1);
dp.dimStyle(sDimStyle, ps2ms.scale());

//Debug - Preview zones that are important for this tsl.
if( _bOnDebug ){
	int arNValidZones[] = {0,-1};
	GenBeam arGBm[] = el.genBeam();
	Display dp(-1);
	for( int i=0;i<arGBm.length();i++ ){
		GenBeam gBm = arGBm[i];
		if( arNValidZones.find(gBm.myZoneIndex()) != -1 ){
			dp.color(gBm.color());
			dp.draw(gBm.realBody());
		}
	}
}

//Line to sort the points allong.
Line lnX(el.ptOrg(),vx);

//List of sheeting
Sheet arSh[] = el.sheet();

//List of arrays to store the module information in.
String arSModuleName[0];
Body arBdModule[0];
Point3d arPtModuleLeft[0];
Point3d arPtModuleRight[0];
double arDModuleWidth[0];
int arBModuleIsOpening[0];
int arNNrOfSheets[0];

//Create bodies of modules and put them in an array
for( int i=0;i<arSh.length();i++ ){
	Sheet sh = arSh[i];
	int nZoneIndex = sh.myZoneIndex();
	String sModuleName = sh.module();
	
	if( sModuleName == "" )continue;
	
	Body bdSh = sh.envelopeBody();
	
	int nModuleIndex = arSModuleName.find(sModuleName);
	if( nModuleIndex != -1 ){
		Point3d arPtModule[] = arBdModule[nModuleIndex].allVertices();
		arPtModule = lnX.orderPoints(arPtModule);
		
		if( arPtModule.length() == 0 )return;
		Point3d ptMin = arPtModule[0];
		Point3d ptMax = arPtModule[arPtModule.length() - 1];
		if( nZoneIndex == 4 ){
			if( (vx.dotProduct(ptMin - sh.ptCen()) * vx.dotProduct(ptMax - sh.ptCen())) > 0 ){
				arNNrOfSheets[nModuleIndex]++;
			}
		}
		arBdModule[nModuleIndex].addPart(bdSh);
	}
	else{
		if( nZoneIndex == 4 ){
			arNNrOfSheets.append(1);
		}
		else{
			arNNrOfSheets.append(0);
		}
		arSModuleName.append(sModuleName);
		arBdModule.append(bdSh);
	}	
}

//Store left and right points of the modules in an array. Calculate the width from it and put that in an array too.
for( int i=0;i<arBdModule.length();i++ ){
	Point3d arPtBd[] = arBdModule[i].allVertices();
	
	arPtBd = lnX.orderPoints(arPtBd);
	
	if( arPtBd.length() < 2 ){
		eraseInstance();
		return;
	}
	
	arPtModuleLeft.append(arPtBd[0]);
	arPtModuleRight.append(arPtBd[arPtBd.length() - 1]);
	
	arDModuleWidth.append( abs(vx.dotProduct(arPtBd[0] - arPtBd[arPtBd.length() - 1])) );
}

//Sort Modules
String sSort;
Body bdSort;
Point3d ptSort;
double dSort;
int nSort;
for(int s1=1;s1<arSModuleName.length();s1++){
	int s11 = s1;
	for(int s2=s1-1;s2>=0;s2--){
		if( vx.dotProduct(arPtModuleLeft[s11] - arPtModuleLeft[s2]) < 0 ){
			sSort = arSModuleName[s2];		arSModuleName[s2] = arSModuleName[s11];		arSModuleName[s11] = sSort;
			bdSort = arBdModule[s2];			arBdModule[s2] = arBdModule[s11];				arBdModule[s11] = bdSort;
			ptSort = arPtModuleLeft[s2];		arPtModuleLeft[s2] = arPtModuleLeft[s11];			arPtModuleLeft[s11] = ptSort;
			ptSort = arPtModuleRight[s2];		arPtModuleRight[s2] = arPtModuleRight[s11];		arPtModuleRight[s11] = ptSort;
			dSort = arDModuleWidth[s2];		arDModuleWidth[s2] = arDModuleWidth[s11];		arDModuleWidth[s11] = dSort;
			nSort = arNNrOfSheets[s2];		arNNrOfSheets[s2] = arNNrOfSheets[s11];		arNNrOfSheets[s11] = nSort;
			
			s11=s2;
		}
	}
}

for( int i=0;i<arPtModuleLeft.length();i++ ){
	Point3d ptModuleLeft = arPtModuleLeft[i];
	Point3d ptModuleRight = arPtModuleRight[i];
	int nNrOfSheets = arNNrOfSheets[i];
	
	Point3d arPtDim[0];
	arPtDim.append(ptModuleLeft);
	arPtDim.append(ptModuleRight);

	Point3d ptStartDimLine = el.ptOrg() - vy * dOffset;
	DimLine dimLine(ptStartDimLine, vx, vy);
	Dim dim(dimLine, arPtDim, nNrOfSheets, "{<>}", nDimLayoutDelta, nDimLayoutCum);
	dim.setReadDirection(-vx+vy);
	dim.transformBy(ms2ps);
	dim.setDeltaOnTop(nDeltaOnTop);
	dp.draw(dim);
}





#End
#BeginThumbnail




#End
