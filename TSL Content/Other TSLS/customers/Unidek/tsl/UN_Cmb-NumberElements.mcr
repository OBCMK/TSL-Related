#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
26.03.2010  -  version 1.5










#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 5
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
* date: 05.03.2008
* version 0.1: Pilot version
* date: 09.03.2008
* version 0.2: 	Make sure this is 'The one and only'
*				Find the combinations in the dwg
* date: 19.03.2008
* version 0.3: 	Apply numbering of the elments
* date: 01.04.2008
* version 0.4: 	Prepare for numbering based on roof-angle, finishing of ridge & valley, ..
* date: 12.05.2008
* version 0.5: 	Numbering per floorgroup
* date: 03.06.2008
* version 0.6: 	Analize finishing of ridge & valley
* date: 06.06.2008
* version 1.0: 	Analize angles on ridge & valley
* date: 30.06.2008
* version 1.1: Update after testing UN
* date: 22.07.2008
* version 1.2: 	Update during test on location 21.7.2008
* date: 12.03.2009
* version 1.3: 	Always sent optimized length when panels are combined
* date: 27.05.2009
* version 1.4: 	ValleyAngle = 90 - dRoofAngle
* date: 26.03.2010
* version 1.5: 	Ridge angle cannot be over 45 degrees
*
*/

//Epsylon value; units used in tsl are mm
double dEps = Unit(.01,"mm");

String arSListOfTypes[] =	{
	"A","B","C","D","E","F","G","H","I","J","K","L","M","N","O","P","Q","R","S","T","U","V","W","X","Y","Z",
	"AA","AB","AC","AD","AE","AF","AG","AH","AI","AJ","AK","AL","AM","AN","AO","AP","AQ","AR","AS","AT","AU","AV","AW","AX","AY","AZ",
	"BA","BB","BC","BD","BE","BF","BG","BH","BI","BJ","BK","BL","BM","BN","BO","BP","BQ","BR","BS","BT","BU","BV","BW","BX","BY","BZ",
	"CA","CB","CC","CD","CE","CF","CG","CH","CI","CJ","CK","CL","CM","CN","CO","CP","CQ","CR","CS","CT","CU","CV","CW","CX","CY","CZ",
	"DA","DB","DC","DD","DE","DF","DG","DH","DI","DJ","DK","DL","DM","DN","DO","DP","DQ","DR","DS","DT","DU","DV","DW","DX","DY","DZ"
};
int nTypeIndex = -1;

//Exclude these zones when the element is comared to other elements
int arNFilterZoneIndex[] = {
	0,
	4,
	5
};

//Dimension style
PropString sDimStyle(0, _DimStyles, T("Dimension style"));

