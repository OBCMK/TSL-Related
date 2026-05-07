#Version 8
#BeginDescription
Modified by: Mick Kelly


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 3
#MinorVersion 7
#KeyWords 
#BeginContents
/*
* REVISION HISTORY
* -------------------------
*
* Modified by: Mick Kelly (mick.kelly@entekra.com)
* date: 04.03.2019  version 0.1: Initial Draft.
*
* Modified by: Anno Sportal
* date: 25.07.2019 version 1.1: Changes to Mapping
*
* Modified by: Mick Kelly (mick.kelly@entekra.com)
* date: 08.08.2019 version 1.2: Changes to naming of Sections
*
* Modified by: Mick Kelly (mick.kelly@entekra.com)
* date: 13.08.2019 version 1.3: Default values set to 0
*
* Modified by: Mick Kelly (mick.kelly@entekra.com)
* date: 19.08.2019 version 1.4: Inclusion of a main reference to allow us to handle the differences of the fixings per level of the building. 
*
* Modified by: Mick Kelly (mick.kelly@entekra.com)
* date: 15.02.2020 version 1.5: Additional Option levels added. 
*
* Modified by: Mick Kelly (mick.kelly@entekra.com)
* date: 29.03.2020 version 1.6: Changes to the structure so that we hold the string locations when adding more strings
*
* Modified by: Mick Kelly (mick.kelly@entekra.com)
* date: 19.05.2020 version 1.7: Changes to allow for Sheathing. Reduction of Option 1-12. Ability to append data into a single map. 
*
* Modified by: Robert Pol (support.nl@hsbcad.com)
* date: 22.02.2021 version 3.0: Remove properties and add custom actions for entries
*
* Modified by: Robert Pol (support.nl@hsbcad.com)
* date: 23.02.2021 version 3.1: Min sheeting with needs to be set once, not for each entry
*
* Modified by: Robert Pol (support.nl@hsbcad.com)
* date: 08.03.2021 version 3.2: Add purge option as custom action
*
* Modified by: Robert Pol (support.nl@hsbcad.com)
* date: 08.03.2021 version 3.3: Set default when empty new fields in purge
*
* Modified by: Robert Pol (support.nl@hsbcad.com)
* date: 09.03.2021 version 3.4: Set original props when in edit mode
*
* Modified by: Robert Pol (support.nl@hsbcad.com)
* date: 09.03.2021 version 3.5: Props where not set in edit mode, need to set catalog
*
* Modified by: Mick Kelly
* date: 30.04.2021 version 3.6: Set default min nailing to 16"
*
* Modified by: Mick Kelly
* date: 23.05.2022 version 3.7: Additional Sheathing Types added
*/

//Units
Unit(1,"inch");
//Tolerance
double dTolerance=.01;

///////////////////////////////////////////////////////////////////////////////////////////////////// PROPERTIES /////////////////////////////////////////////////////////////////////////////////////////////////////
String sLastInserted =T("|_LastInserted|");	

String sPlyC = T("Plywood (CDX)");
String sPlyU = T("Plywood (Utility)");
String sPly5 = T("Plywood (5 Ply)");
String sPly4C = T("Plywood (4 Ply CDX)");
String sPly5C = T("Plywood (5 Ply CDX)");
String sPlyCTG = T("Plywood T&G (CDX)");
String sPly6 = T("Plywood Fire (CDX)");
String sPly7 = T("Plywood (ACX)");
String sPly8 = T("Plywood Struct1 (CDX)");
String sPly3P = T("Plywood 3 Ply ACX SE FS/TS");
String sOSB = T("OSB");
String sOSBS1 = T("OSB Struct1");
String sOSBRB = T("OSB Radient Barr");
String sOSBTG = T("OSB T&G");
String sOSBSE = T("OSB SE");
String sOSBFIRE = T("FIRE OSB T&G");
String sFlameB = T("Flame Block");
String sTechshield = T("Techshield");
String sThermoply = T("Thermoply");
String sDenglass = T("Denglass");


String Types[] = {sOSB,sOSBS1,sOSBTG,sOSBRB,sOSBFIRE,sFlameB,sDenglass,sTechshield,sThermoply,sPlyC,sPlyU,sPly5,sPly4C,sPly5C,sPlyCTG,sPly3P,sPly6,sPly7,sPly8};


