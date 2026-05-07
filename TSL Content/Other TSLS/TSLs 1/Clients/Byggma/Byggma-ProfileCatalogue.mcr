#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
14.11.2008  -  version 1.1


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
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
* date: 04.09.2008
* version 1.0: 	Pilot version
* date: 14.11.2008
* version 1.1:Store state in dwg, do not recalc at dwgin
*
*/

String sFileLocation = _kPathHsbCompany+"\\Profile";
String sFileName = "ByggmaProfileCatalogue.xml";
String sFullPath = sFileLocation + "\\" + sFileName;

//PropDouble dSymbolSize(5, U(5), T("Symbol Size"));
double dSymbolSize = U(500);

//Properties
//Profile
PropString sExtrProfileName(0, ExtrProfile().getAllEntryNames() , T("|Extrusion Profile Name|")); 	
PropDouble dProfileHeight(0, U(100), T("|Profile Height|"));
//Flange
PropDouble dFlangeWidth(1, U(47), T("|Flange Width|"));
PropDouble dFlangeHeight(2, U(47), T("|Flange Height|"));
//Web
PropDouble dWebWidth(3, U(8), T("|Web Width|"));
//Reinforcement plate - gap between plate en flange
PropDouble dVerticalGap(4, U(4), T("|Vertical Gap|"));
//Materials
PropString sMaterialFlange(1, "Graded Timber", T("|Material Flange|"));
PropString sMaterialWeb(2, "Structural Board", T("|Material Web|"));

//Add entries to XML catalogue
String sAddEntry = T("Add entry");
addRecalcTrigger(_kContext, sAddEntry );
if ( _kExecuteKey==sAddEntry || _bOnInsert ) {
	//Show dialog
	showDialog();
	int bMapIsRead = _Map.readFromXmlFile(sFullPath);
	
	//Add entry
	Map mapProfile;
	mapProfile.setDouble("ProfileHeight", dProfileHeight);
	mapProfile.setDouble("FlangeWidth", dFlangeWidth);
	mapProfile.setDouble("FlangeHeight", dFlangeHeight);
	mapProfile.setDouble("WebWidth", dWebWidth);
	mapProfile.setDouble("VerticalGap", dVerticalGap);
	mapProfile.setString("MaterialFlange", sMaterialFlange);
	mapProfile.setString("MaterialWeb", sMaterialWeb);
	
	_Map.setMap(sExtrProfileName, mapProfile);
	
	//Write XML catalogue
	int bMapIsWritten = _Map.writeToXmlFile(sFullPath);
}

//Display this tsl
Display dp(-1);
Vector3d vx = _XW;
Vector3d vy = _YW;
Vector3d vz = _ZW;
dp.draw(PLine(_Pt0 + vx * dSymbolSize, _Pt0 - vx * dSymbolSize));
dp.draw(PLine(_Pt0 + vy * dSymbolSize, _Pt0 - vy * dSymbolSize));
dp.draw(PLine(_Pt0 + vz * dSymbolSize, _Pt0 - vz * dSymbolSize));
dp.textHeight(.2*dSymbolSize);
dp.draw(scriptName(), _Pt0, vx, vy, 1.2, 2, _kDevice);


#End
#BeginThumbnail



#End
