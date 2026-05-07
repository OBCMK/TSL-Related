#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
23.06.2008  -  version 1.1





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
* date: 07.02.2008
* version 0.1: Pilot version
* date: 08.02.2008
* version 0.2: Create a link to the table
* date: 08.03.2008
* version 0.3: 	Calculate width based on zone 1
*				Subtract dEps from width when compared to optimzed width
* date: 19.03.2008
* version 0.4: 	Visualize combination
* date: 31.03.2008
* version 0.5: 	Small layout change
* date: 09.05.2008
* version 0.6: 	Make it part of one group
* date: 06.06.2008
* version 1.0: 	Calculate roof angle
* date: 23.06.2008
* version 1.1: 	Shape and valey/ridge angle added
*
*/
//Epsylon value; units used in tsl are mm
double dEps = Unit(.01,"mm");

//Combination type
String arSCmbType[] = {"Width", "Length"};
PropString sCmbType(0, arSCmbType, T("Combination type"),1);
int nCmbType = arSCmbType.find(sCmbType,1);

//Exclude these zones when the element is comared to other elements
int arNFilterZoneIndex[] = {
	0,
	4,
	5
};

//Optimized width
double arDOptimizedWidth[] = {U(950), U(1215), U(10000)};
PropDouble dOptimizedWidth(0, arDOptimizedWidth, T("Optimized width"));

//Gap between elements
PropDouble dGapBetweenElements(1, U(5), T("Gap between elements"));

//Dimensionstyle
PropString sDimStyle(1, _DimStyles, T("Dimension style"));

//Insert
if( _bOnInsert ){
	//Show dialog once
	showDialogOnce("|_Default|");

	//Select the element(s) to combine/optimize
	PrEntity ssE(T("Select one or two elements"), ElementRoof());
	
	//Get selected elements
	Element arEl[0];
	Group grpFloor = Group();
	if( ssE.go() ){
		arEl.append(ssE.elementSet());
		for( int i=0;i<arEl.length();i++ ){
			Element el = arEl[i];
			Group grpElement = el.elementGroup();
			if( i==0 ){
				grpFloor = Group(grpElement.namePart(0)+"\\"+grpElement.namePart(1));
			}
			else{
				if( grpFloor.name() != Group(grpElement.namePart(0)+"\\"+grpElement.namePart(1)).name() ){
					reportWarning(T("\nElement ")+el.number()+T(" is not part of the same group as the other element!"));
					eraseInstance();
					return;
				}
			}
			//Check if this element is already part of a combination
			TslInst arTsl[] = el.tslInst();
			for( int i=0;i<arTsl.length();i++ ){
				TslInst tsl = arTsl[i];
				if( tsl.scriptName() == "OP_Cmb-Combination" ){
					reportWarning(T("\nElement ")+el.number()+T(" is already part of a combination!"));
					eraseInstance();
					return;
				}
			}
		}
		
		if( arEl.length() > 2 ){
			reportWarning("\nMore than 2 elements selected!\nTSL will be erased!");
			eraseInstance();
			return;
		}
	}
	//Elements selected (1 or 2)
	_Element.append(arEl);
	
	//Link it to the table if the table is present
	//Name of table tsl
	String sTableTSLName = "OP_Cmb-CombinationManager";
	//Collect from empty group
	Entity ents[] = grpFloor.collectEntities(TRUE,TslInst(),_kModelSpace);
	//Go over the instances
	for (int i = 0; i < ents.length();i++){
		TslInst tsl = (TslInst)ents[i];
		if( tsl.bIsValid() ){
			if( tsl.scriptName() == sTableTSLName ){
				_Map.setEntity("TableTSL", tsl);
			}
		}
	}

	//End of insert
	return;
}

//Check if there are elements selected
if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

