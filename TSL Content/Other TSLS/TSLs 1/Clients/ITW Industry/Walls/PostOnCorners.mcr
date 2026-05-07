#Version 8
#BeginDescription



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 0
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
* v:1.0: initial version
* Author: Alberto Jena (aj@hsb-cad.com)
* date:
*
*/

double dEps(0.1,"mm");

//String arSSFCodes[] = {"A","B","C","D","E","H","I","J","K","L","M","N","O","P","Q","R","S"};
String arSSFCodes[0];
String arSHoleCode[] = {
	"09",							//00
	"12",							//01
	"14"							//02
};
String arSToolCode[] = {
	"09",							//00
	"12",							//01
	"14"							//02
};
double arDDiameter[] = {
	U(9),							//00
	U(12),							//01
	U(14)							//02
};
PropString sHoleCode(0, arSHoleCode, T("Hole Code"),2);
String sToolCode = arSToolCode[arSHoleCode.find(sHoleCode,2)];
double dDiameter = arDDiameter[arSHoleCode.find(sHoleCode,2)];

String arSFixingObject[] = {
	"M12x40 Bolt",					//00
	"M12 Flat Washer",				//01
	"M12 Nut",						      //02
	"M10x40 Bolt",				      //03
	"M0 Flat Washer",				     //04
	"M10 Nut",					           //05
	"<none>"
};
String arSFixing[0];
PropString sFixing01(1, arSFixingObject, T("Part 1 - Fixings"),0);arSFixing.append(sFixing01);
PropString sFixing02(2, arSFixingObject, T("Part 2 - Fixings"),1);arSFixing.append(sFixing02);
PropString sFixing03(3, arSFixingObject, T("Part 3 - Fixings"),1);arSFixing.append(sFixing03);
PropString sFixing04(4, arSFixingObject, T("Part 4 - Fixings"),2);arSFixing.append(sFixing04);
PropString sFixing05(5, arSFixingObject, T("Part 5 - Fixings"),6);arSFixing.append(sFixing05);
PropString sFixing06(6, arSFixingObject, T("Part 6 - Fixings"),6);arSFixing.append(sFixing06);

PropDouble dAB(0, U(300), T("A/B"));

PropInt nQty(0, 3, T("Qty"));

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
		
	PrEntity ssEl(T("Select a set of elements"), ElementWallSF());
	if( ssEl.go() ){
		_Element.append(ssEl.elementSet());
	}
	
	return;
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

Display dp(-1);
dp.draw(scriptName(), _Pt0, _XW, _YW, 0, 0 ,_kDevice);

String arSElSFThis[0];
String arSElSFConnected[0];
Point3d arPtIntersect[0];

for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
	ElementWallSF elSF = (ElementWallSF)el;
	if( !elSF.bIsValid() || arSSFCodes.find(elSF.code()) != -1 )continue;
	
	//CoordSys
	CoordSys csSF = elSF.coordSys();
	Vector3d vx = csSF.vecX();
	Vector3d vy = csSF.vecY();
	Vector3d vz = csSF.vecZ();
			
	//Draw diagonal
//	Display dp(-1);  	
	LineSeg lnSegSF = elSF.segmentMinMax(); // get diagonal of multi element 
	double dHeight = abs(vy.dotProduct(lnSegSF.ptStart()-lnSegSF.ptEnd())); 	
