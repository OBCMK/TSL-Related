#Version 7
#BeginDescription



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords sheet distribution, elemzone, planeprofile
#BeginContents

//script uses mm. dEps is used for tolerances
double dEps = Unit(.1,"mm");

//arrays used for properties: maps string to boolean
String arSTrueFalse[] = {T("Yes"), T("No")};
int arBTrueFalse[] = {TRUE, FALSE};

//zone index
int arNZone[] = {-5, -4, -3, -2, -1, 1, 2, 3, 4, 5};
PropInt nZone(0,arNZone,T("Zone"),4);

//height
PropDouble dSheetHeight(0, U(440),T("Sheet height"));
PropString sFullHeight(0, arSTrueFalse, T("Full height"),1);
int bFullHeight = arBTrueFalse[arSTrueFalse.find(sFullHeight,1)];

//width
PropDouble dSheetWidth(1, U(120),T("Sheet width"));
PropString sFullWidth(1, arSTrueFalse, T("Full width"),1);
int bFullWidth = arBTrueFalse[arSTrueFalse.find(sFullWidth,1)];

//thickness
PropDouble dSheetThickness(2, U(12), T("Thickness"));

//extra stud on sheetjoint
PropString sStudOnSheetJoint(2, arSTrueFalse, T("Extra stud on sheet joint"),1);
int bStudOnSheetJoint = arBTrueFalse[arSTrueFalse.find(sStudOnSheetJoint,1)];

//restart distribution after opening
PropString sNewSheetAfterOpening(3, arSTrueFalse, T("Restart distribution after opening"),1);
int bNewSheetAfterOpening = arBTrueFalse[arSTrueFalse.find(sNewSheetAfterOpening,1)];

PropInt nColorIndex(1, 1, T("Color index"));

//insert
if( _bOnInsert ){
	_Element.append(getElement(T("Select an element")));
	
	//element and its coordinate system
	Element el = _Element[0];

	//Attributes used to create tsl instance
	String strScriptName = "GH-ZoneDistribution";
	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Beam lstBeams[0];
	Element lstElements[] = {el};
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];

	int arNZoneToReplace[] = {-1, -2};
	double arDShHeight[] = {U(2630), U(2630)};
	double arDShWidth[] = {U(6350), U(1200)};
	String arSStud[] = {arSTrueFalse[0], arSTrueFalse[1]};
	String arSOpening[] = {arSTrueFalse[1], arSTrueFalse[0]};
	
	for( int i=0;i<arNZoneToReplace.length();i++ ){
		int nZoneToReplace = arNZoneToReplace[i];
		int nColor = el.zone(nZoneToReplace ).color();
		lstPropInt.setLength(0);
		lstPropInt.append(nZoneToReplace);
		lstPropInt.append(nColor);
		
		double dShH = arDShHeight[i];
		double dShW = arDShWidth[i];
		double dShT = el.zone(nZoneToReplace ).dH();
		lstPropDouble.setLength(0);
		lstPropDouble.append(dShH);
		lstPropDouble.append(dShW);
		lstPropDouble.append(dShT);

		String sStud = arSStud[i];
		String sOpening = arSOpening[i];
		lstPropString .setLength(0);
		lstPropString.append(arSTrueFalse[0]);
		lstPropString.append(arSTrueFalse[1]);
		lstPropString.append(sStud);
		lstPropString.append(sOpening);
		
		TslInst tsl;
		tsl.dbCreate( strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString );
		tsl.dbErase();
	}

	eraseInstance();
	return;
}

#End
#BeginThumbnail

#End