double ardThicknessTag[] ={.375, .125, .25, .375, .46875, .5, .625, .71875};
String ardThickness[] = {"Default","1/8", "1/4", "3/8", "15/32", "1/2", "5/8", "23/32"};
String arYN[]={"Yes","No"};
String bottomPlateDetailCatalogs[] = TslInst().getListOfCatalogNames("ENK_hsbExtraDetails").sorted();

String shearWallOptionNumbers[0];
String shearWallMainReferences[0];
String shearWallReferences[0]; 
String shearWallHoldDowns[0];
double shearWallEdgeNailSpacings[0];
double shearWallFieldNailSpacings[0];
String shearWallSheathingMaterials[0];
double shearWallSheathingThicknesss[0];
String shearWallBottomPlateDetails[0];

Map shearWallDataSet = subMapXProject("ShearWallData[]");

for (int s = 0; s < shearWallDataSet.length(); s++)
{
	if (shearWallDataSet.keyAt(s).makeUpper() != "SHEARWALLDATA") continue;
	Map shearWallData = shearWallDataSet.getMap(s); 
	shearWallOptionNumbers.append(shearWallData.getString("ShearWallOptionNumber"));
	shearWallMainReferences.append(shearWallData.getString("ShearWallMainReference"));
	shearWallReferences.append(shearWallData.getString("ShearWallReference"));
	shearWallHoldDowns.append(shearWallData.getString("HoldDown"));
	shearWallEdgeNailSpacings.append(shearWallData.getDouble("EdgeNailSpacing"));
	shearWallFieldNailSpacings.append(shearWallData.getDouble("FieldNailSpacing"));
	shearWallSheathingMaterials.append(shearWallData.getString("SheathingMaterial"));
	shearWallSheathingThicknesss.append(shearWallData.getDouble("SheathingMaterialThickness"));
	shearWallBottomPlateDetails.append(shearWallData.getString("ShearWallBottomPlateDetail"));
}

PropString dimensionStyle(0,"Entekra Design",T("Dim Style"));
PropDouble textHeight(0,U(10),T("Text Height"));
Display dp(-1);
dp.dimStyle("Entekra Design");

double tableWidth=dp.textLengthForStyle("TT","Entekra Design");
double tableHeight=dp.textHeightForStyle("TT","Entekra Design");

double ratio = tableHeight/tableWidth;
if(textHeight>0)
{
	dp.textHeight(textHeight);
	tableHeight = textHeight;
	tableWidth=tableHeight*ratio;
}

String category = T("|General|");
PropString projectEngineer(1,"",T("Project Engineer"));
projectEngineer.setCategory(category);
PropString engineringDrawingNumber(2,"",T("Engineering Drawing No."));
engineringDrawingNumber.setCategory(category);
PropDouble minimalSheetingWidth(3,U(16),T("Minimal Sheathing Width"));
minimalSheetingWidth.setCategory(category);

category = T("|Options|");
PropString optionNumber(3,"",T("Option Number"));
optionNumber.setCategory(category);
PropString levelReference(4,"",T("Shear Wall Level Reference"));
levelReference.setCategory(category);
PropString reference(5,"",T("Shear Wall Reference"));
reference.setCategory(category);
PropString holdDown(6,"",T("Hold Down Type & Centers"));
holdDown.setCategory(category);
PropDouble edgeNailSpacing(1,U(0),T("Edge Nail Spacing"));
edgeNailSpacing.setCategory(category);
PropDouble fieldNailSpacing(2,U(0),T("Field Nail Spacing"));
fieldNailSpacing.setCategory(category);
PropString sheatingMaterial(7,Types,T("Sheathing Material"));
sheatingMaterial.setCategory(category);
PropString sheatingThickness(8,ardThickness,T("Sheathing Thickness"));
sheatingThickness.setCategory(category);
PropString bottomPlateDetail(9,bottomPlateDetailCatalogs,T("Bottom Plate Detail"));
bottomPlateDetail.setCategory(category);

