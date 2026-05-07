#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
06.02.2009  -  version 1.3

Deze tsl plaatst op de aangegeven hart op hart afstanden ankers langs de geselecteerde elementen.

Na het plaatsen is elk anker op zich handmatig te verplaatsen of van type te veranderen.


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 3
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
* date: 2008
* version 1.0: 	Pilot version
* date: 10.12.2008
* version 1.1: 	Ignore side if centre spacing equals 0
* date: 05.02.2009
* version 1.2: 	Add bmCode filter
* date: 06.02.2009
* version 1.3: 	Add offset vector to satelite tsl
*
*/



PropDouble dCentreSpTop(0, U(1000), T("Centre spacing top"));
PropString sTypeTop(0, "a", T("Type top"));
PropDouble dCentreSpBottom(1, U(1000), T("Centre spacing bottom"));
PropString sTypeBottom(1, "a", T("Type bottom"));
PropDouble dCentreSpLeft(2, U(1400), T("Centre spacing left"));
PropString sTypeLeft(2, "a", T("Type left"));
PropDouble dCentreSpRight(3, U(1400), T("Centre spacing right"));
PropString sTypeRight(3, "a", T("Type right"));

double dMinEdge = U(50);
PropDouble dOffset(4, U(50), T("|Offset|"));

PropString sDimStyle(4, _DimStyles, T("Dimension style"));

// filter beams with beamcode
PropString sFilterBC(5,"",T("Filter beams with beamcode"));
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

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	showDialogOnce("|_Default|");
	PrEntity ssE(T("Select one or more elements"), ElementWallSF());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
		
	return;
}

if( _Element.length() == 0 ){
	reportMessage(T("No elements selected"));
	eraseInstance();
	return;
}

String strScriptName = "VL-Anker"; // name of the script  	
Vector3d vecUcsX(1,0,0);  	
Vector3d vecUcsY(0,1,0);  	

Beam lstBeams[0];  	
Element lstElements[0];  	
Point3d lstPoints[0];  	

int lstPropInt[0];  	
double lstPropDouble[0];
lstPropDouble.setLength(0);
lstPropDouble.append(dOffset);
String lstPropString[0];
		
