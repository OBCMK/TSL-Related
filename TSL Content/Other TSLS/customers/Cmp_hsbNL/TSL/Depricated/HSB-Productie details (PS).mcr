#Version 7
#BeginDescription


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2006 by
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
* Revised: Anno Sportel 060707 (v1.0)
* Change: First revision
*
* Revised: Anno Sportel 061025 (v1.1)
* Change: Alphabetic order
*
* Revised: Anno Sportel 061031 (v1.2)
* Change: Spacing between vp, Don't draw outside vp
*
* Revised: Anno Sportel 061031 (v1.3)
* Change: Filter dumies, place posnum's
*
* Revised: Anno Sportel 061031 (v1.4)
* Change: Add description under detail name
*
* Revised: Anno Sportel 061031 (v1.5)
* Change: Place posnum in center of section of beam.
*
*/

//--------------------------------------------------------------------------------------------------------------------------------------------------------
//                                                                                   Properties
//
PropString sDimStyle(0, _DimStyles, T("Dimension style"));
PropDouble dScaleFactor(0, 1, T("Schale factor"));

PropDouble dBetweenDetH(1,U(100),T("Distance to next detail (horizontal)"));
PropDouble dBetweenDetV(2,U(100),T("Distance to next detail (vertical)")); 

PropDouble dBetweenVpH(3,U(10),T("Distance to next viewport (horizontal)"));
PropDouble dBetweenVpV(4,U(10),T("Distance to next viewport (vertical)")); 

PropInt nNrOfColumns(0, 3, T("Number of columns"));
PropInt nNrOfRows(1, 3, T("Number of rows"));

PropString sShowOnlyThoseDetails(1,"", T("Show only those details (; seperated list)"));
String sOnlyThoseDet = sShowOnlyThoseDetails+";";
String arSShowOnlyThoseDetails[0];
int nIndex = 0;
int nPositionInString = 0;
while( nPositionInString < sOnlyThoseDet.length() ){
	String sTokenDetail = sOnlyThoseDet.token(nIndex);
	nIndex++;
	
	if( sTokenDetail.length() == 0 ){
		nPositionInString++;
		continue;
	}
	nPositionInString = sOnlyThoseDet.find(sTokenDetail,0);
	
	arSShowOnlyThoseDetails.append(sTokenDetail);
}

PropString sHideThoseDetails(2,"", T("Hide those details (; seperated list)"));
String sHideThoseDet = sHideThoseDetails+";";
String arSHideThoseDetails[0];
nIndex = 0;
nPositionInString = 0;
while( nPositionInString < sHideThoseDet.length() ){
	String sTokenDetail = sHideThoseDet.token(nIndex);
	nIndex++;
	
	if( sTokenDetail.length() == 0 ){
		nPositionInString++;
		continue;
	}
	nPositionInString = sHideThoseDet.find(sTokenDetail,0);
	
	arSHideThoseDetails.append(sTokenDetail);
}

String arSDrawMode[] = {T("Only the lines"), T("As a shell"), T("Filled")};
int arNDrawMode[] = {_kDrawAsCurves, _kDrawAsShell, _kDrawFilled};
PropString sDrawMode(3, arSDrawMode, T("Draw mode"));
int nDrawMode = arNDrawMode[arSDrawMode.find(sDrawMode,0)];
//--------------------------------------------------------------------------------------------------------------------------------------------------------
//                                                                                     Insert
if( _bOnInsert ){
	_Viewport.append(getViewport(T("Select a viewport")));
	_Pt0 = getPoint(T("Select a point for first detail"));
	
	showDialogOnce("_Default");
	return;
}

if( _Viewport.length()==0 ){eraseInstance();return;}
Viewport vp = _Viewport[0];

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

//if( arSHideThoseDetails.length() > 0 && arSShowOnlyThoseDetails.length() > 0 ){
//	reportWarning(T("Only one of those filters can be used!"));
//}

Element el = vp.element();
GenBeam arGBm[] = el.genBeam();

double dHEl;
for( int i=-5;i<6;i++ ){
	dHEl += el.zone(i).dH();
}

Display dp(7);
dp.dimStyle(sDimStyle,dScaleFactor);

Display dpSection(-1);

Vector3d vSection;
Point3d ptSection;

String arSDrawnDetails[0];

TslInst arTslInst[] = el.tslInst();
TslInst arValidTslInst[0];
String arSDetailName[0];

for( int i=0;i<arTslInst.length();i++ ){
	TslInst tsl = arTslInst[i];
		
	if( tsl.scriptName() == "HSB-Productie details (MS)" ){
		arValidTslInst.append(tsl);
		arSDetailName.append(tsl.propString(0));
	}
}

//Time to sort
TslInst tslSort;
String sSort;
for(int s1=1;s1<arSDetailName.length();s1++){
	int s11 = s1;
	for(int s2=s1-1;s2>=0;s2--){
		int bSort = arSDetailName[s11] < arSDetailName[s2];
		if( bSort ){
			sSort = arSDetailName[s2];	arSDetailName[s2] = arSDetailName[s11];	arSDetailName[s11] = sSort;
			
			tslSort = arValidTslInst[s2];	arValidTslInst[s2] = arValidTslInst[s11];		arValidTslInst[s11] = tslSort;

			s11=s2;
		}
	}
}