//Add this tsl to the _Map of the table tsl and trigger the table tsl
if( _Map.hasEntity("TableTSL") ){
	Entity entTableTsl = _Map.getEntity("TableTSL");
	TslInst tableTsl = (TslInst)entTableTsl;
	if( tableTsl.bIsValid() ){
		//Get the map of the table tsl
		Map mapTableTsl = tableTsl.map();
		//Add this instance to the map
		mapTableTsl.setEntity(_ThisInst.handle(),_ThisInst);
		//Store the map to the table tsl again
		tableTsl.setMap(mapTableTsl);
		//Trigger the table tsl.
		tableTsl.transformBy(0 * _XW);
		_Map.removeAt("TableTSL", TRUE);
	}
}
Display dp(-1);
dp.dimStyle(sDimStyle);

//Width and length of combined element
String sDescription;
double dWidth = 0;
double dLength = 0;
String sRoofAngle;
String sShape;
String sValleyAngle;
String sRidgeAngle;

//PlaneProfiles of the elements
PlaneProfile arPpEl[0];
Element arEl[0];
for( int e=0;e<_Element.length();e++ ){
	//Selected element
	Element el = _Element[e];
	
	//Coordinate system
	CoordSys csEl = el.coordSys();
	Vector3d vx = csEl.vecX();
	Vector3d vy = csEl.vecY();
	Vector3d vz = csEl.vecZ();
	
	//PlaneProfile used to describe the element
	PlaneProfile ppEl(csEl);
	PlaneProfile ppBm(csEl);
	PlaneProfile ppSh(csEl);
	//Plane through origin of element
	Plane pnEl(csEl.ptOrg(), vz);
	
	//Lines used to order points
	Line lnX(csEl.ptOrg(), vx);
	Line lnY(csEl.ptOrg(), vy);
	
	//Assign this tsl to the selected elements
	if( e == 0 ){
		//Assign this tsl to the elements
		assignToElementGroup(el, TRUE);
	}
	else{
		assignToElementGroup(el, FALSE);
	}
	
	//Add element to _Map
	String sElNumber = el.number();
	_Map.setEntity("Element "+(e+1), el);
	_Map.setString("Element "+(e+1), sElNumber);
	
	//Description
	sDescription = el.code();

	//GenBeam
	GenBeam arGBm[] = el.genBeam();

	//Combination
	if( nCmbType == 0 ){//Combination in width
		//Width and length
		//Collect alll vertices of the genBeams of the element
		Point3d arPtEl[0];
		for( int i=0;i<arGBm.length();i++ ){
			GenBeam gBm = arGBm[i];
			if( arNFilterZoneIndex.find(gBm.myZoneIndex()) != -1 )continue; 
			arPtEl.append(gBm.realBody().allVertices());
		}
		//Order those points in the element X and element Y direction
		Point3d arPtElX[] = lnX.orderPoints(arPtEl);
		if( arPtElX.length() < 2 )continue;
		Point3d arPtElY[] = lnY.orderPoints(arPtEl);
		if( arPtElY.length() < 2 )continue;
		
		//Extreme points
		Point3d ptMaxX = arPtElX[arPtElX.length() - 1];
		Point3d ptMinX = arPtElX[0];
		Point3d ptMaxY = arPtElY[arPtElY.length() - 1];
		Point3d ptMinY = arPtElY[0];
		//Length and width
		double dElWidth = abs(csEl.vecX().dotProduct(ptMaxX - ptMinX));
		dWidth += dElWidth;
		double dElLength = abs(csEl.vecY().dotProduct(ptMaxY - ptMinY));
		if( dElLength > dLength ){
			dLength = dElLength;
		}
		
		//RoofAngle
		double dRoofAngle = _ZW.angleTo(csEl.vecZ(), csEl.vecX());
		String sThisRoofAngle;
		sThisRoofAngle.formatUnit(dRoofAngle, 2, 0);
		if( e>0 && sThisRoofAngle != sRoofAngle ){
			reportWarning("Different roof angles! Combination is not possible!");
			eraseInstance();
			return;
		}
		sRoofAngle = sThisRoofAngle;
		
		//Shape
		if( e == 0 ){
			//Collect alll vertices of the genBeams of the element
			GenBeam arGBm[] = el.genBeam();
			Point3d arPtEl[0];
			for( int i=0;i<arGBm.length();i++ ){
				GenBeam gBm = arGBm[i];
				if( arNFilterZoneIndex.find(gBm.myZoneIndex()) != -1 )continue; 
				arPtEl.append(gBm.realBody().allVertices());
			}
			
			Line lnY(csEl.ptOrg(), csEl.vecY());
			Point3d arPtElY[] = lnY.orderPoints(arPtEl);
			if( arPtElY.length() < 2 )continue;
			
			double dMinEl = csEl.vecY().dotProduct(arPtElY[0] - el.ptOrg());
			double dMaxEl = csEl.vecY().dotProduct(arPtElY[arPtElY.length() - 1] - el.ptOrg());
	
			//Determine shape
			//Shape: |--|, ||--|, |--/, ||--/, /--|, /--/, \--/
			//NOK-I
			//NOK-U
			//NOK-W
			//GOOT-I
			//GOOT-U
			//GOOT-W
			//GOOT-M
			double dMinText;
			double dMaxText;
			String sMinText;
			String sMaxText;
			int bMinTextSet = FALSE;
			int bMaxTextSet = FALSE;
			ElemText arElemText[] = el.elemTexts();
			for( int j=0;j<arElemText.length();j++ ){
				ElemText elemText = arElemText[j];
				String sText = elemText.text();
				Point3d ptText = elemText.ptOrg();
				
				double dDistText = el.vecY().dotProduct(ptText - el.ptOrg());
				
				String sDetail = sText.token(0, "_");
				if( sDetail == "GOOT" ){
					if( !bMinTextSet ){
						bMinTextSet = TRUE;
						dMinText = dDistText;
						sMinText = sText.token(1, "_");				
					}
					else{
						if( (dMinText - dDistText) > dEps ){
							dMinText = dDistText;
							sMinText = sText.token(1, "_");
						}				
					}
				}
				else if( sDetail == "NOK" ){
					if( !bMaxTextSet ){
						bMaxTextSet = TRUE;
						dMaxText = dDistText;
						sMaxText = sText.token(1, "_");
					}
					else{
						if( (dDistText - dMaxText) > dEps ){
							dMaxText = dDistText;
							sMaxText = sText.token(1, "_");
						}
					}
				}
			}
			if( (dMinEl - dMinText) < 0 ){
				sMinText = "I";
			}
			if( (dMaxEl - dMaxText) > 0 ){
				sMaxText = "I";
			}
			
			String arSMinText[] = {"I", "U", "W", "M"};
			String arSMinShape[] = {"|", "||", "\\", "/"};
			String arSMaxText[] = {"I", "U", "W"};
			String arSMaxShape[] = {"|", "||", "/"};
			sShape = arSMinShape[ arSMinText.find(sMinText,0) ] + "--" + arSMaxShape[ arSMaxText.find(sMaxText,0) ];
			if( el.information().token(1) != "" ){
				sShape = "||--|";
				sMinText = "||";
				sMaxText = "|";
			}
		
			//RoofAngle
			double dRoofAngle = _ZW.angleTo(csEl.vecZ(), csEl.vecX());
			sRoofAngle.formatUnit(dRoofAngle, 2, 0);
		
			String arShapeRidgeValleyAngleMapping[] = {"I", "U"};
			double dValleyAngle = dRoofAngle;
			sValleyAngle.formatUnit(dValleyAngle,2,0);
			if( arShapeRidgeValleyAngleMapping.find(sMinText) != -1 ){
				sValleyAngle = "0";
			}
			
			double dRidgeAngle = dRoofAngle;
			sRidgeAngle.formatUnit(dRidgeAngle,2,0);
			if( arShapeRidgeValleyAngleMapping.find(sMaxText) != -1 ){
				sRidgeAngle = "0";
			}
		}
		
		//Visualize combination
		//Cross
		Plane pnElZ(csEl.ptOrg(), csEl.vecZ());
		Point3d ptBL = ptMinX + vy * vy.dotProduct(ptMinY - ptMinX);
		Point3d ptBR = ptMaxX + vy * vy.dotProduct(ptMinY - ptMaxX);
		Point3d ptTR = ptMaxX + vy * vy.dotProduct(ptMaxY - ptMaxX);
		Point3d ptTL = ptMinX + vy * vy.dotProduct(ptMaxY - ptMinX);
		Point3d ptCentre = .25 * (ptBL + ptBR + ptTR + ptTL);
		LineSeg lnSegBLtoTR(ptBL, ptTR);
		dp.draw(lnSegBLtoTR);
		LineSeg lnSegBRtoTL(ptBR, ptTL);
		dp.draw(lnSegBRtoTL);
		//Txt
		String sTxt = sElNumber;
		if( _Element.length() == 2 ){
			if( e==0 ){
				sTxt += "      -      "+_Element[1].number();
			}
			else{
				sTxt = _Element[0].number() + "      -      " + sTxt;
			}
		}
		dp.draw(sTxt, ptCentre, csEl.vecY(), -csEl.vecX(), 0, 0, _kDeviceX);
	}
	else{//Combination in length
		ppEl = el.profNetto(0);
		ppEl.shrink(-U(10));
		ppEl.shrink(U(10));
		
		arPpEl.append(ppEl);
		//ppEl.vis(e);
		arEl.append(el);
		
		dp.draw(ppEl);
	}
}

