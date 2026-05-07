#Version 8
#BeginDescription
Modified by: Anno Sportel (as@hsb-cad.com)
date: 02.10.2008
version 1.2

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 1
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
* date: 10.09.2008
* version 1.0: Initial version
* date: 18.09.2008
* version 1.1: Set text position added
* date: 02.10.2008
* version 1.2: Forcing of beamside added
*			     Beamnumber + elementnumber
* 			     Mark supporting beams on rafters
*
*/

String arSYesNo[] = {T("|Yes|"), T("|No|")};
int arNYesNo[] = {_kYes, _kNo};

PropString sDrawPosNum	(0, arSYesNo	, T("|Draw position number with marking|"),1);
PropString sMarkingAsText	(1, arSYesNo	, T("|Marking as text|"),1);
PropString sDrawBmNum		(2, arSYesNo	, T("|Draw Beamnumber on center|"),1);
PropString sForceTop			(3, arSYesNo	, T("|Force Side 4 to be top|"),1);
PropDouble dMinLength		(3, 4500		, T("|Min length for forcing Side 4 to be top|"));
PropString sFilterBC			(4, ""			, T("Filter beams with beamcode"));

int bDrawPosNum		= arNYesNo[arSYesNo.find(sDrawPosNum,0)];
int bMarkingAsText	= arNYesNo[arSYesNo.find(sMarkingAsText,1)];
int bDrawBmNum		= arNYesNo[arSYesNo.find(sDrawBmNum,0)];
int bForceTop			= arNYesNo[arSYesNo.find(sForceTop,0)];

// filter beams with beamcode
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

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){eraseInstance(); return;}
	
	showDialog();
	
	PrEntity ssE(T("Select a set of elements"), Element());
	
	if( ssE.go() ){
		Element arSelectedElement[] = ssE.elementSet();
		
		String strScriptName = "SW-Marking"; // name of the script
		Vector3d vecUcsX(1,0,0);
		Vector3d vecUcsY(0,1,0);
		Beam lstBeams[0];
		Element lstElements[1];
		
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		lstPropString.append(sDrawPosNum);
		lstPropString.append(sMarkingAsText);
		
		for( int e=0;e<arSelectedElement.length();e++ ){
			Element el = arSelectedElement[e];
			lstElements[0] = el;
			
			TslInst arTsl[] = el.tslInst();
			for( int i=0;i<arTsl.length();i++ ){
				TslInst tsl = arTsl[i];
				if( tsl.scriptName() == strScriptName ){
					tsl.dbErase();
				}
			}
			
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString);
		}
	}
	return;
}


if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

Element el = _Element[0];
_Pt0 = el.ptOrg();
CoordSys csEl = el.coordSys();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();