for( int i=0;i<arValidTslInst.length();i++ ){
	TslInst tsl = arValidTslInst[i];

	String sDetailName = tsl.propString(0);
	String sDetailDescription = tsl.propString(1);
	if( arSHideThoseDetails.find(sDetailName) != -1 ){
		//Skip this detail
		continue;
	}
	
	if( arSShowOnlyThoseDetails.length() > 0 ){
		if( arSShowOnlyThoseDetails.find(sDetailName) == -1 ){
			//Skip this detail
			continue;
		}
	}
		
	double dSizeSection = tsl.propDouble(0);
	if( arSDrawnDetails.find(sDetailName) ==  -1 ){
		Map mapTsl = tsl.map();
		if( mapTsl.hasVector3d("vSection") ){
			vSection = mapTsl.getVector3d("vSection");
			ptSection = tsl.ptOrg();
		}
		else{
			reportWarning(T("No vector set"));
			return;
		}
		vSection.normalize();
			
		int nNrOfDetailsDrawn = arSDrawnDetails.length();
		int nIndexRow = int(nNrOfDetailsDrawn/nNrOfColumns);
		if( nIndexRow >= nNrOfRows ){
			reportWarning(T("\nNot all details are placed! Increase the amount of rows and/or columns!"));
			return;
		}
		int nIndexColumn = nNrOfDetailsDrawn;
		if( nNrOfDetailsDrawn >= nNrOfColumns ){
			double dIndex = ((1.0*nNrOfDetailsDrawn)/(1.0*nNrOfColumns) - int(nNrOfDetailsDrawn/nNrOfColumns));
			nIndexColumn = dIndex*nNrOfColumns + U(0.0001);
		}
		
		Point3d ptThisDetail = _Pt0 + _XW * nIndexColumn * (dBetweenDetH + dBetweenVpH) - _YW * nIndexRow * (dBetweenDetV + dBetweenVpV);
		double dTextHeight = dp.textHeightForStyle(sDetailName, sDimStyle);
		dp.draw( sDetailName, ptThisDetail + (_XW - _YW) * .25 * dTextHeight, _XW, _YW, 1, -1);
		dp.draw( sDetailDescription, ptThisDetail + (_XW - _YW) * .25 * dTextHeight, _XW, _YW, 1, -3.5);
		PLine plRect(_ZW);
		plRect.addVertex(ptThisDetail);
		plRect.addVertex(ptThisDetail - _YW * dBetweenDetV);
		plRect.addVertex(ptThisDetail - _YW * dBetweenDetV + _XW * dBetweenDetH);
		plRect.addVertex(ptThisDetail + _XW * dBetweenDetH);
		plRect.close();
		dp.draw(plRect);
			
		Body bdOutsideSection(ptSection, vSection, el.vecZ().crossProduct(vSection), el.vecZ(), U(25000), U(25000), U(25000));
		double dSectionY = dSizeSection;
		double dSectionZ = 2 * dHEl;
		if( (dBetweenDetH * dScaleFactor) < dSectionY ){
			dSectionY = dBetweenDetH * dScaleFactor;
		}
		if( (dBetweenDetV * dScaleFactor) < dSectionZ ){
			dSectionZ = dBetweenDetV * dScaleFactor;
		}
		Body bdSection(ptSection, vSection, el.vecZ().crossProduct(vSection), el.vecZ(), U(25001), dSectionY, dSectionZ);
		bdOutsideSection.subPart(bdSection);
			
		Point3d ptCenter = ptThisDetail + .5 * (_XW * dBetweenDetH - _YW * dBetweenDetV);
		CoordSys csMs2Ps;
		csMs2Ps.setToAlignCoordSys(ptSection, el.vecZ().crossProduct(vSection), el.vecZ(), vSection, ptCenter, _XW/dScaleFactor, _YW/dScaleFactor, _ZW/dScaleFactor);
			
		for( int j=0;j<arGBm.length();j++ ){
			GenBeam gBm = arGBm[j];
			if( gBm.bIsDummy() )continue;
			
			Body bdGBm = gBm.realBody();
			bdGBm.subPart(bdOutsideSection);
			
			PlaneProfile ppSection = bdGBm.getSlice(Plane(ptSection, vSection));
			
			PLine arPlSection[] = ppSection.allRings();
			int arBPlIsOpening[] = ppSection.ringIsOpening();
			
			Body bdSection;
			for( int k=0;k<arPlSection.length();k++ ){
				PLine pl = arPlSection[k];
				if( !arBPlIsOpening[k] ){
					bdSection.addPart(Body(pl, vSection));
					break;
				}
			}
			
			ppSection.transformBy(csMs2Ps);
			
			if( (ppSection.allRings()).length() < 1 ){
				continue;
			}
			if( ((Beam)gBm).bIsValid() ){
				Point3d ptCenterBody = bdSection.ptCen();
				ptCenterBody.transformBy(csMs2Ps);
				dp.draw(gBm.posnum(), ptCenterBody, _XW, _YW, 0, 0);
			}
			
			dpSection.color(gBm.color());
			dpSection.draw(ppSection, nDrawMode);				
		}
				
		//Add detail to list of drawn details.
		arSDrawnDetails.append(sDetailName);
	}
}
			


#End
#BeginThumbnail


#End