// bOnInsert
if (_bOnInsert){
	if(insertCycleCount()>1)eraseInstance();
	_Pt0=getPoint("\nSelect the upper left corner ot the table");
	_PtG.append(_Pt0 + _XW * tableWidth * 25);
	_PtG.append(_Pt0 + _XW * tableWidth * 25 * 2);
	showDialog();
}

String propertieNames[] =
{
	optionNumber,
	levelReference,
	reference,
	holdDown,
	edgeNailSpacing,
	fieldNailSpacing,
	sheatingMaterial,
	sheatingThickness,
	bottomPlateDetail
};

addRecalcTrigger(_kContext, T("|Purge|"));
if (_kExecuteKey == T("|Purge|"))
{
	Map shearWallDataSet = subMapXProject("ShearWallData[]");
	
	for (int s = 0; s < shearWallDataSet.length(); s++)
	{
		if (shearWallDataSet.keyAt(s).makeUpper() != "SHEARWALLDATA") continue;
		Map shearWallData = shearWallDataSet.getMap(s); 
		if (shearWallData.getString("ShearWallMainReference").length() < 1)
		{
			shearWallDataSet.removeAt(s, true);
			s--;
			continue;
		}
		
		if (shearWallData.getString("ShearWallOptionNumber").length() < 1)
		{
			shearWallData.setString("ShearWallOptionNumber", s+1);

		}
		
		if (shearWallData.getString("SheathingMaterial").length() < 1)
		{
			shearWallData.setString("SheathingMaterial", Types[0]);

		}
		
		if (shearWallData.getDouble("SheathingMaterialThickness") == 0)
		{
			shearWallData.setDouble("SheathingMaterialThickness", ardThicknessTag[0]);

		}
		
		if (shearWallData.getString("ShearWallBottomPlateDetail").length() < 1)
		{
			shearWallData.setString("ShearWallBottomPlateDetail", bottomPlateDetailCatalogs[0]);

		}
		
		shearWallDataSet.appendMap("ShearWallData", shearWallData);
		shearWallDataSet.swapLastWith(s);
		shearWallDataSet.removeAt(shearWallDataSet.length() - 1, true);
		
	}
	setSubMapXProject("ShearWallData[]", shearWallDataSet);	
	_ThisInst.recalc();
	return;

}

addRecalcTrigger(_kContext, T("|Delete|"));
if (_kExecuteKey == T("|Delete|"))
{
	levelReference.setReadOnly(true);
	reference.setReadOnly(true);
	holdDown.setReadOnly(true);
	edgeNailSpacing.setReadOnly(true);
	fieldNailSpacing.setReadOnly(true);
	sheatingMaterial.setReadOnly(true);
	sheatingMaterial.setReadOnly(true);
	sheatingThickness.setReadOnly(true);
	bottomPlateDetail.setReadOnly(true);
	showDialog();
	int indexToRemove = shearWallOptionNumbers.find(optionNumber);
	shearWallDataSet.removeAt(indexToRemove, true);
	shearWallOptionNumbers.removeAt(indexToRemove);
	shearWallMainReferences.removeAt(indexToRemove);
	shearWallReferences.removeAt(indexToRemove);
	shearWallHoldDowns.removeAt(indexToRemove);
	shearWallEdgeNailSpacings.removeAt(indexToRemove);
	shearWallFieldNailSpacings.removeAt(indexToRemove);
	shearWallSheathingMaterials.removeAt(indexToRemove);
	shearWallSheathingThicknesss.removeAt(indexToRemove);
	shearWallBottomPlateDetails.removeAt(indexToRemove);
	
	shearWallDataSet.removeAt("MinimalSheathingWidth", true);
	shearWallDataSet.setDouble("MinimalSheathingWidth", minimalSheetingWidth);
	setSubMapXProject("ShearWallData[]", shearWallDataSet);	

}