Beam arBm[] = el.beam();
Beam arBmSupporting[0];
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];//Male beam
	Element elBm = bm.element();
	String strEl = elBm.number();

	if( bDrawBmNum ){
		if ( arSFBC.find(bm.name("beamcode").token(0)) == -1) {
			Mark mrkPosNum(bm.ptCen(), bm.vecD(-vzEl), "<MYPOS>" + " \ " + strEl );
			mrkPosNum.suppressLine();
			bm.addTool(mrkPosNum);
		}
	}
	if( vzEl.dotProduct(el.ptOrg() - bm.ptCen()) > el.zone(0).dH() ){
		arBmSupporting.append(bm);
	}

	//Beam arBmCapsuleIntersect[] = bm.filterBeamsCapsuleIntersect(arBm);
	Beam arBmT[] = bm.filterBeamsTConnection(arBm, U(1), TRUE);
	//bm.realBody().vis(1);
	//bm.vecX().vis(bm.ptCen(), 1);
	//bm.vecY().vis(bm.ptCen(), 3);
	//bm.vecZ().vis(bm.ptCen(), 150);

	for( int j=0;j<arBmT.length();j++ ){
		Beam bmT = arBmT[j];
		//bmT.realBody().vis(2);
		//bmT.vecX().vis(bmT.ptCen(), 1);
		//bmT.vecY().vis(bmT.ptCen(), 3);
		//bmT.vecZ().vis(bmT.ptCen(), 150);

		int bIsValidMark = TRUE;
		//Vector3d v1 = bmT.vecY();v1.vis(bmT.ptCen(),1);
		if( bm.vecX().isPerpendicularTo(bmT.vecX()) ){
			if( !bm.vecD(vzEl).isParallelTo(bmT.vecD(vzEl)) && !bm.vecD(vzEl).isParallelTo(vzEl) ){
				bIsValidMark = FALSE;
			}
		} else {	//beams NOT perpendicular
			if( !bm.vecD(vzEl).isParallelTo(bmT.vecD(vzEl)) ){
				bIsValidMark = FALSE;
			}
		}
		
		if( bIsValidMark ){
			Vector3d vy = vzEl.crossProduct(bm.vecX());
						
			Vector3d vNormal = bmT.vecD(bm.vecX());
			Line lnBmX(bm.ptCen(), bm.vecX());
			
			Point3d ptIntersect = lnBmX.intersect(Plane(bmT.ptCen(), vNormal),0);
			if( vNormal.dotProduct(bm.ptCen() - ptIntersect) < 0 ){
				vNormal = -vNormal;
			}
			Vector3d vNormalMark = vNormal;
			double d=abs(vNormal.dotProduct(bm.vecX()));
			if( 	abs(vNormal.dotProduct(bm.vecX())) < .99 && abs( bmT.vecZ().dotProduct(bm.vecX()) * bmT.vecY().dotProduct(bm.vecX()) ) > .01 ){
				Point3d ptPnY = ptIntersect - bmT.vecY() * .5 * bmT.dD(bmT.vecY());
				if( bmT.vecY().dotProduct(ptIntersect - bm.ptCen()) < 0 ){
					ptPnY = ptIntersect + bmT.vecY() * .5 * bmT.dD(bmT.vecY());
				}
				Point3d ptIntersectY = lnBmX.intersect(Plane(ptPnY, bmT.vecY()),0);
				Point3d ptPnZ = ptIntersect - bmT.vecZ() * .5 * bmT.dD(bmT.vecZ());
				if( bmT.vecZ().dotProduct(ptIntersect - bm.ptCen()) < 0 ){
					ptPnZ = ptIntersect + bmT.vecZ() * .5 * bmT.dD(bmT.vecZ());
				}
				Point3d ptIntersectZ = lnBmX.intersect(Plane(ptPnZ, bmT.vecZ()),0);
								
				if( vNormal.dotProduct(ptIntersectZ - ptIntersectY) < 0 ){
					vNormalMark = bmT.vecY();
				}
				else{
					vNormalMark = bmT.vecZ();
				}
			}
			
			if( vNormal.dotProduct(vNormalMark) < 0 ){
				vNormalMark = -vNormalMark;
			}

			Plane pnMark(bmT.ptCen() + vNormalMark * .5 * bmT.dD(vNormalMark), vNormalMark);
			Point3d ptMark1 = bm.ptCen() - vy * 0.5 * bm.dD(vy);
			Point3d ptMark2 = bm.ptCen() + vy * 0.5 * bm.dD(vy);
			Line lnMark1(ptMark1, bm.vecX());
			Line lnMark2(ptMark2, bm.vecX());

			//reportNotice("\nElement: "+el.code()+el.number());
			//reportNotice(T("\nNo intersection found for bm: ")+bm.posnum()+T(" & bm: ")+bmT.posnum());

			ptMark1 = lnMark1.intersect(pnMark,0);
			ptMark2 = lnMark2.intersect(pnMark,0);
			
			vNormal = bmT.vecD(-vzEl);
			String sPosNum = "";
			if( bDrawPosNum ){ sPosNum = bm.posnum(); }
			
			if( bMarkingAsText ){
				LineSeg ls(ptMark1,ptMark2);
				Mark markTxt( ls.ptMid(), vNormal, sPosNum);
				markTxt.suppressLine();
				//markTxt.setTextPosition(0, 0, 4);
				bmT.addTool(markTxt);

				Mark markLeft(ptMark1, vNormal, "|");
				markLeft.suppressLine();
				//markLeft.setTextPosition(0, 0, 4);
				bmT.addTool(markLeft);

				Mark markRight(ptMark2, vNormal, "|");
				markRight.suppressLine();
				//markRight.setTextPosition(0, 0, 4);
				bmT.addTool(markRight);
			} else {
				Mark mrk(ptMark1, ptMark2, vNormal, sPosNum);
				//mrk.setTextPosition(0, 0, 4);
				bmT.addTool(mrk);
			}
		}
	}
	if ( bm.dL() > dMinLength && bForceTop == TRUE && bDrawBmNum == FALSE) {
		Mark markDot(bm.ptCen(), bm.vecX() , ".");
		markDot.suppressLine();
		markDot.setTextPosition(0, 0, 4);
		bm.addTool(markDot);	
	}
}

for( int i=0;i<arBmSupporting.length();i++ ){
	Beam bm = arBmSupporting[i];//Male beam
	
	Vector3d vxBm = bm.vecX();
	Vector3d vPerp = vzEl.crossProduct(vxBm);
	
	Point3d ptMark1 = bm.ptCen() + vPerp * .5 * bm.dD(vPerp);
	Point3d ptMark2 = bm.ptCen() - vPerp * .5 * bm.dD(vPerp);
		
	Beam arBmToMark[] = bm.filterBeamsCapsuleIntersect(arBm);
	for( int j=0;j<arBmToMark.length();j++ ){
		Beam bmToMark = arBmToMark[j];
		if ( bm.handle() != bmToMark.handle() ) {
			if ( arSFBC.find(bmToMark.name("beamcode").token(0)) == -1) {
				Vector3d vNormal = bmToMark.vecD(-vzEl);
				String sPosNum = "";
				if( bDrawPosNum ){ sPosNum = bm.posnum(); }
			
				if( bMarkingAsText ){
					LineSeg ls(ptMark1,ptMark2);
					Mark markTxt( ls.ptMid(), vNormal, sPosNum);
					markTxt.suppressLine();
					//markTxt.setTextPosition(0, 0, 4);
					bmToMark.addTool(markTxt);

					Mark markLeft(ptMark1, vNormal, "|");
					markLeft.suppressLine();
					//markLeft.setTextPosition(0, 0, 4);
					bmToMark.addTool(markLeft);

					Mark markRight(ptMark2, vNormal, "|");
					markRight.suppressLine();
					//markRight.setTextPosition(0, 0, 4);
					bmToMark.addTool(markRight);
				} else {
					Mark mrk(ptMark1, ptMark2, vNormal, sPosNum);
					//mrk.setTextPosition(0, 0, 4);
					bmToMark.addTool(mrk);
				}
			}
		}
	}
}

assignToElementGroup(el, TRUE, 0, 'T');











#End
#BeginThumbnail












#End
