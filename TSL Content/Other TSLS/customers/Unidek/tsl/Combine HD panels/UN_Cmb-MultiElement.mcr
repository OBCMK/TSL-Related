#Version 7
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
27.05.2009  -  version 1.4





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 4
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
* date: 20.03.2008
* version 0.1: Pilot version
* date: 31.03.2008
* version 0.2: Layout change
* date: 09.05.2008
* version 0.3: 	Make it part of one group
* date: 06.06.2008
* version 1.0: 	Calculate edge detail, ridge & valley angles
* date: 30.06.2008
* version 1.1: 	Add info to console of this multi-element
* date: 30.06.2008
* version 1.2: Visualize multi element on a new location
* date: 22.07.2008
* version 1.3: 	Update during test on location 21.7.2008
* date: 27.05.2009
* version 1.4: 	Round angles to 2 decimals; valley angle = 90-roof angle
*
*/
//Epsylon value; units used in tsl are mm
double dEps = Unit(.01,"mm");

//Exclude these zones when the element is comared to other elements
int arNFilterZoneIndex[] = {
	0,
	4,
	5
};

//Name of multi-element
PropString sCode(0, "01", T("Code"));

//Dimensionstyle
PropString sDimStyle(1, _DimStyles, T("Dimension style"));

//Insert
if( _bOnInsert ){
	//Show dialog once
	showDialogOnce();

	//Select the element(s) to combine/optimize
	PrEntity ssE(T("Select one or more elements"), ElementRoof());
	
	//Get selected elements
	Element arEl[0];
	Element arSubElements[0];
	Group grpFloor = Group();
	if( ssE.go() ){
		arEl.append(ssE.elementSet());
		
		//Check number of selected elements
		if( arEl.length()==0 ){
			reportWarning(T("No valid elements selected!"));
			eraseInstance();
			return;
		}
		
		//Order the elements..
		Element elSort;
		for(int s1=1;s1<arEl.length();s1++){
			int s11 = s1;
			for(int s2=s1-1;s2>=0;s2--){
				int bSort = arEl[s11].vecX().dotProduct(arEl[s11].ptOrg() - arEl[s2].ptOrg()) < 0;
				if( bSort ){
					elSort = arEl[s2];	arEl[s2] = arEl[s11];	arEl[s11] = elSort;
					
					s11=s2;
				}
			}
		}

		
		
		int nNumberOfSubElements = 0;
		String sSubElements;
		GenBeam arGBmMultiElement[0];
		PlaneProfile ppSelectedElements(arEl[0].coordSys());
		Vector3d vMain = arEl[0].vecZ();
		Vector3d vBeamDirection = arEl[0].vecY();
		for( int i=0;i<arEl.length();i++ ){
			Element el = arEl[i];
			
			//Check if elements are in the same group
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
			
			//Check if the elements are in the same plane
			if( !el.vecZ().isCodirectionalTo(vMain) ){
				reportWarning(T("Selected elements must be in same same roofplane!"));
				eraseInstance();
				return;
			}
				
			//Check if this element is already part of a combination
			TslInst arTsl[] = el.tslInst();
			for( int i=0;i<arTsl.length();i++ ){
				TslInst tsl = arTsl[i];
				if( tsl.scriptName() == "UN_Cmb-MultiElement" ){
					reportWarning(T("\nElement ")+el.number()+T(" is already part of a multi-element!"));
					eraseInstance();
					return;
				}
			}
			
			//Add number to sSubElements
			if( nNumberOfSubElements == 0 ){
				sSubElements += el.number();
			}
			else{
				sSubElements += ("_"+el.number());
			}
			
			//Add to list of subelements
			arSubElements.append(el);
								
			//Add outline to big plane profile
			ppSelectedElements.unionWith(el.profBrutto(0));
			
			//Add genBeam of subElement to array that will be assigned to multiElement
			arGBmMultiElement.append(el.genBeam());
			
			//Increase number of subelements
			nNumberOfSubElements++;
		}
		
		//Check if the elements are next to each other
		//Remove edges close to each other
		ppSelectedElements.shrink(-U(10));
		ppSelectedElements.shrink(U(10));
		//number of rings must be 1 now
		PLine arPlSelectedElements[] = ppSelectedElements.allRings();
		int arBPlSelectedElementsIsRing[] = ppSelectedElements.ringIsOpening();
		if( arPlSelectedElements.length() > 1 ){
			reportWarning(T("Elements should be next to each other!"));
			eraseInstance();
			return;
		}
		
		//Find outline for multiElement
		PLine plMultiElement;
		int bOuterRingFound = FALSE;
		for( int i=0;i<arPlSelectedElements.length();i++ ){
			PLine pl = arPlSelectedElements[i];
			int bIsRing = arBPlSelectedElementsIsRing[i];
			if( !bIsRing ){
				plMultiElement = pl;
				bOuterRingFound = TRUE;
				break;
			}
		}
		if( !bOuterRingFound ){
			reportWarning(T("No outerring found!\nMulti-Element could not be created."));
			eraseInstance();
			return;
		}
		
		//Insertion point
		_Pt0 = getPoint(T("Select point to visualize the multi-element"));
		
		//CoordSys
		CoordSys csMultiEl(arSubElements[0].coordSys());
		Vector3d vx = csMultiEl.vecX();
		Vector3d vy = csMultiEl.vecY();
		Vector3d vz = csMultiEl.vecZ();
		
		//CoordSys to transform entities to the visualization location
		CoordSys csToVisualization;
		csToVisualization.setToAlignCoordSys(csMultiEl.ptOrg(), vx, vy, vz, _Pt0, _XW, _YW, _ZW);
				
		//Create group
		Group grpMultiElement = grpFloor;
		grpMultiElement.setNamePart(1, grpFloor.namePart(1) + "-ME");
		grpMultiElement.setNamePart(2, "ME-"+sCode+"-"+sSubElements);
		
		//Create Multi-Element
		plMultiElement.transformBy(csToVisualization);
		ElementRoof elMultiElement;
		elMultiElement.dbCreate(grpMultiElement, plMultiElement);
		elMultiElement.setVecY(_YW);
		elMultiElement.setSubType(sCode);
		
//		
//		//Add Entities
//		for( int i=0;i<arGBmMultiElement.length();i++ ){
//			GenBeam gBm = arGBmMultiElement[i];
//			//Add it to the right zone index
//			gBm.assignToElementGroup(elMultiElement, FALSE, gBm.myZoneIndex(), 'Z');
//		}
		
		//Add to _Map
//		_Map.setString("MultiElementGroupName", grpMultiElement.name());
		_Map.setEntity("MultiElement", elMultiElement);
	}
	//Elements selected (1 or 2)
	_Element.append(arSubElements);
	
	//Link it to the table if the table is present
	//Name of table tsl
	String sTableTSLName = "UN_Cmb-MultiElementManager";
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
//Set code readonly
sCode.setReadOnly(TRUE);

//Check if there are elements selected
if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

//Get MultiElement
Element elMultiElement;
if( _Map.hasEntity("MultiElement") ){
	Entity entMultiElement = _Map.getEntity("MultiElement");
	elMultiElement = (Element)entMultiElement;
}
_Pt0 = elMultiElement.ptOrg();

//Group grpMultiElement;
//if( _Map.hasString("MultiElementGroupName") ){
//	String sMultiElementGroupName = _Map.getString("MultiElementGroupName");
//	grpMultiElement = Group(sMultiElementGroupName);
//}
//grpMultiElement.addEntity(_ThisInst);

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

//CoordSys
CoordSys csMultiEl(_Element[0].coordSys());
Vector3d vx = csMultiEl.vecX();
Vector3d vy = csMultiEl.vecY();
Vector3d vz = csMultiEl.vecZ();

//CoordSys to transform entities to the visualization location
CoordSys csToVisualization;
csToVisualization.setToAlignCoordSys(csMultiEl.ptOrg(), vx, vy, vz, _Pt0, _XW, _YW, _ZW);

//Line X
Line lnX(csMultiEl.ptOrg(), csMultiEl.vecX());
//Line Y
Line lnY(csMultiEl.ptOrg(), csMultiEl.vecY());

//All points of the element
Point3d arPtAllElements[0];
String sSubElements;
String sDescription;
String sRoofAngle;
String sShape;
String sValleyAngle;
String sRidgeAngle;
for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
	CoordSys csEl = el.coordSys();
	
	//Assign this tsl to the elements
	assignToElementGroup(el, FALSE, 5, 'T');

	//Description
	sDescription = el.code();
	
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
		sRoofAngle.formatUnit(dRoofAngle, 2, 2);
	
		String arShapeRidgeValleyAngleMapping[] = {"I", "U"};
		double dValleyAngle = 90-dRoofAngle;
		sValleyAngle.formatUnit(dValleyAngle,2,2);
		if( arShapeRidgeValleyAngleMapping.find(sMinText) != -1 ){
			sValleyAngle = "0";
		}
		
		double dRidgeAngle = dRoofAngle;
		sRidgeAngle.formatUnit(dRidgeAngle,2,2);
		if( arShapeRidgeValleyAngleMapping.find(sMaxText) != -1 ){
			sRidgeAngle = "0";
		}
	}

	//Collect all points
	GenBeam arGBm[] = el.genBeam();
	Point3d arPtEl[0];
	for( int i=0;i<arGBm.length();i++ ){
		GenBeam gBm = arGBm[i];
							
		Body bdGBm = gBm.realBody();
		bdGBm.transformBy(csToVisualization);
		dp.elemZone(elMultiElement, gBm.myZoneIndex(), 'Z');
		dp.color(gBm.color());
		dp.draw(bdGBm);
		
		if( arNFilterZoneIndex.find(gBm.myZoneIndex()) != -1 )continue; 
		arPtEl.append(gBm.realBody().allVertices());
	}
	arPtAllElements.append(arPtEl);
	
	if( e==0 ){
		sSubElements += 	el.number();
	}
	else{
		sSubElements += 	"-"+el.number();
	}
}
//Order those points in the element X and element Y direction
Point3d arPtElX[] = lnX.orderPoints(arPtAllElements);
if( arPtElX.length() < 2 )return;
Point3d arPtElY[] = lnY.orderPoints(arPtAllElements);
if( arPtElY.length() < 2 )return;
	