for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
	CoordSys csEl = el.coordSys();
	_Pt0 = csEl.ptOrg();
	Vector3d vx = csEl.vecX();
	Vector3d vy = csEl.vecY();
	Vector3d vz = csEl.vecZ();

	Beam arBmTmp[] = el.beam();
	Beam arBm[0];
	for(int i=0;i<arBmTmp.length();i++){
		Beam bmTmp = arBmTmp[i];
		if( bmTmp.bIsDummy() || arSFBC.find(bmTmp.name("beamcode").token(0)) != -1)continue;
		
		arBm.append(bmTmp);
	}
	

	TslInst arTsl[] = el.tslInst();
	for( int i=0;i<arTsl.length();i++ ){
		TslInst tsl = arTsl[i];
		if( tsl.scriptName() == strScriptName ){
			tsl.dbErase();
		}
	}

	int arNBmTypeTop[] = {
		_kSFTopPlate,
		_kTopPlate
	};

	int arNBmTypeBottom[] = {
		_kSFBottomPlate
	};

	int arNBmTypeLeft[] = {
		_kSFStudLeft
	};

	int arNBmTypeRight[] = {
		_kSFStudRight
	};

	Beam arBmTop[0];
	Beam arBmBottom[0];
	Beam arBmLeft[0];
	Beam arBmRight[0];
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		int nBmType = bm.type();
		
		if( arNBmTypeTop.find(nBmType) != -1 ){
			bm.realBody().vis(1);
			arBmTop.append(bm);
			continue;
		}
		
		if( arNBmTypeBottom.find(nBmType) != -1 ){
			bm.realBody().vis(2);
			arBmBottom.append(bm);
			continue;
		}
	
		if( arNBmTypeLeft.find(nBmType) != -1 ){
			bm.realBody().vis(3);
			arBmLeft.append(bm);
			continue;
		}
	
		if( arNBmTypeRight.find(nBmType) != -1 ){
			bm.realBody().vis(4);
			arBmRight.append(bm);
			continue;
		}	
	}
	
	//place anchors
	//Top
	if( dCentreSpTop > 0 ){
		arBmTop = vy.filterBeamsPerpendicularSort(arBmTop);
		for( int i=0;i<arBmTop.length();i++ ){
			Beam bm = arBmTop[i];
			double dCentreSp = dCentreSpTop;
			
			double dBmL = bm.solidLength();
			double dValidLength = dBmL - 2 * dMinEdge;
				
			int nNrOfAnchors = int(dValidLength/dCentreSp);
			
			Point3d ptFirst = bm.ptCenSolid() - bm.vecX() * .5 * (dValidLength - (dValidLength - nNrOfAnchors * dCentreSp));
			
			for( int j=0;j<=nNrOfAnchors;j++ ){
				Point3d ptAnchor = ptFirst + bm.vecX() * j * dCentreSp;
				ptAnchor.vis(j);
				
				lstPoints.setLength(0);
				lstPoints.append(ptAnchor);
				lstBeams.setLength(0);
				lstBeams.append(bm);
				lstPropString.setLength(0);
				lstPropString.append(sTypeTop);
				lstPropString.append(sDimStyle);
				Map mapTsl;
				mapTsl.setVector3d("Offset", vy);
				
				TslInst tsl;
				tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl ); // create new instance  
			}
		}
	}
	//Bottom
	arBmBottom = vy.filterBeamsPerpendicularSort(arBmBottom);
	if( arBmBottom.length() > 0 && dCentreSpBottom > 0 ){
		Beam bm = arBmBottom[0];
		double dCentreSp = dCentreSpBottom;
		
		double dBmL = bm.solidLength();
		double dValidLength = dBmL - 2 * dMinEdge;
			
		int nNrOfAnchors = int(dValidLength/dCentreSp);
		
		Point3d ptFirst = bm.ptCenSolid() - bm.vecX() * .5 * (dValidLength - (dValidLength - nNrOfAnchors * dCentreSp));
		
		for( int i=0;i<=nNrOfAnchors;i++ ){
			Point3d ptAnchor = ptFirst + bm.vecX() * i * dCentreSp;
			ptAnchor.vis(i);
			
			lstPoints.setLength(0);
			lstPoints.append(ptAnchor);
			lstBeams.setLength(0);
			lstBeams.append(bm);
			lstPropString.setLength(0);
			lstPropString.append(sTypeBottom);
			lstPropString.append(sDimStyle);
			Map mapTsl;
			mapTsl.setVector3d("Offset", -vy);
			
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl ); // create new instance  
		}
	}
	//Left
	arBmLeft = vx.filterBeamsPerpendicularSort(arBmLeft);
	if( arBmLeft.length() > 0 && dCentreSpLeft > 0 ){
		Beam bm = arBmLeft[0];
		double dCentreSp = dCentreSpLeft;
		
		double dBmL = bm.solidLength();
		double dValidLength = dBmL - 2 * dMinEdge;
			
		int nNrOfAnchors = int(dValidLength/dCentreSp);
		
		Point3d ptFirst = bm.ptCenSolid() - bm.vecX() * .5 * (dValidLength - (dValidLength - nNrOfAnchors * dCentreSp));
		
		for( int i=0;i<=nNrOfAnchors;i++ ){
			Point3d ptAnchor = ptFirst + bm.vecX() * i * dCentreSp;
			ptAnchor.vis(i);
			
			lstPoints.setLength(0);
			lstPoints.append(ptAnchor);
			lstBeams.setLength(0);
			lstBeams.append(bm);
			lstPropString.setLength(0);
			lstPropString.append(sTypeLeft);
			lstPropString.append(sDimStyle);
			Map mapTsl;
			mapTsl.setVector3d("Offset", -vx);
			
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl ); // create new instance  
		}
	}
	//Right
	arBmRight = vx.filterBeamsPerpendicularSort(arBmRight);
	if( arBmRight.length() > 0 && dCentreSpRight > 0 ){
		Beam bm = arBmRight[arBmRight.length()  - 1];
		double dCentreSp = dCentreSpRight;
		
		double dBmL = bm.solidLength();
		double dValidLength = dBmL - 2 * dMinEdge;
			
		int nNrOfAnchors = int(dValidLength/dCentreSp);
		
		Point3d ptFirst = bm.ptCenSolid() - bm.vecX() * .5 * (dValidLength - (dValidLength - nNrOfAnchors * dCentreSp));
		
		for( int i=0;i<=nNrOfAnchors;i++ ){
			Point3d ptAnchor = ptFirst + bm.vecX() * i * dCentreSp;
			ptAnchor.vis(i);
			
			lstPoints.setLength(0);
			lstPoints.append(ptAnchor);
			lstBeams.setLength(0);
			lstBeams.append(bm);
			lstPropString.setLength(0);
			lstPropString.append(sTypeRight);
			lstPropString.append(sDimStyle);
			Map mapTsl;
			mapTsl.setVector3d("Offset", vx);
			
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl ); // create new instance  
		}
	}
}

eraseInstance();



#End
#BeginThumbnail



#End
