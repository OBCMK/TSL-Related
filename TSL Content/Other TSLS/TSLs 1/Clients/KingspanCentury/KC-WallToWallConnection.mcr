#Version 8
#BeginDescription
Modified by: Anno Sportel (as@hsb-cad.com)
date: 13.03.2008 
version 2.4







#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 4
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
* Author: Anno Sportel (as@hsb-cad.com)
* date:
* version 1.1 
* comments:  
* date:
* version 1.2
* comments:
* date:(17.07.2007) 
* version 1.3
* comments: Add CncExport tool to the beam
* date:(20.07.2007) 
* version 1.4
* comments: Filter StickFrame walls based on the wall type/code
* date:(25.09.2007) 
* version 1.5
* comments: Also allow connection at an inline connection with opposite arrow side
* Author: Brian Hassett (bhassett@century.ie)
* version 1.6
* comments: Added 14mm hole and set as default hole code
* Author: Anno Sportel (as@hsb-cad.com)
* version 1.7
* comments: Correct flange face.
* version 1.8
* comments: Temporarliy drill both flanges
* version 1.9
* comments: Swap flanges and undo changes from version 1.8
* 16.11.2007 - version 2.0
* comments: Add vectors to steeltool
* 28.11.2007 - version 2.1
* comments: Solve minor issue on in-line wall to wall connections
* 29.11.2007 - version 2.2
* comments: Solve bug in check for valid wall-to-wall connection
* 13.03.2008 - version 2.3
* comments: Calculate wall height in another way; 
* 13.03.2008 - version 2.4
* comments: Drill both flanges on T- & CornerConnections; 
*
*/

double dEps(0.1,"mm");

String arSSFCodes[] = {"A","B","C","D","E","H","I","J","K","L","M","N","O","P","Q","R","S"};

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

String sArNoYes[] = {T("|No|"), T("|Yes|")};
int nArNoYes[] = {_kNo, _kYes};
PropString sShowEl (1, sArNoYes, T("|Show Elements|"), 1);
int nShowEl = nArNoYes[sArNoYes.find(sShowEl, 1)];

PropInt nColor(1, 1, T("Color"));


if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
		
	PrEntity ssEl(T("Select a set of elements"), ElementWallSF());
	if( ssEl.go() ){
		_Element.append(ssEl.elementSet());
	}
	
	_Pt0 = getPoint(T("Select a point"));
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
		
	//Beams of this element
	Beam arBmThis[] = elSF.beam();
	//Filter vertical beams
	Beam arBmVertThis[] = vx.filterBeamsPerpendicularSort(arBmThis);
	
	//Draw diagonal
//	Display dp(-1);  	
	LineSeg lnSegSF = elSF.segmentMinMax(); // get diagonal of multi element  	
//	dp.draw(lnSegSF);
	
	Point3d arPtBm[0];
	for( int i=0;i<arBmThis.length();i++ ){
		Beam bm = arBmThis[i];
		Body bdBm = bm.envelopeBody();
		arPtBm.append(bdBm.extremeVertices(vx));
		arPtBm.append(bdBm.extremeVertices(vy));
	}
	Line lnElX(_Pt0, vx);
	Line lnElY(_Pt0, vy);
	Point3d arPtX[] = lnElX.orderPoints(arPtBm);
	Point3d arPtY[] = lnElY.orderPoints(arPtBm);

	Point3d ptMinXMaxY = arPtX[0] + vy * vy.dotProduct(arPtY[arPtY.length() - 1] - arPtX[0]);
	Point3d ptMinXMinY = arPtX[0] + vy * vy.dotProduct(arPtY[0] - arPtX[0]);
	Point3d ptMaxXMinY = arPtX[arPtX.length() - 1] + vy * vy.dotProduct(arPtY[0] - arPtX[arPtX.length() - 1]);
	Point3d ptMaxXMaxY = arPtX[arPtX.length() - 1] + vy * vy.dotProduct(arPtY[arPtY.length() - 1] - arPtX[arPtX.length() - 1]);
	
	Point3d ptUp = ptMaxXMaxY;
	Point3d ptDown = ptMinXMinY;
	double dHeight=abs(vy.dotProduct(ptUp-ptDown));
	
	//Points to drill (ideal situation)
	Point3d ptStartSF = lnSegSF.ptStart();
	Point3d ptMidSF = lnSegSF.ptMid();
	Point3d ptEndSF = ptUp;//lnSegSF.ptEnd();
	
	//Outline this wall
	PLine plElSF = elSF.plOutlineWall();
	Point3d arPtPl[] = plElSF.vertexPoints(TRUE);
	
	if (nShowEl)
	{
		PlaneProfile ppOut (plElSF);
		ppOut.shrink(U(-5));
	
		PLine plAll[]=ppOut.allRings();
		PLine plToShow=plAll[0];
	
		Display dpPLine(nColor);
		dpPLine.draw(plToShow);
	}
	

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
		
		//Beams of connected element
		Beam arBmConnected[] = elSFConnected.beam();
		//Filter vertical beams
		Beam arBmVertConnected[] = vxConnected.filterBeamsPerpendicularSort(arBmConnected);
		
		//Draw diagonal