//	dp.draw(lnSegSF);
	
	//Points to drill (ideal situation)
	Point3d ptStartSF = lnSegSF.ptStart();
	Point3d ptMidSF = lnSegSF.ptMid();
	Point3d ptEndSF = lnSegSF.ptEnd();
	
	//Outline this wall
	PLine plElSF = elSF.plOutlineWall();
	Point3d arPtPl[] = plElSF.vertexPoints(TRUE);
	Point3d ptCenterOr;
	ptCenterOr.setToAverage(arPtPl);

	//dBmHThis
	Line lnZ(el.ptOrg(), vz);
	Point3d arPtPlZ[] = lnZ.orderPoints(arPtPl);
	if( arPtPlZ.length() < 2 ){
		return;
	} 
	Point3d ptOrgElSF = arPtPlZ[arPtPlZ.length() - 1] + vx * vx.dotProduct(elSF.ptOrg() - arPtPlZ[arPtPlZ.length() - 1]);
	double dBmHThis = abs(vz.dotProduct( arPtPlZ[arPtPlZ.length() - 1] - arPtPlZ[0] ));

	Element arElConnected[] = elSF.getConnectedElements();
	
	int bToolingApplied = FALSE;

	for( int i=0;i<arElConnected.length();i++ ){
		Element elConnected = arElConnected[i];
		if( _Element.find(elConnected) == -1 || arSSFCodes.find(elConnected.code()) != -1 )continue;
		ElementWallSF elSFConnected = (ElementWallSF)elConnected;
		if( !elSFConnected.bIsValid() )continue;
		
		//CoordSys
		CoordSys csSFConnected = elSFConnected.coordSys();
		Vector3d vxConnected = csSFConnected.vecX();
		Vector3d vyConnected = csSFConnected.vecY();
		Vector3d vzConnected = csSFConnected.vecZ();
		
		//Draw diagonal
//		Display dpConnected(3);  	
		LineSeg lnSegSFConnected = elSFConnected.segmentMinMax(); // get diagonal of multi element  	
//		dpConnected.draw(lnSegSFConnected);
	
		//Points to drill (ideal situation)
		Point3d ptStartSFConnected = lnSegSFConnected.ptStart();
		Point3d ptMidSFConnected = lnSegSFConnected.ptMid();
		Point3d ptEndSFConnected = lnSegSFConnected.ptEnd();
		
		//Outline other wall
		PLine plElSFConnected = elSFConnected.plOutlineWall();
		Point3d arPtPlConnected[] = plElSFConnected.vertexPoints(TRUE);
		Point3d ptCenterConnected;
		ptCenterConnected.setToAverage(arPtPlConnected);
		
		//dBmHThis
		Line lnZConnected(elConnected.ptOrg(), vzConnected);
		Point3d arPtPlConnectedZ[] = lnZConnected.orderPoints(arPtPlConnected);
		if( arPtPlConnectedZ.length() < 2 ){
			return;
		} 
		Point3d ptOrgElSFConnected = arPtPlConnectedZ[arPtPlConnectedZ.length() - 1] + vxConnected * vxConnected.dotProduct(elSFConnected.ptOrg() - arPtPlConnectedZ[arPtPlConnectedZ.length() - 1]);
		double dBmHConnected = abs(vzConnected.dotProduct( arPtPlConnectedZ[arPtPlConnectedZ.length() - 1] - arPtPlConnectedZ[0] ));
		
		//Intersection point
		Line lnElSFConnected(ptOrgElSFConnected - vzConnected * .5 * dBmHConnected , vxConnected);
		Point3d ptIntersect;
		if( !vz.isParallelTo(vzConnected) ){
			ptIntersect = lnElSFConnected.intersect(Plane(ptOrgElSF  - vz * .5 * dBmHThis, vz),0);
		}
		else{
			ptIntersect = ptOrgElSF - vz * .5 * dBmHThis;
			if( vx.dotProduct(ptStartSFConnected - ptStartSF) > 0 ){
				ptIntersect += vx * vx.dotProduct(ptEndSF - ptIntersect);
			}
		}
		double n=elSF.zone(0).dH();
		PLine c(ptIntersect, ptOrgElSF  - vz * .5 * dBmHThis );
		c.vis(5);
		PLine d(ptIntersect, ptOrgElSFConnected - vzConnected * .5 * dBmHConnected );
		d.vis(5);
		
		int nNrOfPointsOnOutlineThisWall = 0;
		for( int j=0;j<arPtPlConnected.length();j++ ){
			Point3d pt = arPtPlConnected[j];
			//pt.vis();
			Point3d ptOnPLine = plElSF.closestPointTo(pt);
			if( Vector3d(pt - ptOnPLine).length() < U(0.1) ){ //plElSF.isOn(pt) ){
				nNrOfPointsOnOutlineThisWall++;
			}
		}
		int nNrOfPointsOnOutlineOtherWall = 0;
		for( int j=0;j<arPtPl.length();j++ ){
			Point3d pt = arPtPl[j];
			//pt.vis();
			Point3d ptOnPLine = plElSFConnected.closestPointTo(pt);
			if( Vector3d(pt - ptOnPLine).length() < U(0.1) ){ //plElSFConnected.isOn(pt) ){
				nNrOfPointsOnOutlineOtherWall++;
			}
		}

		if( nNrOfPointsOnOutlineOtherWall == 0 && nNrOfPointsOnOutlineThisWall == 0 ){
			continue;
		}

		//Check if it is a valid connection		
		int nIndexConnected = arSElSFThis.find(String(elSFConnected.code()+elSFConnected.number()));
		if( nIndexConnected > -1 ){
			String sConnectedEl = arSElSFConnected[nIndexConnected];
			int nToken = 0;
			String sToken = sConnectedEl.token(nToken);
			
			int bIsValidConnection = TRUE;
			while( sToken != "" ){
				if( sToken == String(elSF.code()+elSF.number()) ){
					bIsValidConnection = FALSE;
					break;
				}
				nToken++;
				sToken = sConnectedEl.token(nToken);
			}
			if( !bIsValidConnection ){
				continue;
			}
		}
		
		Line lnFrontConnected (arPtPlConnectedZ[arPtPlConnectedZ.length() - 1], vxConnected);
		Line lnFrontOriginal (arPtPlZ[arPtPlZ.length() - 1], vx);
		
		Point3d ptConnection=lnFrontConnected.closestPointTo(lnFrontOriginal);
		ptConnection.vis(3);
		
		Vector3d vecXMale=vx;
		Vector3d vecXFemale=vxConnected;
		if (vecXMale.dotProduct(ptConnection-ptCenterOr)<0)
			vecXMale=-vecXMale;
		if (vecXFemale.dotProduct(ptConnection-ptCenterConnected)<0)
			vecXFemale=-vecXFemale;
		
		int nOffset=1;
		Vector3d vecZ=vy.crossProduct(vecXMale);
		if (vecZ.dotProduct(vecXFemale)<0.1)
			nOffset=-1;

		
		Beam bm;
		bm.dbCreate (ptConnection, vy, vecXMale, vecZ, U(dHeight), U(50), U(50), 1, nOffset, 1);

			
		//Store this combination of walls
		int nIndexElSF = arSElSFThis.find(String(elSF.code()+elSF.number()));
		if( nIndexElSF != -1 ){
			arSElSFConnected[nIndexElSF] += String(";"+elSFConnected.code()+elSFConnected.number());
		}
		else{
			arSElSFThis.append(String(elSF.code()+elSF.number()));
			arSElSFConnected.append(String(elSFConnected.code()+elSFConnected.number()));
		}
	}
}
eraseInstance();


















#End
#BeginThumbnail



#End