//Extreme points
Point3d ptMaxX = arPtElX[arPtElX.length() - 1];
Point3d ptMinX = arPtElX[0];
Point3d ptMaxY = arPtElY[arPtElY.length() - 1];
Point3d ptMinY = arPtElY[0];
//Length and width
double dWidth = abs(csMultiEl.vecX().dotProduct(ptMaxX - ptMinX));
double dLength = abs(csMultiEl.vecY().dotProduct(ptMaxY - ptMinY));

//Visualize combination
assignToElementGroup(elMultiElement, FALSE);
//Cross
Display dpCross(-1);
dpCross.dimStyle(sDimStyle);
dpCross.elemZone(_Element[0], 5, 'T');

Display dpCrossTransformed(-1);
dpCrossTransformed.dimStyle(sDimStyle);
dpCrossTransformed.elemZone(elMultiElement, 5, 'T');

Plane pnElZ(csMultiEl.ptOrg(), csMultiEl.vecZ());
Point3d ptBL = ptMinX + vy * vy.dotProduct(ptMinY - ptMinX);
Point3d ptBR = ptMaxX + vy * vy.dotProduct(ptMinY - ptMaxX);
Point3d ptTR = ptMaxX + vy * vy.dotProduct(ptMaxY - ptMaxX);
Point3d ptTL = ptMinX + vy * vy.dotProduct(ptMaxY - ptMinX);
Point3d ptCentre = .25 * (ptBL + ptBR + ptTR + ptTL);
LineSeg lnSegBLtoTR(ptBL, ptTR);
dpCross.draw(lnSegBLtoTR);
lnSegBLtoTR.transformBy(csToVisualization);
dpCrossTransformed.draw(lnSegBLtoTR);
LineSeg lnSegBRtoTL(ptBR, ptTL);
dpCross.draw(lnSegBRtoTL);
lnSegBRtoTL.transformBy(csToVisualization);
dpCrossTransformed.draw(lnSegBRtoTL);

