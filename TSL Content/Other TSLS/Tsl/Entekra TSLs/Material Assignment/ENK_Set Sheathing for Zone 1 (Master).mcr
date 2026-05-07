#Version 8
#BeginDescription
Assign the Sheathing  Material, Thickness, Width, Height and Colour for Zone 1

Created by Mick Kelly (mick.kelly@entekra.com)
Date: 05.06.2020 Version 1.2
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
/*
Revision History
*
* Date 15.05.2020  : Mick Kelly
* Version 1.1 : Initial Version
*
* Date 05.06.2020  : Mick Kelly
* Version 1.2 : Change of material. Flame Block to LP Flame Block
*/

Unit(1,"inch");

String sPlyC = T("Plywood (CDX)");
String sPlyU = T("Plywood (Utility)");
String sPly5 = T("Plywood (5 Ply)");
String sPly4C = T("Plywood (4 Ply CDX)");
String sPly5C = T("Plywood (5 Ply CDX)");
String sPlyCTG = T("Plywood (CDX) T&G");
String sPly3P = T("Plywood 3 Ply ACX SE FS/TS");
String sOSB = T("OSB");
String sOSBS1 = T("OSB Struct1");
String sOSBRB = T("OSB Radient Barr");
String sOSBTG = T("OSB T&G");
String sOSBSE = T("OSB SE");
String sFlameB = T("LP Flame Block");
String sTechshield = T("Techshield");
String sThermoply = T("Thermoply");
String sDenglass = T("Denglass");

String Types[] = {sOSB,sOSBS1,sOSBTG,sOSBRB,sFlameB,sDenglass,sTechshield,sThermoply,sPlyC,sPlyU,sPly5,sPly4C,sPly5C,sPlyCTG,sPly3P};
PropString sMat(0,Types,"Select Material Type");




double ardThicknessTag[] ={ .125, .25, .375, .46875, .5, .625, .71875};
String ardThickness[] = {"1/8", "1/4", "3/8", "15/32", "1/2", "5/8", "23/32"};
PropString dThick(1,ardThickness,T("Thickness"));
int nThick = ardThickness.find(dThick);

double ardWidthTag[] = {1219.2};
String ardWidth[] = { "4'"};
PropString dWidth1(2,ardWidth,T("Width"));
int nWidth = ardWidth.find(dWidth1);


double ardHeightTag[] = {2438.4,2743.2,3048};
String ardHeight[] ={"8'","9'","10'" };
PropString dHeight(3,ardHeight,T("Height"));
int nHeight = ardHeight.find(dHeight);

//PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
PropInt nColor (0,3,T("Color"));


/*Unit(1,"inch");

String sPlyC = T("Plywood (CDX)");
String sPlyU = T("Plywood (Utility)");
String sPly5 = T("Plywood (5 Ply)");
String sPly4C = T("Plywood (4 Ply CDX)");
String sPly5C = T("Plywood (5 Ply CDX)");
String sPlyCTG = T("Plywood (CDX) T&G");
String sPly3P = T("Plywood 3 Ply ACX SE FS/TS");
String sOSB = T("OSB");
String sOSBS1 = T("OSB Struct1");
String sOSBRB = T("OSB Radient Barr");
String sOSBTG = T("OSB T&G");
String sOSBSE = T("OSB SE");
String sFlameB = T("Flame Block");
String sTechshield = T("Techshield");
String sThermoply = T("Thermoply");
String sDenglass = T("Denglass");

String Types[] = {sOSB,sOSBS1,sOSBTG,sOSBRB,sFlameB,sDenglass,sTechshield,sThermoply,sPlyC,sPlyU,sPly5,sPly4C,sPly5C,sPlyCTG,sPly3P};
PropString sMat(0,Types,"Select Material Type");
	sMat.setDescription("Defines the Sheet Material that you want to use.");
double ardThickness[] = {1/8,3/8,15/32,1/2,1/4,5/8,23/32};
PropDouble dThick(0,ardThickness,T("Thickness"));
	dThick.setDescription("Defines the Sheet Material Thickness that you want to use.");
double ardWidth[] = {48};
PropDouble dWidth(1,ardWidth,T("Width"));
	dWidth.setDescription("Defines the Sheet Material Width that you want to use.");
double ardHeight[] = {96,108,120};
PropDouble dHeight(2,ardHeight,T("Height"));
	dHeight.setDescription("Defines the Sheet Material Height that you want to use.");
//PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
PropInt nColor (0,3,T("Color"));
	nColor.setDescription("Defines the Sheet Material Colour that you want to use.");
*/		
		
//Insert done in script
if(_bOnInsert){
	//Select a set of elements
	PrEntity ssE("\nSelect a set of elements",Element());
	if (ssE.go()) { // let the prompt class do its job, only one run
		Entity ents[0]; // the PrEntity will return a list of entities, and not elements
		// copy the list of selected entities to a local array: for performance and readability
		ents = ssE.set(); 

		// turn the selected set into an array of elements
		for (int i=0; i<ents.length(); i++) {
			Element el = (Element)ents[i]; // cast the entity to a element    
			_Element.append(el);
		}
	}

	//Showdialog
	showDialogOnce();
  
	//Return to drawing
	return;
}

//Check if there are elements selected.
if(_Element.length() == 0){eraseInstance(); return;}

String strScriptName = "ENK_Set Sheathing for Zone 1 (Slave)"; // name of the script
Vector3d vecUcsX(1,0,0);
Vector3d vecUcsY(0,1,0);

Beam lstBeams[0];
Element lstElements[0];
Point3d lstPoints[0];

String lstPropString[0];
lstPropString.append(sMat);
double lstPropDouble[0];
lstPropString.append(dThick);
lstPropString.append(dWidth1);
lstPropString.append(dHeight);
int lstPropInt[0];
lstPropInt.append(nColor);

for( int e=0;e<_Element.length();e++ ){
	lstElements.setLength(0);
	lstElements.append(_Element[e]);
	
	TslInst tsl;
	tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints,lstPropInt, lstPropDouble, lstPropString ); // create new instance
}

eraseInstance();










#End
#BeginThumbnail




#End