//		Display dpConnected(3);  	
		LineSeg lnSegSFConnected = elSFConnected.segmentMinMax(); // get diagonal of multi element  	
//		dpConnected.draw(lnSegSFConnected);
	
		Point3d arPtBm[0];
		for( int j=0;j<arBmConnected.length();j++ ){
			Beam bm = arBmConnected[j];
			Body bdBm = bm.envelopeBody();
			arPtBm.append(bdBm.extremeVertices(vx));
			arPtBm.append(bdBm.extremeVertices(vy));
		}
		Line lnElX(_Pt0, vx);
		Line lnElY(_Pt0, vy);
		Point3d arPtX[] = lnElX.orderPoints(arPtBm);
		Point3d arPtY[] = lnElY.orderPoints(arPtBm);
	
		Point3d ptMinXMaxY = arPtX[0] + vy * vy.dotProduct(arPtY[arPtY.length() - 1] - arPtX[0]);
		Point3d ptMinXMinY = arPtX[0] + vy * vy.dotProduct(arPtY[0] - arPtX[0]);
		Point3d ptMaxXMinY = arPtX[arPtX.length() - 1] + vy * vy.dotProduct(arPtY[0] - arPtX[arPtX.length() - 1]);
		Point3d ptMaxXMaxY = arPtX[arPtX.length() - 1] + vy * vy.dotProduct(arPtY[arPtY.length() - 1] - arPtX[arPtX.length() - 1]);
		
		Point3d ptUp = ptMaxXMaxY;
		Point3d ptDown = ptMinXMinY;
		double dHeight=abs(vy.dotProduct(ptUp-ptDown));

		//Points to drill (ideal situation)
		Point3d ptStartSFConnected = lnSegSFConnected.ptStart();
		Point3d ptMidSFConnected = lnSegSFConnected.ptMid();
		Point3d ptEndSFConnected = ptUp;//lnSegSFConnected.ptEnd();

		//Outline other wall
		PLine plElSFConnected = elSFConnected.plOutlineWall();
		Point3d arPtPlConnected[] = plElSFConnected.vertexPoints(TRUE);
	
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
		c.vis(1);
		PLine d(ptIntersect, ptOrgElSFConnected - vzConnected * .5 * dBmHConnected );
		d.vis(3);
		
		int nNrOfPointsOnOutlineThisWall = 0;
		for( int j=0;j<arPtPlConnected.length();j++ ){
			Point3d pt = arPtPlConnected[j];
			pt.vis();
			Point3d ptOnPLine = plElSF.closestPointTo(pt);
			if( Vector3d(pt - ptOnPLine).length() < U(0.1) ){ //plElSF.isOn(pt) ){
				nNrOfPointsOnOutlineThisWall++;
			}
		}
		int nNrOfPointsOnOutlineOtherWall = 0;
		for( int j=0;j<arPtPl.length();j++ ){
			Point3d pt = arPtPl[j];
			pt.vis();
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
		
		ptIntersect.vis(3);
		int bMinSet = FALSE;
		double dMin;
		Point3d ptMin;
		Beam bmIntersectThis;
		for( int j=0;j<arBmVertThis.length();j++ ){
			Beam bmVertThis = arBmVertThis[j];
			Point3d ptCenBmVertThis = bmVertThis.ptCen();
			
			double dDist = abs(vx.dotProduct(ptCenBmVertThis - ptIntersect));
			
			if( !bMinSet ){
				bMinSet = TRUE;
				dMin = dDist;
				ptMin = ptCenBmVertThis;
				bmIntersectThis = bmVertThis;
			}
			if( dDist < dMin ){
				dMin = dDist;
				ptMin = ptCenBmVertThis;
				bmIntersectThis = bmVertThis;
			}
		}
		if( !bMinSet ){
			continue;
		}
		
		//Find beam next to intersection point
		Beam bmIntersectConnected;
		if( arBmVertConnected.length() > 0 ){
			double dFirstBm = abs(vxConnected.dotProduct(ptIntersect - arBmVertConnected[0].ptCen()));
			double dLastBm = abs(vxConnected.dotProduct(ptIntersect - arBmVertConnected[arBmVertConnected.length() - 1].ptCen()));
			if( dLastBm < dFirstBm ){
				bmIntersectConnected = arBmVertConnected[arBmVertConnected.length() - 1];
			}
			else{
				bmIntersectConnected = arBmVertConnected[0];
			}
		}
		else{
			reportNotice(T("No beam in intersecting element found!"));
			continue;
		}
		
		Vector3d vBeamBmThis = bmIntersectThis.vecX();
		Vector3d vFlangeBmThis(bmIntersectThis.ptCenSolid() - bmIntersectThis.realBody().ptCen());
		vFlangeBmThis.normalize();
		Vector3d vFlangeTmpThis = bmIntersectThis.vecD(vFlangeBmThis);
		if( vFlangeBmThis.dotProduct(vFlangeTmpThis) < 0 ){
			vFlangeBmThis = -vFlangeTmpThis;
		}
		else{
			vFlangeBmThis = vFlangeTmpThis;
		}
 		Vector3d vWebBmThis = bmIntersectThis.vecX().crossProduct(vFlangeBmThis);
		
		Vector3d vBeamBmConnected = bmIntersectConnected.vecX();		
		Vector3d vFlangeBmConnected(bmIntersectConnected.ptCenSolid() - bmIntersectConnected.realBody().ptCen());
		vFlangeBmConnected.normalize();
		Vector3d vFlangeTmpConnected = bmIntersectConnected.vecD(vFlangeBmConnected);
		if( vFlangeBmConnected.dotProduct(vFlangeTmpConnected) < 0 ){
			vFlangeBmConnected = -vFlangeTmpConnected;
		}
		else{
			vFlangeBmConnected = vFlangeTmpConnected;
		}
		Vector3d vWebBmConnected = bmIntersectConnected.vecX().crossProduct(vFlangeBmConnected);
			  
		//Find type of connection
		// A: T-Connection
		// B: In-Line-Connection
		// C: Angled-Connection
		// D: Corner-Connection
		int bIsAngledOrInLineConnection = FALSE;
		if( vzConnected.isParallelTo(vz) ){ //In-Line-Connection
			//ptIntersect is on the center of the web
			bIsAngledOrInLineConnection = TRUE;
		}
		else if( nNrOfPointsOnOutlineThisWall == 2 ){
			if( nNrOfPointsOnOutlineOtherWall == 2 ){//Angled-Connection
				//ptIntersect is on the center of the web
				bIsAngledOrInLineConnection = TRUE;
			}
			else{//T-Connection or Corner-Connection
//				if( nNrOfPointsOnOutlineOtherWall == 1 ){//Corner-Connection
//					//ptIntersect is on the center of the flange of the stud in this wall
//					ptIntersect += vx * vx.dotProduct(ptMin - ptIntersect);
//				}
//				else{//T-Connection
					//ptIntersect is on the center of the flange of the stud in this wall
					ptIntersect += vx * vx.dotProduct(ptMin - ptIntersect);
					
					Point3d ptBottom = ptIntersect + vy * dAB;
					Point3d ptTop = ptIntersect + vy * (vy.dotProduct(ptEndSF - ptIntersect) - dAB);
					if( vy.dotProduct(ptEndSFConnected - ptEndSF) < 0 ){
						ptTop = ptIntersect + vy * (vy.dotProduct(ptEndSFConnected - ptIntersect) - dAB);
					}
					double dDistBetweenFirstAndLastHole = abs(vy.dotProduct(ptTop - ptBottom));
					
					vBeamBmThis.vis(bmIntersectThis.ptCenSolid(),1);
					vWebBmThis.vis(bmIntersectThis.ptCenSolid(),3);
					vFlangeBmThis.vis(bmIntersectThis.ptCenSolid(),150);
					
					String sFaceFlange = "FT";
					String sFaceFlangeOther = "FB";
					if( vWebBmThis.dotProduct(bmIntersectThis.ptCenSolid() - bmIntersectConnected.ptCenSolid()) < 0 ){
						sFaceFlange = "FB";
						sFaceFlangeOther = "FT";
					}
					
					for( int j=0;j<nQty;j++ ){
						Point3d ptHole = ptBottom + vy * (j/(nQty-1)) * dDistBetweenFirstAndLastHole;
//						ptHole.vis(j);
						
						//Tool to dxa file
						//Drill the web
						Map mapCncExportWebDrill;
						mapCncExportWebDrill.setString("FACE","WE");
						mapCncExportWebDrill.setPoint3d("POSITION",ptHole);
						mapCncExportWebDrill.setString("TOOLCODE", sToolCode);
						mapCncExportWebDrill.setVector3d("VEC_BEAM", vBeamBmConnected);
						mapCncExportWebDrill.setVector3d("VEC_WEB", vWebBmConnected);
						mapCncExportWebDrill.setVector3d("VEC_FLANGE", vFlangeBmConnected);
						CncExport cncExportIndentWebDrill("STEELTOOL", mapCncExportWebDrill);	
						
						//Drill this flange
						Map mapCncExportFlangeDrill;
						mapCncExportFlangeDrill.setString("FACE",sFaceFlange);
						mapCncExportFlangeDrill.setPoint3d("POSITION",ptHole);
						mapCncExportFlangeDrill.setString("TOOLCODE", sToolCode);
						mapCncExportFlangeDrill.setVector3d("VEC_BEAM", vBeamBmThis);
						mapCncExportFlangeDrill.setVector3d("VEC_WEB", vWebBmThis);
						mapCncExportFlangeDrill.setVector3d("VEC_FLANGE", vFlangeBmThis);
						CncExport cncExportIndentFlangeDrill("STEELTOOL", mapCncExportFlangeDrill);
						
						//Drill other flange
						Map mapCncExportFlangeOtherDrill;
						mapCncExportFlangeOtherDrill.setString("FACE",sFaceFlangeOther);
						mapCncExportFlangeOtherDrill.setPoint3d("POSITION",ptHole);
						mapCncExportFlangeOtherDrill.setString("TOOLCODE", sToolCode);
						mapCncExportFlangeOtherDrill.setVector3d("VEC_BEAM", vBeamBmThis);
						mapCncExportFlangeOtherDrill.setVector3d("VEC_WEB", vWebBmThis);
						mapCncExportFlangeOtherDrill.setVector3d("VEC_FLANGE", vFlangeBmThis);
						CncExport cncExportIndentFlangeOtherDrill("STEELTOOL", mapCncExportFlangeOtherDrill);
												
						//Add tool to beam
						bmIntersectConnected.addTool(cncExportIndentWebDrill);
						bmIntersectThis.addTool(cncExportIndentFlangeDrill);
						bmIntersectThis.addTool(cncExportIndentFlangeOtherDrill);
						
						//Visualize tool
						double dDistToOtherBeam = vz.dotProduct(bmIntersectConnected.ptCen() - ptHole);
						Drill drill(ptHole - vz * dDistToOtherBeam, ptHole + vz * dDistToOtherBeam, .5 * dDiameter);
						drill.excludeMachineForCNC(_kAnyMachine);
						bmIntersectConnected.addTool(drill);
						bmIntersectThis.addTool(drill);
						
						bToolingApplied = TRUE;					}
					
					//Store this combination of walls
					int nIndexElSF = arSElSFThis.find(String(elSF.code()+elSF.number()));
					if( nIndexElSF != -1 ){
						arSElSFConnected[nIndexElSF] += String(";"+elSFConnected.code()+elSFConnected.number());
					}
					else{
						arSElSFThis.append(String(elSF.code()+elSF.number()));
						arSElSFConnected.append(String(elSFConnected.code()+elSFConnected.number()));
					}
//				}
			}
		}
		else if( nNrOfPointsOnOutlineThisWall == 1 ){
			if( nNrOfPointsOnOutlineOtherWall == 1 ){
				if( vx.isPerpendicularTo(vxConnected) ){
					
				}
				else{//Angled-Connection
					//ptIntersect is on the center of the web
					bIsAngledOrInLineConnection = TRUE;
				}
			}
		}

		
		if( bIsAngledOrInLineConnection ){
			Point3d ptBottom = ptIntersect + vy * dAB;
			Point3d ptTop = ptIntersect + vy * (vy.dotProduct(ptEndSF - ptIntersect) - dAB);
			if( vy.dotProduct(ptEndSFConnected - ptEndSF) < 0 ){
				ptTop = ptIntersect + vy * (vy.dotProduct(ptEndSFConnected - ptIntersect) - dAB);
			}
			double dDistBetweenFirstAndLastHole = abs(vy.dotProduct(ptTop - ptBottom));
			for( int j=0;j<nQty;j++ ){
				Point3d ptHole = ptBottom + vy * (j/(nQty-1)) * dDistBetweenFirstAndLastHole;
				ptHole.vis(j);
				
				//Tool to dxa file
				Map mapCncExportWebDrill;
				mapCncExportWebDrill.setString("FACE","WE");
				mapCncExportWebDrill.setPoint3d("POSITION",ptHole);
				mapCncExportWebDrill.setString("TOOLCODE", sToolCode);
				mapCncExportWebDrill.setVector3d("VEC_BEAM", vBeamBmConnected);
				mapCncExportWebDrill.setVector3d("VEC_WEB", vWebBmConnected);
				mapCncExportWebDrill.setVector3d("VEC_FLANGE", vFlangeBmConnected);
				CncExport cncExportIndentWebDrill("STEELTOOL", mapCncExportWebDrill);	
				
				//Add tool to beam
				bmIntersectConnected.addTool(cncExportIndentWebDrill);
				
				mapCncExportWebDrill.setVector3d("VEC_BEAM", vBeamBmThis);
				mapCncExportWebDrill.setVector3d("VEC_WEB", vWebBmThis);
				mapCncExportWebDrill.setVector3d("VEC_FLANGE", vFlangeBmThis);
				
				bmIntersectThis.addTool(cncExportIndentWebDrill);
				
				//Visualize tool
				Vector3d vDrillThis = vx;
				if( vx.dotProduct(ptIntersect - ptMidSF) > 0 ){
					vDrillThis = -vx;
				}
				Drill drillThis(ptHole, vDrillThis, U(500), .5 * dDiameter);
				drillThis.excludeMachineForCNC(_kAnyMachine);
				bmIntersectThis.addTool(drillThis);
				
				Vector3d vDrillConnected = vxConnected;
				if( vxConnected.dotProduct(ptIntersect - ptMidSFConnected) > 0 ){
					vDrillConnected = -vxConnected;
				}
				Drill drillConnected(ptHole, vDrillConnected, U(500), .5 * dDiameter);
				drillConnected.excludeMachineForCNC(_kAnyMachine);
				bmIntersectConnected.addTool(drillConnected);
				
				bToolingApplied = TRUE;
			}
			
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
		
		//---------------------------------------------------------
		//                    Export data to dxa
		//---------------------------------------------------------
		
		if( !bToolingApplied )continue;
		
		int arNAmount[0];
		String arSName[0];
		
		for( int i=0;i<arSFixing.length();i++ ){
			String sFixing = arSFixing[i];
			int nFixingIndex = arSName.find(sFixing);
			if( nFixingIndex < 0 ){
				arSName.append(sFixing);
				arNAmount.append(1);
			}
			else{
				arNAmount[nFixingIndex]++;
			}
		}
		
		for( int i=0;i<arSName.length();i++ ){
			String sName = arSName[i];
			int nAmount = arNAmount[i];
			
			if( sName == "<none>" )continue;
			
			Map itemMapFixing= Map();
			itemMapFixing.setString("DESCRIPTION", sName);
			itemMapFixing.setString("LENGTH", "");
			itemMapFixing.setString("WIDTH", "");
			itemMapFixing.setString("THICKNESS","");
			itemMapFixing.setString("DIAMETER","");
			itemMapFixing.setString("QUANTITY",nAmount); 
			itemMapFixing.setString("MATERIAL","");
			itemMapFixing.setString("ARTICLENUMBER","");
			ElemItem itemFixing(1, sName, _Pt0, el.vecZ(), itemMapFixing);
			itemFixing.setShow(_kNo);
			el.addTool(itemFixing);
		}	
	}
}


















#End
#BeginThumbnail















#End