dpCross.textHeight(3 * dp.textHeightForStyle("www.hsbCAD.com", sDimStyle));
dpCrossTransformed.textHeight(3 * dp.textHeightForStyle("www.hsbCAD.com", sDimStyle));
Point3d ptCode = (ptBL + ptBR)/2 - vy * U(500);
dpCross.draw(sCode, ptCode + vy * U(2000), vx, vy, 0, 0);
ptCode.transformBy(csToVisualization);
dpCrossTransformed.draw(sCode, ptCode, _XW, _YW, 0, 0);

_Map.setString("Description", sDescription + " gekoppeld");
_Map.setString("Code", sCode);
_Map.setString("SubElements", sSubElements);
_Map.setDouble("Width", dWidth);
_Map.setDouble("Length", dLength);
_Map.setString("EdgeDetail", sShape);
_Map.setString("RoofAngle", sRoofAngle);
_Map.setString("ValleyAngle", sValleyAngle);
_Map.setString("RidgeAngle", sRidgeAngle);
/*
//Width and length of combined element
double dWidth = 0;
double dLength = 0;
for( int e=0;e<_Element.length();e++ ){
	//Selected element
	Element el = _Element[e];
	
	//Coordinate system
	CoordSys csEl = el.coordSys();
	Vector3d vx = csEl.vecX();
	Vector3d vy = csEl.vecY();
	Vector3d vz = csEl.vecZ();
	if( e == 0 ){
		_Pt0 = csEl.ptOrg();
	}
	
	//Assign this tsl to the elements
	assignToElementGroup(el, FALSE);
	
	//Add element to _Map
	String sElNumber = el.number();
	_Map.setEntity("Element "+(e+1), el);
	_Map.setString("Element "+(e+1), sElNumber);
		
	//Width and length
	//Collect alll vertices of the genBeams of the element
	GenBeam arGBm[] = el.genBeam();
	Point3d arPtEl[0];
	for( int i=0;i<arGBm.length();i++ ){
		GenBeam gBm = arGBm[i];
		if( arNFilterZoneIndex.find(gBm.myZoneIndex()) != -1 )continue; 
		arPtEl.append(gBm.realBody().allVertices());
	}
	//Order those points in the element X and element Y direction
	Line lnX(csEl.ptOrg(), csEl.vecX());
	Point3d arPtElX[] = lnX.orderPoints(arPtEl);
	if( arPtElX.length() < 2 )continue;
	Line lnY(csEl.ptOrg(), csEl.vecY());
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
			sTxt += "           -           "+_Element[1].number();
		}
		else{
			sTxt = _Element[0].number() + "           -           " + sTxt;
		}
	}
	dp.draw(sTxt, ptCentre, csEl.vecY(), -csEl.vecX(), 0, 0, _kDeviceX);
	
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

_Map.setDouble("Width", dWidth);
_Map.setDouble("Optimized width", dOptimizedWidth);
_Map.setDouble("Length", dLength);








#End
#BeginThumbnail





#End
