#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
07.12.2009  -  version 1.16










#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 16
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates a combination of 2 elements
/// </summary>

/// <insert>
/// Select 1 or 2 elements
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.16" date="07.12.2009"></version>

/// <history>
/// AS - 0.01 - 07.02.2008 	- Pilot version
/// AS - 0.02 - 08.02.2008 	- Create a link to the table
/// AS - 0.03 - 08.03.2008 	- Calculate width based on zone 1
///							- Subtract dEps from width when compared to optimzed width
/// AS - 0.04 - 19.03.2008 	- Visualize combination
/// AS - 0.05 - 31.03.2008 	- Small layout change
/// AS - 0.06 - 09.05.2008 	- Make it part of one group
/// AS - 1.00 - 06.06.2008 	- Calculate roof angle
/// AS - 1.01 - 23.06.2008 	- Shape and valey/ridge angle added
/// AS - 1.02 - 30.06.2008 	- Update after testing UN
/// AS - 1.03 - 30.06.2008 	- Add combinations in length
/// AS - 1.04 - 08.07.2008 	- Visualize combinations
/// AS - 1.05 - 10.07.2008 	- Visualize combinations
/// AS - 1.06 - 21.04.2009 	- Prepare for shopdrawings
/// AS - 1.07 - 23.04.2009 	- Add this tsl and everything drawn by this tsl to the multi-element
///							- Use a small tsl as insertion point
/// AS - 1.08 - 23.04.2009 	- Check if catalog key exists
/// AS - 1.09 - 03.06.2009 	- Solve alignement bug. Change optimized width from 950 into 960
/// AS - 1.10 - 05.06.2009 	- Solve bug on top and bottom points of the different combination options
/// AS - 1.11 - 10.06.2009 	- Add 962 as a width
/// AS - 1.12 - 15.06.2009 	- Add a property to set an extra width
/// AS - 1.13 - 17.06.2009 	- Table must be found in another floorgroup
/// AS - 1.14 - 21.07.2009 	- Set subtype
/// AS - 1.15 - 21.07.2009 	- Use zone 3 as reference for the width and length
/// AS - 1.16 - 07.12.2009 	- Position elements to extremes at width combination
///							- Do not round length (internal property)
/// </hsitory>

//Epsylon value; units used in tsl are mm
double dEps = Unit(.1,"mm");

//Combination Type
String arSCombinationType[] = {T("Width"), T("Length")};
PropString sCombinationType(0, arSCombinationType, T("Combination Type"));

//Exclude these zones when the element is compared to other elements
int arNFilterZoneIndex[] = {
	0,
	4,
	5
};

//Optimized width
double arDOptimizedWidth[] = {U(960), U(1020), U(1215)};
PropDouble dOptWidth(0, arDOptimizedWidth, T("Optimized width"));
PropDouble dExtraWidth(1, U(2), T("|Extra width|"));

//Gap between elements
PropDouble dGapBetweenElements(2, U(5), T("Gap between elements"));

//Maximum length of elements
PropDouble dMaxLength(3, U(8000), T("Maximum length"));

//Dimensionstyle
PropString sDimStyle(1, _DimStyles, T("Dimension style"));

//Offset dimline
PropDouble dDimOffset(4, U(200), T("Offset dimline"));

//Hatch
PropString sHatchPattern(2, _HatchPatterns, T("|Hatch pattern|"));
PropDouble dHatchScale(5, U(10), T("|Hatch scale|"));
PropInt nHatchColor(0, -1, T("|Hatch color|"));


if( _bOnDbCreated ){
	String arSCatalogNames[] = _ThisInst.getListOfCatalogNames();
	if( arSCatalogNames.find(_kExecuteKey) > -1 ){
		setPropValuesFromCatalog(_kExecuteKey);
	}
	else{
		reportMessage(TN("|Catalog name is not found!|"));
		_kExecuteKey = "";
	}
}

int nCombinationType = arSCombinationType.find(sCombinationType,0);
double dOptimizedWidth = dOptWidth + dExtraWidth;

//Insert
if( _bOnInsert ){
	
	//Showdialog
	if (_kExecuteKey=="")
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
	
	//Link it to the table if the table is present find insertion point for the combination
	int bInsertPointFound = FALSE;
	String sInsertPointTslName = "OP_Cmb-InsertPoint";
	TslInst tslInsertPoint;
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
			if( tsl.scriptName() == sInsertPointTslName ){
				tslInsertPoint = tsl;
				_Pt0 = tsl.ptOrg();
				bInsertPointFound = TRUE;
			}
		}
	}
	
	if( !bInsertPointFound ){
		_Pt0 = getPoint(T("Select a point to visualize the combination"));
		
		String strScriptName = sInsertPointTslName; // name of the script
		Vector3d vecUcsX(1,0,0);
		Vector3d vecUcsY(0,1,0);
		Beam lstBeams[0];
		Element lstElements[0];
		
		Point3d lstPoints[] = {_Pt0};
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		
		Map mapTsl;
		mapTsl.setString("FloorGroup", grpFloor.name());
		
		tslInsertPoint.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mapTsl);
	}
	
	if( _Element.length() == 0 ){
		eraseInstance();
		return;
	}
	
	tslInsertPoint.setPtOrg(_Pt0 + _XW * 3 * dOptimizedWidth);
	
	//End of insert
	return;
}

//Check if there are elements selected
if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

