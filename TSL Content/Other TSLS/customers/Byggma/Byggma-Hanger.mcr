#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
22.12.2009  -  version 1.7





#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 7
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
* date: 15.10.2008
* version 1.0: 	Pilot version
* date: 16.10.2008
* version 1.1: Correct position piece on right side on beam1
* date: 12.11.2008
* version 1.2: Add toolpalette code
*				Assign to element group
* date: 13.11.2008
* version 1.3: Store state in dwg, do not recalc at dwgin
* date: 02.02.2009
* version 1.4: Insert done in script
*				Show all articleNumbers
* version 1.5: Insert multiple instances
* date: 18.03.2009
* version 1.6: Set compare key to article number for numbering
* date: 22.12.2009
* version 1.7: Add hatch
*
*/

//Script uses mm
double dEps = U(.1,"mm");

String arSArticleNumbers[0];						String arSMontage[0];		double arDWidth[0];			double arDHeight[0];
arSArticleNumbers.append("0340800");		arSMontage.append("A");		arDWidth.append(U(73));		arDHeight.append(U(183));

arSArticleNumbers.append("BSD70/215");	arSMontage.append("A");		arDWidth.append(U(70));		arDHeight.append(U(220));
arSArticleNumbers.append("BSD70/245");	arSMontage.append("A");		arDWidth.append(U(70));		arDHeight.append(U(250));
arSArticleNumbers.append("BSD70/295");	arSMontage.append("A");		arDWidth.append(U(70));		arDHeight.append(U(300));
arSArticleNumbers.append("BSD70/345");	arSMontage.append("A");		arDWidth.append(U(70));		arDHeight.append(U(350));
arSArticleNumbers.append("BSD70/395");	arSMontage.append("A");		arDWidth.append(U(70));		arDHeight.append(U(400));
arSArticleNumbers.append("BSD70/445");	arSMontage.append("A");		arDWidth.append(U(70));		arDHeight.append(U(450));
arSArticleNumbers.append("BSD70/495");	arSMontage.append("A");		arDWidth.append(U(70));		arDHeight.append(U(500));

arSArticleNumbers.append("IUT192/47");	arSMontage.append("B");		arDWidth.append(U(47));		arDHeight.append(U(192));
arSArticleNumbers.append("IUT217/47");	arSMontage.append("B");		arDWidth.append(U(47));		arDHeight.append(U(217));
arSArticleNumbers.append("IUT280/47");	arSMontage.append("B");		arDWidth.append(U(47));		arDHeight.append(U(280));
arSArticleNumbers.append("IUT330/47");	arSMontage.append("B");		arDWidth.append(U(47));		arDHeight.append(U(330));
arSArticleNumbers.append("IUT380/47");	arSMontage.append("B");		arDWidth.append(U(47));		arDHeight.append(U(380));

arSArticleNumbers.append("ITB200/73");	arSMontage.append("B");		arDWidth.append(U(73));		arDHeight.append(U(200));
arSArticleNumbers.append("ITB220/73");	arSMontage.append("B");		arDWidth.append(U(73));		arDHeight.append(U(220));
arSArticleNumbers.append("ITB250/73");	arSMontage.append("B");		arDWidth.append(U(73));		arDHeight.append(U(250));
arSArticleNumbers.append("ITB300/73");	arSMontage.append("B");		arDWidth.append(U(73));		arDHeight.append(U(300));

arSArticleNumbers.append("ITB200/47");	arSMontage.append("B");		arDWidth.append(U(47));		arDHeight.append(U(200));
arSArticleNumbers.append("ITB220/47");	arSMontage.append("B");		arDWidth.append(U(47));		arDHeight.append(U(220));
arSArticleNumbers.append("ITB250/47");	arSMontage.append("B");		arDWidth.append(U(47));		arDHeight.append(U(250));
arSArticleNumbers.append("ITB300/47");	arSMontage.append("B");		arDWidth.append(U(47));		arDHeight.append(U(300));

arSArticleNumbers.append("BSD47/350");	arSMontage.append("A");		arDWidth.append(U(47));		arDHeight.append(U(350));
arSArticleNumbers.append("BSD47/400");	arSMontage.append("A");		arDWidth.append(U(47));		arDHeight.append(U(400));

arSArticleNumbers.append("8055000");	arSMontage.append("C");		arDWidth.append(U(46));		arDHeight.append(U(0));

arSArticleNumbers.append("8055100");	arSMontage.append("C");		arDWidth.append(U(46));		arDHeight.append(U(216));

PropString sArticleNumber(0, arSArticleNumbers, T("|Articlenumber|"));

