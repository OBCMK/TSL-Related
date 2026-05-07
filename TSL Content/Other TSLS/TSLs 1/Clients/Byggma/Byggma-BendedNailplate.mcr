#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
03.02.2009  -  version 1.1



#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2009 by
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
* date: 03.02.2009
* version 1.0: 	Pilot version
* version 1.1: 	Also swap mp2-vecX if needed
*
*/

//Script uses mm
double dEps = U(.1,"mm");

String arSArticleNumbers[0];						double arDWidth1[0];			double arDWidth2[0];			double arDHeight[0];
arSArticleNumbers.append("270-70/110");		arDWidth1.append(U(110));		arDWidth2.append(U(70));		arDHeight.append(U(270));
arSArticleNumbers.append("180-70/110");		arDWidth1.append(U(110));		arDWidth2.append(U(70));		arDHeight.append(U(180));
arSArticleNumbers.append("140-50/90");		arDWidth1.append(U(90));		arDWidth2.append(U(50));		arDHeight.append(U(140));

PropString sArticleNumber(0, arSArticleNumbers, T("|Articlenumber|"));

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if( _bOnInsert ){
	if( _kExecuteKey == "" )
		showDialog();
	
	PrEntity ssE(T("Select first beam"), Beam());
	if( ssE.go() ){
		Beam arBmMale[] = ssE.beamSet();
		Beam bmFemale = getBeam(T("Select second beam"));
		
		String strScriptName = "Byggma-BendedNailplate"; // name of the script
		Vector3d vecUcsX(1,0,0);
		Vector3d vecUcsY(0,1,0);
		Beam lstBeams[2];
		
		lstBeams[1] = bmFemale;
		Element lstElements[0];
		
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		Map mapTsl;
		mapTsl.setInt("MasterToSatellite", TRUE);
		setCatalogFromPropValues("MasterToSatellite");
		
		for( int i=0;i<arBmMale.length();i++ ){
			Beam bmMale = arBmMale[i];
			
			lstBeams[0] = bmMale;
			
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
		}
	}
	
	eraseInstance();
	return;
}

if( _Map.hasInt("MasterToSatellite") ){
	int bMasterToSatellite = _Map.getInt("MasterToSatellite");
	if( bMasterToSatellite ){
		int bPropertiesSet = _ThisInst.setPropValuesFromCatalog("MasterToSatellite");
		_Map.removeAt("MasterToSatellite", TRUE);
	}
}

double dWidth1 = arDWidth1[arSArticleNumbers.find(sArticleNumber)];
double dWidth2 = arDWidth2[arSArticleNumbers.find(sArticleNumber)];
double dHeight = arDHeight[arSArticleNumbers.find(sArticleNumber)];
if( dHeight == 0 )dHeight = _H0;
double dMpThickness = U(1.5);

//Beams and CoordSys
//Bm0
Beam bm0 = _Beam0;
Vector3d vxBm0 = _X0;
Vector3d vzBm0 = bm0.vecD(_ZW);
Vector3d vyBm0 = vzBm0.crossProduct(vxBm0);
vxBm0.vis(_Pt0, 1);
vyBm0.vis(_Pt0, 3);
vzBm0.vis(_Pt0, 150);
//Bm1
Beam bm1 = _Beam1;
Vector3d vzBm1 = bm1.vecD(_ZW);
Vector3d vyBm1 = _Z1;
Vector3d vxBm1 = vyBm1.crossProduct(vzBm1);
vxBm1.vis(_Pt1, 1);
vyBm1.vis(_Pt1, 3);
vzBm1.vis(_Pt1, 150);

//Side
int nSide = -1;
if( vxBm0.dotProduct(vxBm1) < 0 )
	nSide = 1;

//Display
Display dp(-1);
dp.textHeight(U(15));

//Draw articlenumber
dp.draw(sArticleNumber, _Pt0, vzBm0, vyBm0, 0, 0, _kDevice);

//Create metalpart
Point3d ptMp = Line(_Pt0 + vyBm0 * nSide * .5 * bm0.dD(vyBm0), vxBm0).intersect(Plane(_Pt0, vyBm1),0);
ptMp.vis();

//Vectors MP
Vector3d vzMp = _ZW;
Vector3d vxMp1 = vyBm0.crossProduct(vzMp);vxMp1.normalize();
Vector3d vxMp2 = vyBm1.crossProduct(vzMp);vxMp2.normalize();
//MP
Body bdMp1(ptMp, vxMp1, vyBm0, vzMp, dWidth1, dMpThickness, dHeight, -1, nSide, 0);
Body bdMp2(ptMp, vxMp2, vyBm1, vzMp, dWidth2, dMpThickness, dHeight, -nSide, -1, 0);
Body bdMp = bdMp1;
bdMp.addPart(bdMp2);
dp.color(1);
dp.draw(bdMp);

//Assign to element and export to dxa
if( bm0.element().bIsValid() ){
	Element el=bm0.element();
	
	assignToElementGroup(el, TRUE, 0, 'T');
	
	Map itemMapFixing= Map();
	 itemMapFixing.setString("DESCRIPTION", "Bended nailplate: " + sArticleNumber );
	 itemMapFixing.setString("LENGTH", "");
	 itemMapFixing.setString("WIDTH", "");
	 itemMapFixing.setString("THICKNESS","");
	 itemMapFixing.setString("DIAMETER","");
	 itemMapFixing.setString("QUANTITY",1); 
	 itemMapFixing.setString("MATERIAL","");
	 itemMapFixing.setString("ARTICLENUMBER",sArticleNumber);
	 ElemItem itemFixing(1, "Bended Nailplate", _Pt0, el.vecZ(), itemMapFixing);
	 itemFixing.setShow(_kNo);
	 el.addTool(itemFixing);
}




#End
#BeginThumbnail

#End