addRecalcTrigger(_kContext, T("|Edit|"));
if (_kExecuteKey == T("|Edit|"))
{
	levelReference.setReadOnly(true);
	reference.setReadOnly(true);
	holdDown.setReadOnly(true);
	edgeNailSpacing.setReadOnly(true);
	fieldNailSpacing.setReadOnly(true);
	sheatingMaterial.setReadOnly(true);
	sheatingMaterial.setReadOnly(true);
	sheatingThickness.setReadOnly(true);
	bottomPlateDetail.setReadOnly(true);
	showDialog();
	levelReference.setReadOnly(false);
	reference.setReadOnly(false);
	holdDown.setReadOnly(false);
	edgeNailSpacing.setReadOnly(false);
	fieldNailSpacing.setReadOnly(false);
	sheatingMaterial.setReadOnly(false);
	sheatingMaterial.setReadOnly(false);
	sheatingThickness.setReadOnly(false);
	bottomPlateDetail.setReadOnly(false);
	int indexToEdit = shearWallOptionNumbers.find(optionNumber);
	
	levelReference.set(shearWallMainReferences[indexToEdit]);
	reference.set(shearWallReferences[indexToEdit]);
	holdDown.set(shearWallHoldDowns[indexToEdit]);
	edgeNailSpacing.set(shearWallEdgeNailSpacings[indexToEdit]);
	fieldNailSpacing.set(shearWallFieldNailSpacings[indexToEdit]);
	sheatingMaterial.set(shearWallSheathingMaterials[indexToEdit]);
	sheatingThickness.set(shearWallSheathingThicknesss[indexToEdit]);
	bottomPlateDetail.set(shearWallBottomPlateDetails[indexToEdit]);
	setCatalogFromPropValues(sLastInserted);
	showDialog();
	
	Map shearWallData;
	shearWallData.setString("ShearWallOptionNumber", optionNumber);
	shearWallData.setString("ShearWallMainReference", levelReference);
	shearWallData.setString("ShearWallReference", reference);
	shearWallData.setString("HoldDown", holdDown);
	shearWallData.setDouble("EdgeNailSpacing", edgeNailSpacing);
	shearWallData.setDouble("FieldNailSpacing", fieldNailSpacing);
	shearWallData.setString("SheathingMaterial", sheatingMaterial);
	shearWallData.setDouble("SheathingMaterialThickness", ardThicknessTag[ardThickness.find(sheatingThickness)]);
	shearWallData.setDouble("ShearWallMinimumSheathingWidth", minimalSheetingWidth);
	shearWallData.setString("ShearWallBottomPlateDetail", bottomPlateDetail);
	
	shearWallDataSet.appendMap("ShearWallData", shearWallData);
	shearWallDataSet.swapLastWith(indexToEdit);
	shearWallDataSet.removeAt(shearWallDataSet.length() - 1, true);
	shearWallOptionNumbers[indexToEdit] = optionNumber;
	shearWallMainReferences[indexToEdit] = levelReference;
	shearWallReferences[indexToEdit] = reference;
	shearWallHoldDowns[indexToEdit] = holdDown;
	shearWallEdgeNailSpacings[indexToEdit] = edgeNailSpacing;
	shearWallFieldNailSpacings[indexToEdit] = fieldNailSpacing;
	shearWallSheathingMaterials[indexToEdit] = sheatingMaterial;
	shearWallSheathingThicknesss[indexToEdit] = ardThicknessTag[ardThickness.find(sheatingThickness)];
	shearWallBottomPlateDetails[indexToEdit] = bottomPlateDetail;
	
	shearWallDataSet.removeAt("MinimalSheathingWidth", true);
	shearWallDataSet.setDouble("MinimalSheathingWidth", minimalSheetingWidth);
	setSubMapXProject("ShearWallData[]", shearWallDataSet);	

}