PropString sHatch(1, _HatchPatterns, T("|Hatch Style|"));
PropDouble dHatch(0,  U(100), T("|Hatch Scale|"));
PropInt nColor(0, 40, T("Hatch Color"));

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if( _bOnInsert ){
	if( _kExecuteKey == "" )
		showDialog();
	
	PrEntity ssE(T("Select first beam"), Beam());
	if( ssE.go() ){
		Beam arBmMale[] = ssE.beamSet();
		Beam bmFemale = getBeam(T("Select second beam"));
		
		String strScriptName = "Byggma-Hanger"; // name of the script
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

String sMontage = arSMontage[arSArticleNumbers.find(sArticleNumber)];
double dWidth = arDWidth[arSArticleNumbers.find(sArticleNumber)];
double dHeight = arDHeight[arSArticleNumbers.find(sArticleNumber)];
if( dHeight == 0 )dHeight = _H0;
double dMpThickness = U(2);

double dDepthBottom = U(50);

//Beams and CoordSys
Beam bm0 = _Beam0;
Vector3d vxBm0 = _X0;
Vector3d vzBm0 = bm0.vecD(_ZW);
Vector3d vyBm0 = vzBm0.crossProduct(vxBm0);
vxBm0.vis(_Pt0, 1);
vyBm0.vis(_Pt0, 3);
vzBm0.vis(_Pt0, 150);

Beam bm1 = _Beam1;
Vector3d vzBm1 = bm1.vecD(_ZW);
Vector3d vyBm1 = _Z1;
Vector3d vxBm1 = vyBm1.crossProduct(vzBm1);

Point3d ptBm1 = bm1.ptCen() + vxBm1 * vxBm1.dotProduct(_Pt0 - bm1.ptCen());
//vxBm1.vis(ptBm1, 1);
//vyBm1.vis(ptBm1, 3);
//vzBm1.vis(ptBm1, 150);

//Points for MetalPart
Point3d ptBottom = _Pt0 - vzBm0 * .5 * bm0.dD(vzBm0); ptBottom.vis();
Point3d ptBottomLeft = ptBottom + vyBm0 * .5 * dWidth; ptBottomLeft.vis(1);
Point3d ptBottomRight = ptBottom - vyBm0 * .5 * dWidth; ptBottomRight.vis(5);
Point3d ptTopLeft = ptBottomLeft + vzBm0 * dHeight;
Point3d ptTopRight = ptBottomRight + vzBm0 * dHeight;

//Display
Display dp(-1);
dp.textHeight(U(15));

//Draw articlenumber
dp.draw(sArticleNumber, _Pt0, vxBm1, vxBm0, 0, 2, _kDevice);

PLine plHatch(
	ptBottomLeft,
	ptBottomLeft - vxBm0 * dDepthBottom, 
	ptBottomRight - vxBm0 * dDepthBottom,
	ptBottomRight
);
plHatch.close();
PlaneProfile ppHatch(CoordSys(_Pt0, vxBm0, vyBm0, vzBm0));
ppHatch.joinRing(plHatch, _kAdd);

dp.color(nColor);
dp.draw(ppHatch, Hatch(sHatch, dHatch));

//Create metalpart
MetalPart mpBottom(ptBottom, vxBm0, vyBm0, vzBm0, dDepthBottom, dWidth + 2 * dMpThickness, dMpThickness, -1, 0, -1);
MetalPart mpLeftBm0(ptBottomLeft, vxBm0, vyBm0, vzBm0, dDepthBottom, dMpThickness, dHeight, -1, 1, 1);
MetalPart mpLeftBm1(ptBottomLeft, vxBm1, vyBm1, vzBm1, dDepthBottom, dMpThickness, dHeight, -1, -1, 1);

MetalPart mpRightBm0(ptBottomRight, vxBm0, vyBm0, vzBm0, dDepthBottom, dMpThickness, dHeight, -1, -1, 1);
MetalPart mpRightBm1(ptBottomRight, vxBm1, vyBm1, vzBm1, dDepthBottom, dMpThickness, dHeight, 1, -1, 1);

if( bm0.element().bIsValid() ){
	Element el=bm0.element();
	
	assignToElementGroup(el, TRUE, 0, 'T');
	
	Map itemMapFixing= Map();
	itemMapFixing.setString("DESCRIPTION", "Hanger for beam " + bm0.extrProfile() );
	itemMapFixing.setString("POSNUM", _ThisInst.posnum());
	itemMapFixing.setString("LENGTH", "");
	itemMapFixing.setString("WIDTH", "");
	itemMapFixing.setString("THICKNESS","");
	itemMapFixing.setString("DIAMETER","");
	itemMapFixing.setString("QUANTITY",1); 
	itemMapFixing.setString("MATERIAL","");
	itemMapFixing.setString("ARTICLENUMBER",sArticleNumber);
	ElemItem itemFixing(1, "Hanger", _Pt0, el.vecZ(), itemMapFixing);
	itemFixing.setShow(_kNo);
	el.addTool(itemFixing);
}


setCompareKey(sArticleNumber);




#End
#BeginThumbnail






#End