if( nCmbType == 1 ){//Combination in length
	//Coordys used to visualize and calculate combination in
	CoordSys csCmb(_Pt0, _XW, _YW, _ZW);
	
	//Combination
	PlaneProfile ppCmb(csCmb);
	if( arPpEl.length() == 0 ){
		reportWarning(T("\nNo profiles for selected elements found!"));
		return;
	}
	
	//Main plane profile
	PlaneProfile ppMain = arPpEl[0];
	CoordSys csMain = ppMain.coordSys();
	
	//Transformation coordSys
	CoordSys csTrans;
	//Set to transform main to specified location
	csTrans.setToAlignCoordSys(csMain.ptOrg(), csMain.vecX(), csMain.vecY(), csMain.vecZ(), csCmb.ptOrg(), csCmb.vecX(), csCmb.vecY(), csCmb.vecZ());
	//Transform main
	ppMain.transformBy(csTrans);

	//Go over rest of profiles
	for( int i=1;i<arPpEl.length();i++ ){
//		Element el = arEl[i];
//		CoordSys csEl = el.coordSys();
		
		PlaneProfile ppThis = arPpEl[i];
		Point3d arPtThis[] = ppThis.getGripVertexPoints();
		CoordSys csThis = ppThis.coordSys();
		
		Point3d arPtMain[] = ppMain.getGripVertexPoints();
		for( int j=0;j<arPtMain.length();j++ ){
			Point3d ptMain = arPtMain[j];
			
			dp.color(j);
			dp.draw(ppMain, _kDrawFilled);
			
			for( int k=0;k<arPtThis.length();k++ ){
				Point3d ptThis = arPtThis[k];
				ppThis = arPpEl[i];
				csThis = ppThis.coordSys();
				csTrans.setToAlignCoordSys(ptThis, csThis.vecX(), csThis.vecY(), csThis.vecZ(), ptMain, csCmb.vecX(), csCmb.vecY(), csCmb.vecZ());
				ppThis.transformBy(csTrans);

				ppThis.shrink(U(1));
				//if( ppThis.intersectWith(ppMain) )continue;
							
				dp.color(k);
				dp.draw(ppThis);
			}
		}
	}
}

//Add gap when it is a combination
if( _Element.length() == 2 ){
	dWidth += dGapBetweenElements;
}

//Check if it is a valid width
if( (dWidth - dEps) > dOptimizedWidth ){
	reportWarning(T("Total width of selected element(s) ("+dWidth+") is over the optimized width! This must be changed."));
	eraseInstance();
	return;
}

_Map.setString("Description", sDescription);
_Map.setDouble("Width", dWidth);
_Map.setDouble("Optimized width", dOptimizedWidth);
_Map.setDouble("Length", dLength);
_Map.setString("EdgeDetail", sShape);
_Map.setString("RoofAngle", sRoofAngle);
_Map.setString("ValleyAngle", sValleyAngle);
_Map.setString("RidgeAngle", sRidgeAngle);








#End
#BeginThumbnail






#End