addRecalcTrigger(_kContext, T("|Add|"));
if (_bOnDbCreated || _kExecuteKey == T("|Add|"))
{
	showDialog();
	Map shearWallData;
	shearWallData.setString("ShearWallOptionNumber", optionNumber);
	shearWallData.setString("ShearWallMainReference", levelReference);
	shearWallData.setString("ShearWallReference", reference);
	shearWallData.setString("HoldDown", holdDown);
	shearWallData.setDouble("EdgeNailSpacing", edgeNailSpacing);
	shearWallData.setDouble("FieldNailSpacing", fieldNailSpacing);
	shearWallData.setString("SheathingMaterial", sheatingMaterial);
	shearWallData.setDouble("SheathingMaterialThickness", ardThicknessTag[ardThickness.find(sheatingThickness)]);
	shearWallData.setString("ShearWallBottomPlateDetail", bottomPlateDetail);
	
	shearWallOptionNumbers.append(optionNumber);
	shearWallMainReferences.append(levelReference);
	shearWallReferences.append(reference);
	shearWallHoldDowns.append(holdDown);
	shearWallEdgeNailSpacings.append(edgeNailSpacing);
	shearWallFieldNailSpacings.append(fieldNailSpacing);
	shearWallSheathingMaterials.append(sheatingMaterial);
	shearWallSheathingThicknesss.append(ardThicknessTag[ardThickness.find(sheatingThickness)]);
	shearWallBottomPlateDetails.append(bottomPlateDetail);
	
	shearWallDataSet.appendMap("ShearWallData", shearWallData);
	shearWallDataSet.removeAt("MinimalSheathingWidth", true);
	shearWallDataSet.setDouble("MinimalSheathingWidth", minimalSheetingWidth);
	setSubMapXProject("ShearWallData[]", shearWallDataSet);	
}

PLine engeneerRectangle;
dp.draw(T("|Project Engineer:|"),_Pt0 + _XW * tableWidth - _YW * tableHeight,_XW,_YW,1,0);
engeneerRectangle.createRectangle(LineSeg(_Pt0, _PtG[0] - _YW * tableHeight * 2), _XW, _YW);	
dp.draw(engeneerRectangle);
dp.draw(projectEngineer, _PtG[0] + _XW * tableWidth - _YW * tableHeight,_XW,_YW,1,0);
engeneerRectangle.createRectangle(LineSeg(_PtG[0], _PtG[1] - _YW * tableHeight * 2), _XW, _YW);	
dp.draw(engeneerRectangle);

dp.draw(T("|Engineering Drawing No.:|"),_Pt0 + _XW * tableWidth - _YW * tableHeight * 3,_XW,_YW,1,0);
engeneerRectangle.createRectangle(LineSeg(_Pt0 - _YW * tableHeight * 2, _PtG[0] - _YW * tableHeight * 4), _XW, _YW);	
dp.draw(engeneerRectangle);
dp.draw(engineringDrawingNumber, _PtG[0] + _XW * tableWidth - _YW * tableHeight * 3,_XW,_YW,1,0);
engeneerRectangle.createRectangle(LineSeg(_PtG[0] - _YW * tableHeight * 2, _PtG[1] - _YW * tableHeight * 4), _XW, _YW);
dp.draw(engeneerRectangle);

dp.draw(T("Minimal Sheathing Width"),_Pt0 + _XW * tableWidth - _YW * tableHeight * 5,_XW,_YW,1,0);
engeneerRectangle.createRectangle(LineSeg(_Pt0 - _YW * tableHeight * 2, _PtG[0] - _YW * tableHeight * 6), _XW, _YW);	
dp.draw(engeneerRectangle);
dp.draw(minimalSheetingWidth, _PtG[0] + _XW * tableWidth - _YW * tableHeight * 5,_XW,_YW,1,0);
engeneerRectangle.createRectangle(LineSeg(_PtG[0] - _YW * tableHeight * 2, _PtG[1] - _YW * tableHeight * 6), _XW, _YW);
dp.draw(engeneerRectangle);

int rownumber = 4;