//Name of combination manager tsl
String sNameOfCombinationTsl = "UN_Cmb-Combination";
String sNameOfMultiElementTsl = "UN_Cmb-MultiElement";
String sNameOfLoosePanelTsl  = "UN_Cmb-PanelList";
//Insert
if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	int bFloorGroupIsCurrent = FALSE;
	if( (_kCurrentGroup.namePart(1) != "") && (_kCurrentGroup.namePart(2) == "") ){
		bFloorGroupIsCurrent = TRUE;
		_Map.setString("FloorGroup", _kCurrentGroup.name());
	}
	if( !bFloorGroupIsCurrent ){
		reportWarning("\nSet floorgroup current!");
		eraseInstance();
		return;
	}
	
	//show dialog
	showDialog();
	
	Entity arEntElRoof[] = _kCurrentGroup.collectEntities(TRUE, ElementRoof(), _kModelSpace);
	for( int i=0;i<arEntElRoof.length();i++ ){
		ElementRoof elRoof = (ElementRoof)arEntElRoof[i];
		if( elRoof.bIsValid() ){
			_Element.append(elRoof);
		}
	}
	
	//Show a message with the number of elements to number
	reportMessage("\n"+_Element.length()+" elements to numer");
	
	//Select an insertion point..
	_Pt0 = getPoint(T("Select a point"));
	
	//Make this tsl 'The one and only!'...Find the combination manager in the same go...
	TslInst arTslCombination[0];
	TslInst arTslMultiElement[0];
	TslInst tslLoosePanel;
	Entity arEntTslInst[] = _kCurrentGroup.collectEntities(TRUE, TslInst(), _kModelSpace);
	for( int i=0;i<arEntTslInst.length();i++ ){
		TslInst tsl = (TslInst)arEntTslInst[i];
		if( !tsl.bIsValid() )continue;
		
		//check if there is already a tsl with this name. Erase that one
		if( tsl.scriptName() == "UN_Cmb-NumberElements" ){
			//Erase tsl which has the same name
			tsl.dbErase();
		}
		else if( tsl.scriptName() == sNameOfCombinationTsl ){
			arTslCombination.append(tsl);
		}
		else if( tsl.scriptName() == sNameOfMultiElementTsl ){
			arTslMultiElement.append(tsl);
		}
		else if( tsl.scriptName() == sNameOfLoosePanelTsl ){
			tslLoosePanel = tsl;
		}
	}
	//This tsl is 'The one and only!'
	
	//Go over all MultiElements
	String arSMultiElement[0];
	for( int i=0;i<arTslMultiElement.length();i++ ){
		TslInst tslMultiElement = arTslMultiElement[i];
		Map mapMultiElement = tslMultiElement.map();
		
		String sSubElements = mapMultiElement.getString("SubElements");
//		reportNotice("\n"+sSubElements);

		int nIndexSubElements = 0;
		while(TRUE){
			if( nIndexSubElements > 1000 )break;
			
			String sSubElement = sSubElements.token(nIndexSubElements, "-");
//			reportNotice("\n"+sSubElement);
//			sSubElement = sSubElement.trimLeft();
//			sSubElement = sSubElement.trimRight();
			
			//reportNotice("\n"+sSubElement);
			if( sSubElement == "" )break;
			arSMultiElement.append(sSubElement);
			
			//increase index
			nIndexSubElements++;
		}
	}
	
	//Information on the elements.
	String arSElement[_Element.length()];
	int arBIsNumbered[_Element.length()];
	int arBIsCombination[_Element.length()];
	int arBIsStandardPanel[_Element.length()];
	int arBIsMultiElement[_Element.length()];
	String arSElement01[_Element.length()];
	String arSElement02[_Element.length()];
	String arSDescription[_Element.length()];
	double arDWidth[_Element.length()];
	double arDLength[_Element.length()];
	String arSEdgeDetail[_Element.length()];
	String arSRoofAngle[_Element.length()];
	String arSValleyAngle[_Element.length()];
	String arSRidgeAngle[_Element.length()];

	//Sort string
	String arSSortValue[_Element.length()];
	
	//Go over all elements
	for( int e=0;e<_Element.length();e++ ){
		//Element
		Element el = _Element[e];
		//Coordsys
		CoordSys csEl = el.coordSys();
		
		//Element number
		String sNumber = el.number();
		arSElement[e] = sNumber;
		//Numbered?
		arBIsNumbered[e] = FALSE;
		//Combined?
		arBIsCombination[e] = FALSE;	
		if( arSMultiElement.find(sNumber) == -1 ){
			arBIsStandardPanel[e] = FALSE;
		}
		else{
			arBIsStandardPanel[e] = TRUE;
		}
		//Multi Element? NOT POSSIBLE IN THIS LOOP!!!
		arBIsMultiElement[e] = FALSE;	
		
		//Description
		String sDescription = el.code();
		arSDescription[e] = sDescription;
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
		
		double dWidth = abs(csEl.vecX().dotProduct(arPtElX[arPtElX.length() - 1] - arPtElX[0]));
		arDWidth[e] = dWidth;
		double dLength = abs(csEl.vecY().dotProduct(arPtElY[arPtElY.length() - 1] - arPtElY[0]));
		arDLength[e] = dLength;
		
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
		String sShape;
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

		arSEdgeDetail[e] = sShape;
		double dRoofAngle = _ZW.angleTo(csEl.vecZ(), csEl.vecX());
		String sRoofAngle;
		sRoofAngle.formatUnit(dRoofAngle, 2, 2);
		arSRoofAngle[e] = sRoofAngle;
		
		String arShapeRidgeValleyAngleMapping[] = {"I", "U"};
		double dValleyAngle = 90-dRoofAngle;
//		if( dValleyAngle > 45 )
//			dValleyAngle = 45;
		String sValleyAngle;
		sValleyAngle.formatUnit(dValleyAngle,2,2);
		if( arShapeRidgeValleyAngleMapping.find(sMinText) != -1 ){
			sValleyAngle = "0";
		}
		arSValleyAngle[e] = sValleyAngle;
		
		double dRidgeAngle = dRoofAngle;
		if( dRidgeAngle > 45 )
			dRidgeAngle = 45;
		String sRidgeAngle;
		sRidgeAngle.formatUnit(dRidgeAngle,2,2);
		if( arShapeRidgeValleyAngleMapping.find(sMaxText) != -1 ){
			sRidgeAngle = "0";
		}
		arSRidgeAngle[e] = sRidgeAngle;
		
		//Sorting
		String sWidth;
		sWidth.formatUnit(dWidth, 2, 0);
		sWidth = "00000"+sWidth;
		sWidth = sWidth.right(5);
		String sLength;
		sLength.formatUnit(dLength, 2, 0);
		sLength = "00000"+sLength;
		sLength = sLength.right(5);
		//concatonate
		arSSortValue[e] = sDescription + sWidth + sLength + sShape + sRoofAngle + sValleyAngle + sRidgeAngle;
	}
	
	//Find the combinations present in the dwg
	for( int i=0;i<arTslCombination.length();i++ ){
		TslInst tslCombination = arTslCombination[i];
		Map mapCombination = tslCombination.map();
		
		String sElement01 = mapCombination.getString("Element 1");
		String sElement02 = mapCombination.getString("Element 2");
		String sDescription = mapCombination.getString("Description");
		double dWidth = mapCombination.getDouble("Optimized width");
		double dLength = mapCombination.getDouble("Optimized length");
		String sWidth;
		sWidth.formatUnit(dWidth, 2, 0);
		sWidth = "00000"+sWidth;
		sWidth = sWidth.right(5);
		String sLength;
		sLength.formatUnit(dLength, 2, 0);
		sLength = "00000"+sLength;
		sLength = sLength.right(5);
		String sShape = mapCombination.getString("EdgeDetail");
		String sRoofAngle = mapCombination.getString("RoofAngle");
		String sValleyAngle = mapCombination.getString("ValleyAngle");
		String sRidgeAngle = mapCombination.getString("RidgeAngle");
				
		int nIndexElement01 = arSElement.find(sElement01);
		int nIndexElement02 = arSElement.find(sElement02);
		if( nIndexElement01 > -1 ){
			arSElement01[nIndexElement01] = sElement01;
			arSElement02[nIndexElement01] = sElement02;
			arSDescription[nIndexElement01] = sDescription;
			arDWidth[nIndexElement01] = dWidth;
			arDLength[nIndexElement01] = dLength;
			arSEdgeDetail[nIndexElement01] = sShape;
			arSRoofAngle[nIndexElement01] = sRoofAngle;
			arSValleyAngle[nIndexElement01] = sValleyAngle;
			arSRidgeAngle[nIndexElement01] = sRidgeAngle;
			arSSortValue[nIndexElement01] = sDescription + sWidth + sLength + sShape + sRoofAngle + sValleyAngle + sRidgeAngle;
		
			if( nIndexElement02 > -1 ){
				arBIsCombination[nIndexElement01] = TRUE;
				arBIsCombination[nIndexElement02] = TRUE;
				arSElement01[nIndexElement02] = sElement01;
				arSElement02[nIndexElement02] = sElement02;
				arSDescription[nIndexElement02] = sDescription;
				arDWidth[nIndexElement02] = dWidth;
				arDLength[nIndexElement02] = dLength;
				arSEdgeDetail[nIndexElement02] = sShape;
				arSRoofAngle[nIndexElement02] = sRoofAngle;
				arSValleyAngle[nIndexElement02] = sValleyAngle;
				arSRidgeAngle[nIndexElement02] = sRidgeAngle;
				arSSortValue[nIndexElement02] = sDescription + sWidth + sLength + sShape + sRoofAngle + sValleyAngle + sRidgeAngle;
			}
		}
	}
	
	//Find the multi-elements present in the dwg
	for( int i=0;i<arTslMultiElement.length();i++ ){
		TslInst tslMultiElement = arTslMultiElement[i];
		Map mapMultiElement = tslMultiElement.map();
				
		String sCode = mapMultiElement.getString("Code");
		String sDescription = mapMultiElement.getString("Description");
		double dWidth = mapMultiElement.getDouble("Width");
		double dLength = mapMultiElement.getDouble("Length");
		String sWidth;
		sWidth.formatUnit(dWidth, 2, 0);
		sWidth = "00000"+sWidth;
		sWidth = sWidth.right(5);
		String sLength;
		sLength.formatUnit(dLength, 2, 0);
		sLength = "00000"+sLength;
		sLength = sLength.right(5);
		String sShape = mapMultiElement.getString("EdgeDetail");
		String sRoofAngle = mapMultiElement.getString("RoofAngle");
		String sValleyAngle = mapMultiElement.getString("ValleyAngle");
		String sRidgeAngle = mapMultiElement.getString("RidgeAngle");

		_Element.append(Element());
		arSElement.append(sCode);
		arBIsNumbered.append(FALSE);
		arBIsCombination.append(FALSE);
		arBIsStandardPanel.append(FALSE);
		arBIsMultiElement.append(TRUE);
		arSElement01.append("");
		arSElement02.append("");
		arSDescription.append(sDescription);
		arDWidth.append(dWidth);
		arDLength.append(dLength);
		arSEdgeDetail.append(sShape);
		arSRoofAngle.append(sRoofAngle);
		arSValleyAngle.append(sValleyAngle);
		arSRidgeAngle.append(sRidgeAngle);
		//Sort string
		arSSortValue.append("ZZZ"+sCode);
	}
	
	
	//Order the elements..
	Element elSort;
	String sSort;
	int nSort;
	double dSort;
	for(int s1=1;s1<arSSortValue.length();s1++){
		int s11 = s1;
		for(int s2=s1-1;s2>=0;s2--){
			int bSort = arSSortValue[s11] < arSSortValue[s2];
			if( bSort ){
				sSort = arSSortValue[s2];		arSSortValue[s2] = arSSortValue[s11];					arSSortValue[s11] = sSort;
				
				elSort = _Element[s2];			_Element[s2] = _Element[s11];						_Element[s11] = elSort;
				sSort = arSElement[s2];			arSElement[s2] = arSElement[s11];					arSElement[s11] = sSort;
				nSort = arBIsNumbered[s2];		arBIsNumbered[s2] = arBIsNumbered[s11];			arBIsNumbered[s11] = nSort;
				nSort = arBIsCombination[s2];	arBIsCombination[s2] = arBIsCombination[s11];		arBIsCombination[s11] = nSort;
				nSort = arBIsStandardPanel[s2];	arBIsStandardPanel[s2] = arBIsStandardPanel[s11];	arBIsStandardPanel[s11] = nSort;
				nSort = arBIsMultiElement[s2];	arBIsMultiElement[s2] = arBIsMultiElement[s11];	arBIsMultiElement[s11] = nSort;
				sSort = arSElement01[s2];			arSElement01[s2] = arSElement01[s11];				arSElement01[s11] = sSort;
				sSort = arSElement02[s2];			arSElement02[s2] = arSElement02[s11];				arSElement02[s11] = sSort;
				sSort = arSDescription[s2];		arSDescription[s2] = arSDescription[s11];			arSDescription[s11] = sSort;
				dSort = arDWidth[s2];				arDWidth[s2] = arDWidth[s11];						arDWidth[s11] = dSort;
				dSort = arDLength[s2];			arDLength[s2] = arDLength[s11];						arDLength[s11] = dSort;
				sSort = arSEdgeDetail[s2];		arSEdgeDetail[s2] = arSEdgeDetail[s11];				arSEdgeDetail[s11] = sSort;
				sSort = arSRoofAngle[s2];			arSRoofAngle[s2] = arSRoofAngle[s11];				arSRoofAngle[s11] = sSort;
				sSort = arSValleyAngle[s2];		arSValleyAngle[s2] = arSValleyAngle[s11];			arSValleyAngle[s11] = sSort;
				sSort = arSRidgeAngle[s2];		arSRidgeAngle[s2] = arSRidgeAngle[s11];			arSRidgeAngle[s11] = sSort;
				
				s11=s2;
			}
		}
	}
	
	//Number elements
	String sPreviousSortValue = "";
	String arSTypeBOM[0];
	String arSDescriptionBOM[0];
	double arDWidthBOM[0];
	double arDLengthBOM[0];
	String arSEdgeDetailBOM[0];
	String arSRoofAngleBOM[0];
	String arSValleyAngleBOM[0];
	String arSRidgeAngleBOM[0];
	int arNQuantityStandardPanelsBOM[0];
	int arNQuantityLoosePanelsBOM[0];
	int arNQuantityMultiElementsBOM[0];
	int nCombinationNumber = 0;
	for( int i=0;i<arSSortValue.length();i++ ){
		
		String sSortValue = arSSortValue[i];
		int bIsCombination = arBIsCombination[i];
		int bIsStandardPanel = arBIsStandardPanel[i];
		int bIsMultiElement = arBIsMultiElement[i];
		String sElement = arSElement[i];	
		String sElement01 = arSElement01[i];
		String sElement02 = arSElement02[i];
		int nIndexElement01 = arSElement.find(sElement01);
		int nIndexElement02 = arSElement.find(sElement02);
		
//		reportNotice("\n"+sElement+"\n\t"+sSortValue);
		
		if( bIsCombination ){
			if( sElement == sElement01 ){
				nCombinationNumber++;
			}
			else{
				continue;
			}
		}
		
		if( sSortValue != sPreviousSortValue ){
			//New type
			nTypeIndex++;
							
			nCombinationNumber = 0;
			
			if( bIsCombination ){
				nCombinationNumber++;
	
				_Element[nIndexElement01].setSubType(arSListOfTypes[nTypeIndex]+nCombinationNumber+"a");
				_Element[nIndexElement01].transformBy(_XW*0);
				_Element[nIndexElement02].setSubType(arSListOfTypes[nTypeIndex]+nCombinationNumber+"b");
				_Element[nIndexElement02].transformBy(_XW*0);
			}
			else if( bIsMultiElement ){
				//MultiElement
			}
			else{//Standard- or LoosePanel
				_Element[i].setSubType(arSListOfTypes[nTypeIndex]);
				_Element[i].transformBy(_XW*0);
			}
			
			if( !bIsMultiElement ){
				arSTypeBOM.append(arSListOfTypes[nTypeIndex]);
			}
			else{
				arSTypeBOM.append(sElement);
			}
			
			arSDescriptionBOM.append(arSDescription[i]);
			arDWidthBOM.append(arDWidth[i]);
			arDLengthBOM.append(arDLength[i]);
			arSEdgeDetailBOM.append(arSEdgeDetail[i]);
			arSRoofAngleBOM.append(arSRoofAngle[i]);
			arSValleyAngleBOM.append(arSValleyAngle[i]);
			arSRidgeAngleBOM.append(arSRidgeAngle[i]);
			if( bIsStandardPanel ){
				arNQuantityStandardPanelsBOM.append(1);
				arNQuantityLoosePanelsBOM.append(0);
				arNQuantityMultiElementsBOM.append(0);
			}
			else if( bIsMultiElement ){
				arNQuantityStandardPanelsBOM.append(0);
				arNQuantityLoosePanelsBOM.append(0);
				arNQuantityMultiElementsBOM.append(1);
			}
			else{
				arNQuantityStandardPanelsBOM.append(0);
				arNQuantityLoosePanelsBOM.append(1);
				arNQuantityMultiElementsBOM.append(0);
			}
		}
		else{
			//Existing type
			if( bIsCombination ){
				_Element[nIndexElement01].setSubType(arSListOfTypes[nTypeIndex]+nCombinationNumber+"a");
				_Element[nIndexElement01].transformBy(_XW*0);
				_Element[nIndexElement02].setSubType(arSListOfTypes[nTypeIndex]+nCombinationNumber+"b");
				_Element[nIndexElement02].transformBy(_XW*0);
			}
			else if( bIsMultiElement ){
				//Multi element
			}
			else{//Standard- or LoosePanel
				_Element[i].setSubType(arSListOfTypes[nTypeIndex]);
				_Element[i].transformBy(_XW*0);
			}
			
			//Increase amount
			if( bIsStandardPanel ){
				arNQuantityStandardPanelsBOM[nTypeIndex]++;
			}
			else if( bIsMultiElement ){
				arNQuantityMultiElementsBOM[nTypeIndex]++;
			}
			else{
				arNQuantityLoosePanelsBOM[nTypeIndex]++;
			}
		}
		
		//Store previous sort value	
		sPreviousSortValue = sSortValue;
	}
	
	//Add time of insertion
	String sInsertionTime;
	sInsertionTime.formatTime("%B %d, %Y, %H:%M:%S");
	_Map.setString("InsertionTime", sInsertionTime);
	
	double dColumnWidth = U(15);
	
	Map mapBOM;
	Map mapHeader;
	Map mapColumn;
	mapColumn.setString("Header", "OMSCHRIJVING");
	mapColumn.setDouble("ColumnWidth", 3*dColumnWidth);
	mapHeader.appendMap("Column", mapColumn);
	mapColumn.setString("Header", "MERK");
	mapColumn.setDouble("ColumnWidth", dColumnWidth);
	mapHeader.appendMap("Column", mapColumn);
	mapColumn.setString("Header", "LENGTE");
	mapColumn.setDouble("ColumnWidth", dColumnWidth);
	mapHeader.appendMap("Column", mapColumn);
	mapColumn.setString("Header", "BREEDTE");
	mapColumn.setDouble("ColumnWidth", dColumnWidth);
	mapHeader.appendMap("Column", mapColumn);
	mapColumn.setString("Header", "AFW.");
	mapColumn.setDouble("ColumnWidth", dColumnWidth);
	mapHeader.appendMap("Column", mapColumn);
	mapColumn.setString("Header", "DAKH.");
	mapColumn.setDouble("ColumnWidth", dColumnWidth);
	mapHeader.appendMap("Column", mapColumn);
	mapColumn.setString("Header", "GOOT AF.");
	mapColumn.setDouble("ColumnWidth", dColumnWidth);
	mapHeader.appendMap("Column", mapColumn);
	mapColumn.setString("Header", "NOK AF.");
	mapColumn.setDouble("ColumnWidth", dColumnWidth);
	mapHeader.appendMap("Column", mapColumn);
	mapColumn.setString("Header", "AANTAL");
	mapColumn.setDouble("ColumnWidth", dColumnWidth);
	mapHeader.appendMap("Column", mapColumn);
	mapBOM.setMap("Header", mapHeader);
	mapBOM.setDouble("TableWidth", 11*dColumnWidth);
	
	for( int i=0;i<arSTypeBOM.length();i++ ){
		//Type
		String sType = arSTypeBOM[i];
		//Decsription
		String sDescription = arSDescriptionBOM[i];
		//Length
		double dLength = arDLengthBOM[i];
		String sLength;
		sLength.formatUnit(dLength, 2, 0);
		//Width
		double dWidth = arDWidthBOM[i];
		String sWidth;
		sWidth.formatUnit(dWidth, 2, 0);
		//Shape
		String sShape = arSEdgeDetailBOM[i];
		//RoofAngle
		String sRoofAngle = arSRoofAngleBOM[i];
		//ValleyAngle
		String sValleyAngle = arSValleyAngleBOM[i];
		//RidgeAngle
		String sRidgeAngle = arSRidgeAngleBOM[i];
		//Quantity
		int nQuantityStandardPanels = arNQuantityStandardPanelsBOM[i];
		int nQuantityLoosePanels = arNQuantityLoosePanelsBOM[i];
		int nQuantityMultiElements = arNQuantityMultiElementsBOM[i];
		
		//Add row
		Map mapRow;
		mapRow.appendString("Column", sDescription);
		mapRow.appendString("Column", sType);
		mapRow.appendString("Column", sLength);
		mapRow.appendString("Column", sWidth);
		mapRow.appendString("Column", sShape);
		mapRow.appendString("Column", sRoofAngle);
		mapRow.appendString("Column", sValleyAngle);
		mapRow.appendString("Column", sRidgeAngle);
		mapRow.setInt("QuantityOfStandardPanels", nQuantityStandardPanels);
		mapRow.setInt("QuantityOfLoosePanels", nQuantityLoosePanels);
		mapRow.setInt("QuantityOfMultiElements", nQuantityMultiElements);
		mapBOM.appendMap("Row", mapRow);
	}
	//Add to _Map
	_Map.setMap("BOM", mapBOM);
	if( tslLoosePanel.bIsValid() ){
		tslLoosePanel.setMap(_Map);
	}
	
	return;
}

Group grpFloor = Group();
if( _Map.hasString("FloorGroup") ){
	grpFloor = Group(_Map.getString("FloorGroup"));
	grpFloor.addEntity(_ThisInst, TRUE);
	
	_Map.removeAt("FloorGroup", TRUE);
}
else{
	Group arGrp[] = _ThisInst.groups();
	for( int i=0;i<arGrp.length();i++ ){
		grpFloor = arGrp[0];
		break;
	}
}

//Display
Display dp(-1);
dp.dimStyle(sDimStyle);

//Draw insertion time
dp.draw("Floorgroup: "+grpFloor.name(), _Pt0, _XW, _YW, 1, 3);
dp.draw(_Element.length() + " elements are last numbered at:", _Pt0, _XW, _YW, 1, 0);
String sInsertionTime;
sInsertionTime = _Map.getString("InsertionTime");
dp.draw(sInsertionTime, _Pt0, _XW, _YW, 1, -3);








#End
#BeginThumbnail








#End