//Get MultiElement
Element elCombinationElement;
if( _Map.hasEntity("CombinationElement") ){
	Entity entCombinationElement = _Map.getEntity("CombinationElement");
	elCombinationElement = (Element)entCombinationElement;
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

Display dpHatch(nHatchColor);
Hatch hatch(sHatchPattern, dHatchScale);

//general data
String arSMinText[] = {"I", "U", "W", "M"};
String arSMinShape[] = {"|", "||", "\\", "/"};
String arSMaxText[] = {"I", "U", "W"};
String arSMaxShape[] = {"|", "||", "/"};

//Width and length of combined element
String sDescription;
double dWidth = 0;
double dLength = 0;
double dOptimizedLength = 0;
String sRoofAngle;
String sShape;
String sValleyAngle;
String sRidgeAngle;

//Used for length combinations
int bRoundLength = FALSE;
double dRound = U(1); // set to U(50) to round to 50 mm lengths
Point3d arPtTL[0];
Point3d arPtBL[0];
Point3d arPtTR[0];
Point3d arPtBR[0];
double dTL[0];
double dBL[0];
double dTR[0];
double dBR[0];
double arDLeft[0];
double arDRight[0];
int arNZone[] = {1, -1};

//Go over elements
int nNumberOfSubElements = 0;
String sSubElements;
String sSubTypes;
Group grpFloor = Group();
for( int e=0;e<_Element.length();e++ ){
	//Selected element
	Element el = _Element[e];
	
	Group grpElement = el.elementGroup();
	if( e==0 ){
		grpFloor = Group(grpElement.namePart(0)+"\\"+grpElement.namePart(1));
	}
	else{
		if( grpFloor.name() != Group(grpElement.namePart(0)+"\\"+grpElement.namePart(1)).name() ){
			reportWarning(T("\nElement ")+el.number()+T(" is not part of the same group as the other element!"));
			eraseInstance();
			return;
		}
	}
	
	//Coordinate system
	CoordSys csEl = el.coordSys();
	Vector3d vx = csEl.vecX();
	Vector3d vy = csEl.vecY();
	Vector3d vz = csEl.vecZ();
	
	Line lnX(csEl.ptOrg(), vx);
	Line lnY(csEl.ptOrg(), vy);

	//Add number to sSubElements
	if( nNumberOfSubElements == 0 ){
		sSubElements += el.number();
		sSubTypes +=el.subType();
	}
	else{
		sSubElements += ("_"+el.number());
		sSubTypes +=("/"+el.subType());
	}
	
	//Increase number of subelements
	nNumberOfSubElements++;
	
	//Add element to _Map
	String sElNumber = el.number();
	_Map.setEntity("Element "+(e+1), el);
	_Map.setString("Element "+(e+1), sElNumber);
	
	//Description
	sDescription = el.code();
	
	//Width and length
	//Collect alll vertices of the genBeams of the element
	GenBeam arGBm[] = el.genBeam();
	Sheet arSh[] = el.sheet();
	for( int i=0;i<arGBm.length();i++ ){
		GenBeam gBm = arGBm[i];
		Sheet sh = (Sheet)gBm;
		if( sh.bIsValid() )arSh.append(sh);
	}
	
	//Find points for outline element
	PLine plEl(vz);
	plEl = el.plEnvelope();
	
	Point3d arPtElOutline[] = plEl.vertexPoints(TRUE);
	Point3d arPtElOutlineX[] = lnX.projectPoints(arPtElOutline);
	arPtElOutlineX = lnX.orderPoints(arPtElOutline);
	
	if( arPtElOutlineX.length() < 2 ){
		eraseInstance();
		return;
	}
	
	Point3d ptLeft = arPtElOutlineX[0];
	Point3d ptRight = ptLeft+vx*dOptimizedWidth;//arPtElOutlineX[arPtElOutlineX.length() - 1];
	
	Plane pnEl(csEl.ptOrg(), vz);
	
	Beam arBm[] = el.beam();
	Beam arBmRafter[0];
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		if( bm.type() == _kDakCenterJoist ){
			arBmRafter.append(bm);
		}
	}
	
	PlaneProfile ppEl(csEl);
	ppEl = el.profNetto(3);
	ppEl.unionWith(el.profNetto(-1));
	
//	for( int i=0;i<arGBm.length();i++ ){
//		GenBeam gBm = arGBm[i];//arBmRafter[i];
//		
//		PlaneProfile arPpGBmFace[0];
//		PlaneProfile ppBm = gBm.envelopeBody(TRUE, TRUE).shadowProfile(pnEl);
////		ppBm.vis(3);
//		PlaneProfile ppGBmTopFace = gBm.envelopeBody(TRUE, TRUE).extractContactFaceInPlane(pnEl, U(1000));
//		PlaneProfile ppGBmBottomFace = gBm.envelopeBody(TRUE, TRUE).extractContactFaceInPlane(Plane(el.ptOrg() - vz * U(500), vz), U(1000));
////		ppBmTopFace.vis(1);
////		ppBmBottomFace.vis(1);
//		arPpGBmFace.append(ppGBmTopFace);
//		arPpGBmFace.append(ppGBmBottomFace);
//		for( int j=0;j<arPpGBmFace.length();j++ ){
//			PlaneProfile ppGBmFace = arPpGBmFace[j];ppGBmFace.vis(j);
//		
//			Point3d arPtEdge[] = ppGBmFace.getGripEdgeMidPoints();
//			int arNIndex[0];
//			for( int k=0;k<arPtEdge.length();k++ ){
//				Point3d ptEdge = arPtEdge[k];
//				arNIndex.append(k);			
//			}
//			//sort points left to right
//			for(int s1=1;s1<arPtEdge.length();s1++){
//				int s11 = s1;
//				for(int s2=s1-1;s2>=0;s2--){
//					int bSort = vx.dotProduct(arPtEdge[s11] - arPtEdge[s2]) < 0;
//					if( bSort ){
//						arNIndex.swap(s2, s11);
//						arPtEdge.swap(s2, s11);
//							
//						s11=s2;
//					}
//				}
//			}
//	
//			int nIndexLeft = arNIndex[0];
//			int nIndexRight = arNIndex[arNIndex.length() - 1];
//			Point3d ptLeftEdge = arPtEdge[0];
//			Point3d ptRightEdge = arPtEdge[arPtEdge.length() -1];
////			ptLeftEdge.vis(5);
////			ptRightEdge.vis(5);
//			int nPtLeftMoved = ppGBmFace.moveGripEdgeMidPointAt(nIndexLeft, Vector3d(ptLeft - ptLeftEdge));
//			int nPtRightMoved = ppGBmFace.moveGripEdgeMidPointAt(nIndexRight, Vector3d(ptRight - ptRightEdge));
////			ppBm.vis(1);
//			ppEl.unionWith(ppGBmFace);ppEl.vis(j);
//		}
//	}
	ppEl.vis(1);
	Point3d arPtEl[] = ppEl.getGripVertexPoints();
	
	//Order those points in the element X and element Y direction
	Point3d arPtElX[] = lnX.projectPoints(arPtEl);
	arPtElX = lnX.orderPoints(arPtEl,U(1));
	if( arPtElX.length() < 2 )continue;
	Point3d arPtElY[] = lnY.projectPoints(arPtEl);
	arPtElY = lnY.orderPoints(arPtEl,U(1));
	if( arPtElY.length() < 2 )continue;
	
	//Extreme points
	Point3d ptMaxX = arPtElX[arPtElX.length() - 1];
	Point3d ptMinX = arPtElX[0];
	Point3d ptMaxY = arPtElY[arPtElY.length() - 1];
	Point3d ptMinY = arPtElY[0];
	
	double dElWidth = abs(csEl.vecX().dotProduct(ptMaxX - ptMinX));
	double dElLength = abs(csEl.vecY().dotProduct(ptMaxY - ptMinY));

	if( (dElWidth > dOptimizedWidth) && (abs(dElWidth - dOptimizedWidth) > dEps) ){
		reportWarning(TN("|Element width is| ")+dElWidth+" mm"+TN("|Cannot optimize this to| :")+dOptimizedWidth+" mm");
		eraseInstance();
		return;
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
	
	if( nCombinationType == 0 ){//Width
		//Length and width
		dWidth += dElWidth;
		if( dElLength > dLength ){
			dLength = dElLength;
			dOptimizedLength = dLength;
		}
	}
	else{//Length combination
		dWidth = dOptimizedWidth;
		sShape = "|--|";
		sValleyAngle = "0";
		sRidgeAngle = "0";
		
		if(_Element.length() == 1){
			//Calculate length
			dLength = dElLength;
			if( bRoundLength ){
				dOptimizedLength = int(dLength/dRound + 1) * dRound;
				if( abs( int(dLength/dRound)/(dLength/dRound) - 1 ) < dEps ){
					dOptimizedLength = int(dLength/dRound) * dRound;
				}
			}
			else{
				dOptimizedLength  = dLength;
			}
			dWidth = dOptimizedWidth;	
		}
		else{
			if(_Element.length() != 2) return;
			
			Point3d arPtSh[0];
			for(int i=0;i<arSh.length();i++){
				Sheet sh = arSh[i];
				if( arNZone.find(sh.myZoneIndex()) != -1 ){
					arPtSh.append(sh.realBody().allVertices());
				}
			}
			
			Plane pn(el.ptOrg(), vz);
			arPtSh = pn.projectPoints(arPtSh);
			
			Point3d arPtLeft[0];
			Point3d arPtRight[0];
			double dLeft;
			double dRight;
			int bLeftRightSet = FALSE;
			for(int i=0;i<arPtEl.length();i++){
				Point3d pt = arPtEl[i];pt.vis(i);
				double dDist = vx.dotProduct(pt - el.ptOrg());
				
				if( !bLeftRightSet ){
					bLeftRightSet = TRUE;
					dLeft = dDist;
					dRight = dDist;
					arPtLeft.append(pt);
					arPtRight.append(pt);
				}
				else{
					if( (dLeft - dDist) > dEps ){
						arPtLeft.setLength(0);
						arPtLeft.append(pt);
						dLeft = dDist;
					}
					if( abs(dLeft - dDist) < dEps ){
						arPtLeft.append(pt);
					}
					if( (dDist - dRight) > dEps ){
						arPtRight.setLength(0);
						arPtRight.append(pt);
						dRight = dDist;
					}
					if( abs(dDist - dRight) < dEps ){
						arPtRight.append(pt);
					}
				}
			}
				
			Point3d ptTL;
			Point3d ptBL;
			double dTopL;
			double dBotL;
			int bTopBotLSet = FALSE;
			for(int i=0;i<arPtLeft.length();i++){
				Point3d pt = arPtLeft[i];
				double dDist = vy.dotProduct( pt - el.ptOrg() );
				if( !bTopBotLSet ){
					bTopBotLSet = TRUE;
					dTopL = dDist;
					dBotL = dDist;
					ptTL = pt;
					ptBL = pt;
				}
				else{
					if( (dDist - dTopL) > dEps ){
						dTopL = dDist;
						ptTL = pt;
					}
					if( (dBotL - dDist) > dEps ){
						dBotL = dDist;
						ptBL = pt;
					}
				}
			}
			
			Point3d ptTR;
			Point3d ptBR;
			double dTopR;
			double dBotR;
			int bTopBotRSet = FALSE;
			for(int i=0;i<arPtRight.length();i++){
				Point3d pt = arPtRight[i];
				double dDist = vy.dotProduct( pt - el.ptOrg() );
				if( !bTopBotRSet ){
					bTopBotRSet = TRUE;
					dTopR = dDist;
					dBotR = dDist;
					ptTR = pt;
					ptBR = pt;
				}
				else{
					if( (dDist - dTopR) > dEps ){
						dTopR = dDist;
						ptTR = pt;
					}
					if( (dBotR - dDist) > dEps ){
						dBotR = dDist;
						ptBR = pt;
					}
				}
			}
			if( !bTopBotRSet || !bTopBotLSet ){
				reportWarning("\nInvalid sheet in "+el.number());
				return;
			}
			
			ptTL.vis(1);
			ptBL.vis(3);
			ptTR.vis(6);
			ptBR.vis(5);
			arPtTL.append(ptTL);
			arPtBL.append(ptBL);
			arPtTR.append(ptTR);
			arPtBR.append(ptBR);	
			
			Point3d arPtElVertices[] = {ptTL, ptBL, ptBR, ptTR};
		
			double dLTopL = vy.dotProduct(ptTL - el.ptOrg());
			double dLTopR = vy.dotProduct(ptTR - el.ptOrg());
			double dLBotL = vy.dotProduct(ptBL - el.ptOrg());
			double dLBotR = vy.dotProduct(ptBR - el.ptOrg());
			
			double dLDeltaTopR;
			double dLDeltaBotR;
			double dLDeltaTopL;
			double dLDeltaBotL;
			
			for(int k=0;k<(arPtElVertices.length()-1);k++){
				Point3d ptThis = arPtElVertices[k];
				Point3d ptNext = arPtElVertices[k+1];
				
				Vector3d vLine = ptThis - ptNext;
				vLine.normalize();
				vLine.vis(ptNext,1+2*e);
				Vector3d vPerp = vz.crossProduct(vLine);
				vPerp.normalize();
				
				double dVpX = vx.dotProduct(vPerp);
				double dLineX = vx.dotProduct(vLine);

				if( abs(dVpX - 1) < U(0.001) ){
					//Vertical right
					double dDTR = vy.dotProduct( ptNext - el.ptOrg() );
					double dDBR = vy.dotProduct( ptThis - el.ptOrg() );
					if( (dDTR - dLTopR) > dEps ){
						dLTopR = dDTR;
					}
					if( (dLBotR - dDBR) > dEps ){
						dLBotR = dDBR;
					}
				}
				else if( abs(dVpX +1) < U(0.001) ){
					//Vertical left
					double dDTL = vy.dotProduct( ptThis - el.ptOrg() );
					double dDBL = vy.dotProduct( ptNext - el.ptOrg() );
					if( (dDTL - dLTopL) > dEps ){
						dLTopL = dDTL;
					}
					if( (dLBotL - dDBL) > dEps ){
						dLBotL = dDBL;
					}
				}
				else if( abs(dVpX) < U(0.001) ){
					if( vLine.isCodirectionalTo(vx) ){
						//Horizontal top
					}
					else{
						//Horizontal bottom
					}
				}
				else if( dVpX > 0 && dVpX < 1 ){
					//Right
					if( dLineX > 0 ){
						//Right top
						double dDeltaY = abs( vy.dotProduct(ptNext - ptThis) );
						double dDeltaX = abs( vx.dotProduct(ptNext - ptThis) );
						double dLDeltaTopRTemp = dDeltaY * (dWidth - dDeltaX) / dDeltaX;
						double dLTemp = dLDeltaTopRTemp + vy.dotProduct(ptNext - el.ptOrg());
						if( (dLTemp - dLTopL) > dEps ){
							dLTopL = dLTemp;
							dLDeltaTopR = dLDeltaTopRTemp;
						}
					}
					else{
						//Right bottom
						double dDeltaY = abs( vy.dotProduct(ptNext - ptThis) );
						double dDeltaX = abs( vx.dotProduct(ptNext - ptThis) );
						double dLDeltaBotRTemp = - dDeltaY * (dWidth - dDeltaX) / dDeltaX;
						double dLTemp = dLDeltaBotRTemp + vy.dotProduct(ptThis - el.ptOrg());
						if( (dLBotL - dLTemp) > dEps ){
							dLBotL = dLTemp;
							dLDeltaBotR = dLDeltaBotRTemp;
						}
					}
				}
				else if( dVpX < 0 && dVpX > -1 ){
					//Left
					if( dLineX > 0 ){
						//Left top
						double dDeltaY = abs( vy.dotProduct(ptNext - ptThis) );
						double dDeltaX = abs( vx.dotProduct(ptNext - ptThis) );
						double dLDeltaTopLTemp = dDeltaY * (dWidth - dDeltaX) / dDeltaX;
						double dLTemp = dLDeltaTopLTemp + vy.dotProduct(ptThis - el.ptOrg());
						if( (dLTemp - dLTopR) > dEps ){
							dLTopR = dLTemp;
							dLDeltaTopL = dLDeltaTopLTemp;
						}
					}
					else{
						//Left bottom
						double dDeltaY = abs( vy.dotProduct(ptNext - ptThis) );
						double dDeltaX = abs( vx.dotProduct(ptNext - ptThis) );
						double dLDeltaBotLTemp = - dDeltaY * (dWidth - dDeltaX) / dDeltaX;
						double dLTemp = dLDeltaBotLTemp + vy.dotProduct(ptNext - el.ptOrg());
						if( (dLBotR - dLTemp) > dEps ){
							dLBotR = dLTemp;
							dLDeltaBotL = dLDeltaBotLTemp;
						}
					}
				}
			}

			double dDeltaBot = dLDeltaBotL;
			if( dLDeltaBotR < dLDeltaBotL ){
				dDeltaBot = dLDeltaBotR;
			}
			double dDeltaTop = dLDeltaTopL;
			if( dLDeltaTopR > dLDeltaTopL ){
				dDeltaTop = dLDeltaTopR;
			}		
			double dDeltaL = dDeltaTop - dDeltaBot;
			
			//1 == Top
			//A == Left
			//2 == Bottom
			//B == Right
			Point3d pt1A = el.ptOrg() + vy * dLTopL;
			pt1A.vis(1);//topleft
			Point3d pt1B = el.ptOrg() + vx * dWidth + vy * dLTopR;	
			pt1B.vis(5);//topright
			Point3d pt2A = el.ptOrg() + vy * dLBotL;	
			pt2A.vis(3);//bottomleft
			Point3d pt2B = el.ptOrg() + vx * dWidth + vy * dLBotR;
			pt2B.vis(4);//bottomright
		
			if( (dElWidth - dOptimizedWidth) > U(1) ){
				String sFirstLast = "eerste";
				if( e==1 ){
					sFirstLast = "tweede";
				}
				reportWarning("Het als "+sFirstLast+" geselecteerde element is te breed.\nDit moet aangepast worden voordat het gecombineerd kan worden.");
				eraseInstance();
				return;
			}
						
			dTL.append(dLTopL);
			dBL.append(dLBotL);
			dTR.append(dLTopR);
			dBR.append(dLBotR);
			
			arDLeft.append(dLTopL - dLBotL);
			arDRight.append(dLTopR - dLBotR);
		}
	}
	
	//Visualize combination
	dpHatch.elemZone(elCombinationElement, 5, 'Z');
	
	dpHatch.draw(ppEl, hatch);
}
	
if( nCombinationType == 0 ){
	//Add gap when it is a combination
	if( _Element.length() == 2 ){
		dWidth += dGapBetweenElements;
	}
	if( _Element.length() == 0 ){
		eraseInstance();
		return;
	}
	CoordSys csEl = _Element[0].coordSys();
	Point3d ptOrgEl = csEl.ptOrg();
	Vector3d vxEl = csEl.vecX();
	Vector3d vyEl = csEl.vecY();
	Vector3d vzEl = csEl.vecZ();
	
	CoordSys csDimTransform;
	Point3d ptVisualization = _Pt0;
	
	double dDimX = 0;
	double dDimY = 0;
	
	double dWidthSubElements = 0;
	for( int i=0;i<_Element.length();i++ ){
		Element el = _Element[i];
		//Draw combination
		Display dpVisualization(-1);
		
		GenBeam arGBm0[] = el.genBeam();
		Point3d arPtEl[0];
		for( int i=0;i<arGBm0.length();i++ ){
			GenBeam gBm = arGBm0[i];
			Body bdGBm = gBm.realBody();
			arPtEl.append(bdGBm.allVertices());
		}
		Line lnX(ptOrgEl, vxEl);
		Line lnY(ptOrgEl, vyEl);
		Point3d arPtElX[] = lnX.orderPoints(arPtEl);
		Point3d arPtElY[] = lnY.orderPoints(arPtEl);
		Point3d ptBL = arPtElX[0] + vyEl * vyEl.dotProduct(arPtElY[0] - arPtElX[0]);
		Point3d ptTR = arPtElX[arPtElX.length() - 1] + vyEl * vyEl.dotProduct(arPtElY[arPtElY.length() - 1] - arPtElX[arPtElX.length() - 1]);
		dWidthSubElements += vxEl.dotProduct(ptTR - ptBL);
		
		if( i == (_Element.length() - 1) && i>0 ){
			double dToRightEdge = dOptimizedWidth - dWidthSubElements; 
			ptVisualization += _XW * dToRightEdge;			
		}
		CoordSys csTransform;
		csTransform.setToAlignCoordSys(
			ptBL, 
			vxEl, vyEl, vzEl, 
			ptVisualization, 
			_XW, _YW, _ZW
		);
		
		Map mapElement;
		mapElement.setEntity("SingleElement", el);
		mapElement.setPoint3d("PtOrg", ptVisualization, _kAbsolute);
		mapElement.setVector3d("VecX", _XW, _kAbsolute);
		mapElement.setVector3d("VecY", _YW, _kAbsolute);
		mapElement.setVector3d("VecZ", _ZW, _kAbsolute);
		
		_Map.setMap(el.number(), mapElement); 
		
		for( int i=0;i<arGBm0.length();i++ ){
			GenBeam gBm = arGBm0[i];
			Body bdGBm = gBm.realBody();
			bdGBm.transformBy(csTransform);
			dpVisualization.color(gBm.color());
			dpVisualization.elemZone(elCombinationElement, gBm.myZoneIndex(), 'Z');
			dpVisualization.draw(bdGBm);
		}
		
		ptVisualization += _XW * (vxEl.dotProduct(ptTR - ptBL) + dGapBetweenElements);
		dWidthSubElements += dGapBetweenElements;
		
		dDimX += vxEl.dotProduct(ptTR - ptBL);
		double dy = vyEl.dotProduct(ptTR - ptBL);
		if( dy > dDimY ){
			dDimY = dy;
		}
		
		if( i==0 ){
			csDimTransform = csTransform;
		}
		else{
			dDimX += dGapBetweenElements;
		}
	}
	
	Point3d arPtDim[] = {ptOrgEl, ptOrgEl + vxEl * dDimX + vyEl * dDimY};
	DimLine dimLineVertical(ptOrgEl - vxEl * dDimOffset, vyEl, -vxEl);
	Dim dimVertical(dimLineVertical, arPtDim, "<>", "<>", _kDimPar, _kDimNone);
	dimVertical.setDeltaOnTop(TRUE);
	dimVertical.transformBy(csDimTransform);
	dp.draw(dimVertical);
	
	DimLine dimLineHorizontal(ptOrgEl - vyEl * dDimOffset, vxEl, vyEl);
	Dim dimHorizontal(dimLineHorizontal, arPtDim, "<>", "<>", _kDimPar, _kDimNone);
	dimHorizontal.setDeltaOnTop(FALSE);
	dimHorizontal.transformBy(csDimTransform);
	dp.draw(dimHorizontal);
}
else if( nCombinationType == 1 && _Element.length() > 1 ){
	//Origin point and vectors
	CoordSys arCsEl[0];
	arCsEl.append(_Element[0].coordSys());
	arCsEl.append(_Element[1].coordSys());
	Point3d arPtOrg[0];
	arPtOrg.append(arCsEl[0].ptOrg());Point3d ptOrg0 = arPtOrg[0];ptOrg0.vis(1);
	arPtOrg.append(arCsEl[1].ptOrg());
	Vector3d arVecX[0];
	arVecX.append(arCsEl[0].vecX());
	arVecX.append(arCsEl[1].vecX());
	Vector3d arVecY[0];
	arVecY.append(arCsEl[0].vecY());
	arVecY.append(arCsEl[1].vecY());
	Vector3d arVecZ[0];
	arVecZ.append(arCsEl[0].vecZ());
	arVecZ.append(arCsEl[1].vecZ());
	
	//Detal values
	double arDDeltaTop[0];
	arDDeltaTop.append(dTR[0] - dTL[0]);
	arDDeltaTop.append(dTR[1] - dTL[1]);
	double arDDeltaBottom[0];
	arDDeltaBottom.append(dBR[0] - dBL[0]);
	arDDeltaBottom.append(dBR[1] - dBL[1]);

	//Try the different options: 4 options
	Point3d arPtTop[4];
	Point3d arPtBottom[4];
	//used for transformation
	Point3d arPtOrgTop[4];
	Vector3d arVecXTop[4];
	Vector3d arVecYTop[4];
	Vector3d arVecZTop[4];
	Point3d arPtOrgBottom[4];
	Vector3d arVecXBottom[4];
	Vector3d arVecYBottom[4];
	Vector3d arVecZBottom[4];

	//-------------------------------- First attempt
	//Second element is rotated positioned on top of first element	
	//Point at top
	arPtTop[0] = arPtOrg[0] + arVecY[0] * (dTL[0] + arDRight[1]);
	if( arDDeltaTop[0] > arDDeltaTop[1] ){
		arPtTop[0] += arVecY[0] * (arDDeltaTop[0] - arDDeltaTop[1]);
	}
	if( arDDeltaBottom[1] > 0 ){
		arPtTop[0] += arVecY[0] * arDDeltaBottom[1];
	}
	
	//transfomation
	arPtOrgTop[0] = arPtTop[0] + arVecX[0] * dOptimizedWidth;
	if( abs(arDDeltaBottom[1]) > dEps && arDDeltaBottom[1] < 0 ){
		arPtOrgTop[0] += arVecY[0] * arDDeltaBottom[1];
	}arPtOrgTop[0].vis(5);
	arVecXTop[0] = -_XW;
	arVecYTop[0] = -_YW;
	arVecZTop[0] = _ZW;
	//Point at bottom
	arPtBottom[0] = arPtOrg[0] + arVecY[0] * dBL[0];
	if( abs(arDDeltaBottom[0]) > dEps && arDDeltaBottom[0] < 0 ){
		arPtBottom[0] += arVecY[0] * arDDeltaBottom[0];
	}
	//transfomation
	arPtOrgBottom[0] = arPtBottom[0];
	if( abs(arDDeltaBottom[0]) > dEps && arDDeltaBottom[0] < 0 ){
		arPtOrgBottom[0] -= arVecY[0] * arDDeltaBottom[0];
	}
	arVecXBottom[0] = _XW;
	arVecYBottom[0] = _YW;
	arVecZBottom[0] = _ZW;
			
	//-------------------------------- Second attempt
	//Second element postitioned on top of first element
	//Point at top
	arPtTop[1] = arPtOrg[0] + arVecY[0] * (dTL[0] + arDLeft[1]);
	if( arDDeltaTop[0] > arDDeltaBottom[1] ){
		arPtTop[1] += arVecY[0] * (arDDeltaTop[0] - arDDeltaBottom[1]);
	}
	if( arDDeltaTop[1] > 0 ){
		arPtTop[1] += arVecY[0] * arDDeltaTop[1];
	}
	//transfomation
	arPtOrgTop[1] = arPtTop[1] - arVecY[0] * arDLeft[1];
	if( arDDeltaTop[1] > 0 ){
		arPtOrgTop[1] -= arVecY[0] * arDDeltaTop[1];
	}
	arVecXTop[1] = _XW;
	arVecYTop[1] = _YW;
	arVecZTop[1] = _ZW;
	//Point at bottom
	arPtBottom[1] = arPtBottom[0];
	//transfomation
	arPtOrgBottom[1] = arPtBottom[0];
	arVecXBottom[1] = arVecXBottom[0];
	arVecYBottom[1] = arVecYBottom[0];
	arVecZBottom[1] = arVecZBottom[0];
	
	//-------------------------------- Third attempt
	//First element rotated below second element
	//Point at top
	arPtTop[2] = arPtOrg[0] + arVecY[0] * arDRight[1];
	if( arDDeltaTop[0] > 0 ){
		arPtTop[2] += arVecY[0] * arDDeltaTop[0];
	}
	//transfomation
	arPtOrgTop[2] = arPtTop[2] - arVecY[0] * arDLeft[1];// - arVecY[0] * arDLeft[0] - arVecX[0] * dOptimizedWidth;
	if( arDDeltaBottom[1] > arDDeltaBottom[0] ){
		arPtOrgTop[2] += arVecY[0] * (arDDeltaBottom[1] - arDDeltaBottom[0]);
	}
	arVecXTop[2] = _XW;
	arVecYTop[2] = _YW;
	arVecZTop[2] = _ZW;
	
	//Point at bottom
	arPtBottom[2] = arPtOrg[0] - arVecY[0] * arDLeft[0];
	if( abs(arDDeltaTop[0]) > dEps && arDDeltaTop[0] > 0 ){
		arPtBottom[2] -= arVecY[0] * arDDeltaTop[1];
	}

	
	//transfomation
	arPtOrgBottom[2] = arPtBottom[2] + arVecX[0] * dOptimizedWidth + arVecY[0] * arDLeft[0];
	if( abs(arDDeltaTop[0]) > dEps && arDDeltaTop[0] < 0 ){
		arPtOrgBottom[2] -= arVecY[0] * arDDeltaTop[0];
	}
	
	arVecXBottom[2] = -_XW;
	arVecYBottom[2] = -_YW;
	arVecZBottom[2] = _ZW;
	
	//-------------------------------- Forth attempt
	//First element rotated below rotated second element
	//Point at top
	arPtTop[3] = arPtOrg[0] + arVecY[0] * arDLeft[1];
	
	if( abs(arDDeltaBottom[1]) > dEps && arDDeltaBottom[1] < 0 ){
		arPtTop[3] -= arVecY[0] * arDDeltaBottom[1];
	}

	//transfomation
	arPtOrgTop[3] = arPtTop[3];
	arVecXTop[3] = -_XW;
	arVecYTop[3] = -_YW;
	arVecZTop[3] = _ZW;
	
	//Point at bottom
	arPtBottom[3] = arPtBottom[2];
	
	arPtOrgBottom[3] = arPtOrgBottom[2];
	arVecXBottom[3] = -_XW;
	arVecYBottom[3] = -_YW;
	arVecZBottom[3] = _ZW;
	
	//Calculate optimized length
	int nOptimalizationIndex = 0;
	dOptimizedLength = abs(arVecY[0].dotProduct(arPtTop[0] - arPtBottom[0]));
	for( int i=1;i<arPtTop.length();i++ ){
		double dThisLength = abs(arVecY[0].dotProduct(arPtTop[i] - arPtBottom[i]));
		if( dThisLength < dOptimizedLength && abs(dThisLength - dOptimizedLength) > dEps ){
			dOptimizedLength = dThisLength;
			nOptimalizationIndex = i;
		}
	}
	dOptimizedLength += dGapBetweenElements;
	if( dOptimizedLength > dMaxLength ){
		reportWarning("Deze combinatie is langer  dan toegestaan is. ("+ "Maximale lengte = "+dMaxLength+")");
		eraseInstance();
		return;
	}
	
	dLength = dOptimizedLength;
	if( bRoundLength ){
		dOptimizedLength = int( dOptimizedLength/dRound + 1) * dRound;
		if( abs( int(dOptimizedLength/dRound)/(dOptimizedLength/dRound) - 1 ) < dEps ){
			dOptimizedLength = int( dOptimizedLength/dRound ) * dRound;
		}
	}
	String sOptiLength;
	sOptiLength.formatUnit(dOptimizedLength,2,0);
	
	//Draw combination
	Display dpVisualization(-1);
	CoordSys csTransform;
	csTransform.setToAlignCoordSys(
		arPtOrg[0], 
		arVecX[0], arVecY[0], arVecZ[0], 
		_Pt0 + _XW * arVecX[0].dotProduct(arPtOrgBottom[nOptimalizationIndex] - arPtBottom[nOptimalizationIndex])  + _YW * arVecY[0].dotProduct(arPtOrgBottom[nOptimalizationIndex] - arPtBottom[nOptimalizationIndex]), 
		arVecXBottom[nOptimalizationIndex], arVecYBottom[nOptimalizationIndex], arVecZBottom[nOptimalizationIndex]
	);
	
	//Location in multi element
	CoordSys csElInCombination = arCsEl[0];
	csElInCombination.transformBy(csTransform);
	Point3d ptElInCombination = csElInCombination.ptOrg();
	Vector3d vxElInCombination = csElInCombination.vecX();
	Vector3d vyElInCombination = csElInCombination.vecY();
	Vector3d vzElInCombination = csElInCombination.vecZ();
	
	Map mapElement;
	mapElement.setEntity("SingleElement", _Element[0]);
	mapElement.setPoint3d("PtOrg", ptElInCombination, _kAbsolute);
	mapElement.setVector3d("VecX", vxElInCombination , _kAbsolute);
	mapElement.setVector3d("VecY", vyElInCombination , _kAbsolute);
	mapElement.setVector3d("VecZ", vzElInCombination , _kAbsolute);
	
	_Map.setMap(_Element[0].number(), mapElement); 
	
	GenBeam arGBm0[] = _Element[0].genBeam();
	Point3d arPtCombination[0];
	for( int i=0;i<arGBm0.length();i++ ){
		GenBeam gBm = arGBm0[i];
		Body bdGBm = gBm.realBody();
		bdGBm.transformBy(csTransform);
		arPtCombination.append(bdGBm.allVertices());
		dpVisualization.color(gBm.color());
		dpVisualization.elemZone(elCombinationElement, gBm.myZoneIndex(), 'Z');
		dpVisualization.draw(bdGBm);
	}
	
	double d=arVecX[0].dotProduct(arPtOrgTop[nOptimalizationIndex] - arPtBottom[nOptimalizationIndex]) ;
	Point3d p = _Pt0 + _XW * arVecX[0].dotProduct(arPtOrgTop[nOptimalizationIndex] - arPtBottom[nOptimalizationIndex])  + _YW * (arVecY[0].dotProduct(arPtOrgTop[nOptimalizationIndex] - arPtBottom[nOptimalizationIndex]) + dGapBetweenElements);p.vis(1);
	csTransform.setToAlignCoordSys(
		arPtOrg[1], 
		arVecX[1], arVecY[1], arVecZ[1], 
		_Pt0 + _XW * arVecX[0].dotProduct(arPtOrgTop[nOptimalizationIndex] - arPtBottom[nOptimalizationIndex])  + _YW * (arVecY[0].dotProduct(arPtOrgTop[nOptimalizationIndex] - arPtBottom[nOptimalizationIndex]) + dGapBetweenElements), 
		arVecXTop[nOptimalizationIndex], arVecYTop[nOptimalizationIndex], arVecZTop[nOptimalizationIndex]
	);
	
	//Location in multi element
	csElInCombination = arCsEl[1];
	csElInCombination.transformBy(csTransform);
	ptElInCombination = csElInCombination.ptOrg();
	vxElInCombination = csElInCombination.vecX();
	vyElInCombination = csElInCombination.vecY();
	vzElInCombination = csElInCombination.vecZ();
	
	mapElement = Map();
	mapElement.setEntity("SingleElement", _Element[1]);
	mapElement.setPoint3d("PtOrg", ptElInCombination, _kAbsolute);
	mapElement.setVector3d("VecX", vxElInCombination , _kAbsolute);
	mapElement.setVector3d("VecY", vyElInCombination , _kAbsolute);
	mapElement.setVector3d("VecZ", vzElInCombination , _kAbsolute);
	
	_Map.setMap(_Element[1].number(), mapElement); 

//	csTransform.setToAlignCoordSys(_Element[1].ptOrg(), _Element[0].vecX(), _Element[0].vecY(), _Element[0].vecZ(), ptVisualizationTop1 + _XW * dOptimizedWidth + _YW * dGapBetweenElements, -_XW, -_YW, _ZW);
	GenBeam arGBm1[] = _Element[1].genBeam();
	for( int i=0;i<arGBm1.length();i++ ){
		GenBeam gBm = arGBm1[i];
		Body bdGBm = gBm.realBody();
		bdGBm.transformBy(csTransform);
		arPtCombination.append(bdGBm.allVertices());
		dpVisualization.color(gBm.color());
		dpVisualization.elemZone(elCombinationElement, gBm.myZoneIndex(), 'Z');
		dpVisualization.draw(bdGBm);
	}
	
	Line lnX(_Pt0, _XW);
	Line lnY(_Pt0, _YW);
	Point3d arPtCombinationX[] = lnX.orderPoints(arPtCombination);
	Point3d arPtCombinationY[] = lnY.orderPoints(arPtCombination);
	if( arPtCombinationX.length() == 0 || arPtCombinationY.length() == 0 ){
		return;
	}
	Point3d ptDimOrg = arPtCombinationX[0] + _YW * _YW.dotProduct(arPtCombinationY[0] - arPtCombinationX[0]);
	Line lnDimX(ptDimOrg, _XW);
	Line lnDimY(ptDimOrg, _YW);
	arPtCombinationX = lnDimX.projectPoints(arPtCombinationX);
	arPtCombinationY = lnDimY.projectPoints(arPtCombinationY);
	
	Point3d arPtDimVertical[] = {arPtCombinationY[0], arPtCombinationY[arPtCombinationY.length() - 1]};
	DimLine dimLineVertical(ptDimOrg - _XW * dDimOffset, _YW, -_XW);
	Dim dimVertical(dimLineVertical, arPtDimVertical, "<>", "<>", _kDimPar, _kDimNone);
	dimVertical.setDeltaOnTop(TRUE);
//	dimVertical.transformBy(csTransform);
	dp.draw(dimVertical);
	
	Point3d arPtDimHorizontal[] = {arPtCombinationX[0], arPtCombinationX[arPtCombinationX.length() - 1]};
	DimLine dimLineHorizontal(ptDimOrg - _YW * dDimOffset, _XW, _YW);
	Dim dimHorizontal(dimLineHorizontal, arPtDimHorizontal, "<>", "<>", _kDimPar, _kDimNone);
	dimHorizontal.setDeltaOnTop(FALSE);
//	dimHorizontal.transformBy(csTransform);
	dp.draw(dimHorizontal);
}
else if( nCombinationType == 1 && _Element.length() == 1 ){
	CoordSys csEl = _Element[0].coordSys();
	Point3d ptOrgEl = csEl.ptOrg();
	Vector3d vxEl = csEl.vecX();
	Vector3d vyEl = csEl.vecY();
	Vector3d vzEl = csEl.vecZ();
	//Draw combination
	Display dpVisualization(-1);
	
	GenBeam arGBm0[] = _Element[0].genBeam();
	Point3d arPtEl[0];
	for( int i=0;i<arGBm0.length();i++ ){
		GenBeam gBm = arGBm0[i];
		Body bdGBm = gBm.realBody();
		arPtEl.append(bdGBm.allVertices());
	}
	Line lnX(ptOrgEl, vxEl);
	Line lnY(ptOrgEl, vyEl);
	Point3d arPtElX[] = lnX.orderPoints(arPtEl);
	Point3d arPtElY[] = lnY.orderPoints(arPtEl);
	Point3d ptBL = arPtElX[0] + vyEl * vyEl.dotProduct(arPtElY[0] - arPtElX[0]);
	Point3d ptTR = arPtElX[arPtElX.length() - 1] + vyEl * vyEl.dotProduct(arPtElY[arPtElY.length() - 1] - arPtElX[arPtElX.length() - 1]);
	
	CoordSys csTransform;
	csTransform.setToAlignCoordSys(
		ptBL, 
		vxEl, vyEl, vzEl, 
		_Pt0, 
		_XW, _YW, _ZW
	);
	
	Map mapElement;
	mapElement.setEntity("SingleElement", _Element[0]);
	mapElement.setPoint3d("PtOrg", _Pt0, _kAbsolute);
	mapElement.setVector3d("VecX", _XW, _kAbsolute);
	mapElement.setVector3d("VecY", _YW, _kAbsolute);
	mapElement.setVector3d("VecZ", _ZW, _kAbsolute);
	
	_Map.setMap(_Element[0].number(), mapElement);
	
	for( int i=0;i<arGBm0.length();i++ ){
		GenBeam gBm = arGBm0[i];
		Body bdGBm = gBm.realBody();
		bdGBm.transformBy(csTransform);
		dpVisualization.color(gBm.color());
		dpVisualization.elemZone(elCombinationElement, gBm.myZoneIndex(), 'Z');
		dpVisualization.draw(bdGBm);
	}
	
	Point3d arPtDim[] = {ptBL, ptTR};
	DimLine dimLineVertical(ptBL - vxEl * dDimOffset, vyEl, -vxEl);
	Dim dimVertical(dimLineVertical, arPtDim, "<>", "<>", _kDimPar, _kDimNone);
	dimVertical.setDeltaOnTop(TRUE);
	dimVertical.transformBy(csTransform);
	dp.draw(dimVertical);
	
	DimLine dimLineHorizontal(ptBL - vyEl * dDimOffset, vxEl, vyEl);
	Dim dimHorizontal(dimLineHorizontal, arPtDim, "<>", "<>", _kDimPar, _kDimNone);
	dimHorizontal.setDeltaOnTop(FALSE);
	dimHorizontal.transformBy(csTransform);
	dp.draw(dimHorizontal);
}

//Check if it is a valid width
if( (dWidth - dEps) > dOptimizedWidth ){
	reportWarning(T("Total width of selected element(s) ("+dWidth+") is over the optimized width! This must be changed."));
//	eraseInstance();
//	return;
}

if( !_Map.hasEntity("CombinationElement") ){
	PLine plCombinationElement(_ZW);
	plCombinationElement.addVertex(_Pt0);
	plCombinationElement.addVertex(_Pt0 + _XW * dOptimizedWidth);
	plCombinationElement.addVertex(_Pt0 + _XW * dOptimizedWidth + _YW * dOptimizedLength);
	plCombinationElement.addVertex(_Pt0 + _YW * dOptimizedLength);
	plCombinationElement.close();
	
	//Create group
	Group grpCombinationElement = grpFloor;
	grpCombinationElement.setNamePart(1, grpFloor.namePart(1) + "-CMB");
	grpCombinationElement.setNamePart(2, "CMB-"+sSubElements);
	
	//Create Combination-Element
	ElementRoof elCombinationElement;
	elCombinationElement.dbCreate(grpCombinationElement, plCombinationElement);
	elCombinationElement.setVecY(_YW);
	elCombinationElement.setSubType(sSubTypes);
	
	_Map.setEntity("CombinationElement", elCombinationElement);
	assignToElementGroup(elCombinationElement, TRUE);
}

assignToElementGroup(elCombinationElement, TRUE);

_Map.setString("Description", sDescription);
_Map.setString("Combination type", sCombinationType);
_Map.setDouble("Width", dWidth);
_Map.setDouble("Optimized width", dOptimizedWidth);
_Map.setDouble("Length", dLength);
_Map.setDouble("Optimized length", dOptimizedLength);
_Map.setString("EdgeDetail", sShape);
_Map.setString("RoofAngle", sRoofAngle);
_Map.setString("ValleyAngle", sValleyAngle);
_Map.setString("RidgeAngle", sRidgeAngle);













#End
#BeginThumbnail











#End