for (int index=0;index<shearWallOptionNumbers.length();index++) 
{ 
	rownumber ++;
	String stringsToDraw[0];
	String valuesToDraw[0];
	String shearWallOptionNumber = shearWallOptionNumbers[index];
	stringsToDraw.append(T("|Option Number|"));
	valuesToDraw.append(shearWallOptionNumber);
	String shearWallMainReference = shearWallMainReferences[index];
	stringsToDraw.append(T("|Shear Wall Level Reference|"));
	valuesToDraw.append(shearWallMainReference);
	String shearWallReference = shearWallReferences[index];
	stringsToDraw.append(T("|Shear Wall Reference|"));
	valuesToDraw.append(shearWallReference);
	String shearWallHoldDown = shearWallHoldDowns[index];
	stringsToDraw.append(T("|Hold Down Type & Centers|"));
	valuesToDraw.append(shearWallHoldDown);
	double shearWallEdgeNailSpacing = shearWallEdgeNailSpacings[index];
	stringsToDraw.append(T("|Edge Nail Spacing|"));
	valuesToDraw.append(shearWallEdgeNailSpacing);
	double shearWallFieldNailSpacing = shearWallFieldNailSpacings[index];
	stringsToDraw.append(T("|Field Nail Spacing|"));
	valuesToDraw.append(shearWallFieldNailSpacing);
	String shearWallSheathingMaterial = shearWallSheathingMaterials[index];
	stringsToDraw.append(T("|Sheathing Material|"));
	valuesToDraw.append(shearWallSheathingMaterial);
	double shearWallSheathingThickness = shearWallSheathingThicknesss[index];
	stringsToDraw.append(T("|Sheathing Thickness|"));
	valuesToDraw.append(String().formatUnit(shearWallSheathingThickness, _kLength));
	String shearWallBottomPlateDetail = shearWallBottomPlateDetails[index];
	stringsToDraw.append(T("Bottom Plate Detail"));
	valuesToDraw.append(shearWallBottomPlateDetail);
	
	for (int index2=0;index2<stringsToDraw.length();index2++) 
	{ 
		if (index2 == 0)
		{
			dp.color(1);
		}
		else 
		{
			dp.color(-1);
		}
		
		String stringsToDraw = stringsToDraw[index2]; 
		String valueToDraw = valuesToDraw[index2]; 
		
		dp.draw(stringsToDraw,_Pt0 + _XW * tableWidth - _YW * (rownumber * tableHeight * 2 - tableHeight),_XW,_YW,1,0);
		PLine rectangle;
		rectangle.createRectangle(LineSeg(_Pt0, _PtG[0] - _YW * tableHeight * rownumber * 2), _XW, _YW);	
		dp.draw(rectangle);
		dp.draw(valueToDraw, _PtG[0] + _XW * tableWidth - _YW * (tableHeight * rownumber * 2 - tableHeight),_XW,_YW,1,0);
		engeneerRectangle.createRectangle(LineSeg(_PtG[0], _PtG[1] - _YW * tableHeight * rownumber * 2), _XW, _YW);	
		dp.draw(engeneerRectangle);
		
		rownumber ++;
	}	
}

PLine header;
header.createRectangle(LineSeg(_Pt0, _PtG[1] + _YW * 5 * tableHeight), _XW, _YW);

dp.draw(header);
dp.textHeight(textHeight*3);
dp.color(1);
dp.draw(T("|Shear Wall Table|"), (_Pt0 + _PtG[1])/ 2 + _YW * 2.5 * tableHeight, _XW, _YW, 0,0);

//Recalc ENK_ShearWall
Group gr; // default constructor, or empty groupname means complete drawing 

 int bAlsoInSubGroups = true;

 Entity arEnt[] = gr.collectEntities( bAlsoInSubGroups, TslInst(), _kModelSpace);
 for (int s = 0; s < arEnt.length(); s++)
 { 
 	TslInst tsl = (TslInst) arEnt[s];
 	if (tsl.scriptName()== "ENK_ShearWall")
 	{ 
 		tsl.recalc();
 	}
 	if (tsl.scriptName()== "ENK_Apply Naillines to Elements NEW")
 	{ 
 		tsl.recalc();
 	}
 }


#End
#BeginThumbnail









#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HostSettings">
      <dbl nm="PreviewTextHeight" ut="L" vl="0.03937008" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BreakPoints" />
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Props where not set in edit mode, need to set catalog" />
      <int nm="MAJORVERSION" vl="3" />
      <int nm="MINORVERSION" vl="5" />
      <str nm="DATE" vl="3/9/2021 4:33:24 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Set original props when in edit mode" />
      <int nm="MAJORVERSION" vl="3" />
      <int nm="MINORVERSION" vl="4" />
      <str nm="DATE" vl="3/9/2021 3:09:01 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Set default when empty new fields in purge" />
      <int nm="MAJORVERSION" vl="3" />
      <int nm="MINORVERSION" vl="3" />
      <str nm="DATE" vl="3/8/2021 1:51:33 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Add purge option as custom action" />
      <int nm="MAJORVERSION" vl="3" />
      <int nm="MINORVERSION" vl="2" />
      <str nm="DATE" vl="3/8/2021 10:27:38 AM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End